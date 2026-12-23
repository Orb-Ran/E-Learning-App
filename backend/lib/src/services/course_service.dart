import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../database/mysql_database.dart';
import '../models/api_exception.dart';
import '../models/course.dart';
import '../models/user.dart';

class CourseService {
  CourseService(this._database, {Directory? mediaDirectory})
    : _mediaDirectory = mediaDirectory ?? Directory('storage/uploads');

  static const _maxPdfSize = 25 * 1024 * 1024;
  static const _maxVideoSize = 200 * 1024 * 1024;

  final MySqlDatabase _database;
  final Directory _mediaDirectory;
  final Random _random = Random.secure();

  Future<List<Map<String, Object>>> listCourses({
    int? studentId,
    int? teacherId,
  }) async {
    final result = await _database.execute(
      '''
      SELECT c.*, teacher.full_name AS teacher_name,
        (SELECT COUNT(*) FROM enrollments e WHERE e.course_id = c.id) AS student_count,
        (SELECT COALESCE(AVG(e.progress), 0) FROM enrollments e
          WHERE e.course_id = c.id) AS average_progress,
        EXISTS(SELECT 1 FROM enrollments e
          WHERE e.course_id = c.id AND e.student_id = :student_id) AS is_enrolled
      FROM courses c
      JOIN users teacher ON teacher.id = c.teacher_id
      WHERE (:teacher_id IS NULL OR c.teacher_id = :teacher_id)
      ORDER BY c.created_at DESC
      ''',
      {'student_id': studentId, 'teacher_id': teacherId},
    );
    final courses = <Map<String, Object>>[];
    for (final row in result.rows) {
      final course = _courseFromRow(row.assoc());
      courses.add(await _withResources(course));
    }
    return courses;
  }

  Future<Map<String, Object>> getCourse(int id, {int? studentId}) async {
    final result = await _database.execute(
      '''
      SELECT c.*, teacher.full_name AS teacher_name,
        (SELECT COUNT(*) FROM enrollments e WHERE e.course_id = c.id) AS student_count,
        (SELECT COALESCE(AVG(e.progress), 0) FROM enrollments e
          WHERE e.course_id = c.id) AS average_progress,
        EXISTS(SELECT 1 FROM enrollments e
          WHERE e.course_id = c.id AND e.student_id = :student_id) AS is_enrolled
      FROM courses c JOIN users teacher ON teacher.id = c.teacher_id
      WHERE c.id = :id LIMIT 1
      ''',
      {'id': id, 'student_id': studentId},
    );
    if (result.rows.isEmpty) {
      throw const ApiException(404, 'course_not_found', 'Cours introuvable.');
    }
    return _withResources(_courseFromRow(result.rows.first.assoc()));
  }

  Future<Map<String, Object>> createCourse({
    required User teacher,
    required String title,
    required String description,
    required String category,
    required List<String> modules,
  }) async {
    if (title.length > 180 ||
        description.length > 10000 ||
        category.length > 60 ||
        modules.length > 100 ||
        modules.any((module) => module.trim().isEmpty || module.length > 300)) {
      throw const ApiException(
        400,
        'invalid_course',
        'Les informations ou les modules du cours dépassent les limites autorisées.',
      );
    }
    final normalizedModules = modules.map((module) => module.trim()).toList();
    final result = await _database.execute(
      '''
      INSERT INTO courses
        (teacher_id, title, description, category, lesson_count, modules_json,
         resources_json)
      VALUES (:teacher_id, :title, :description, :category, :lesson_count, :modules,
              '{}')
      ''',
      {
        'teacher_id': teacher.id,
        'title': title,
        'description': description,
        'category': category,
        'lesson_count': max(1, normalizedModules.length),
        'modules': jsonEncode(
          normalizedModules.isEmpty ? ['Leçon 1'] : normalizedModules,
        ),
      },
    );
    return getCourse(result.lastInsertID.toInt());
  }

  Future<void> enroll({required User student, required int courseId}) async {
    final course = await _database.execute(
      'SELECT id FROM courses WHERE id = :id LIMIT 1',
      {'id': courseId},
    );
    if (course.rows.isEmpty) {
      throw const ApiException(404, 'course_not_found', 'Cours introuvable.');
    }
    await _database.execute(
      '''
      INSERT INTO enrollments (student_id, course_id, progress)
      VALUES (:student_id, :course_id, 0)
      ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)
      ''',
      {'student_id': student.id, 'course_id': courseId},
    );
  }

  Future<List<Map<String, Object>>> enrolledCourses(User student) async {
    final result = await _database.execute(
      '''
      SELECT c.*, teacher.full_name AS teacher_name,
        e.id AS enrollment_id, e.progress AS progress,
        (SELECT COUNT(*) FROM enrollments all_e WHERE all_e.course_id = c.id) AS student_count,
        EXISTS(SELECT 1 FROM enrollments enrolled
          WHERE enrolled.course_id = c.id AND enrolled.student_id = :student_id) AS is_enrolled
      FROM enrollments e
      JOIN courses c ON c.id = e.course_id
      JOIN users teacher ON teacher.id = c.teacher_id
      WHERE e.student_id = :student_id
      ORDER BY e.created_at DESC
      ''',
      {'student_id': student.id},
    );
    final courses = <Map<String, Object>>[];
    for (final row in result.rows) {
      final data = row.assoc();
      final enrollmentId = int.parse(data['enrollment_id'].toString());
      final completed = await _completedLessonIndices(enrollmentId);
      final course = _courseFromRow(data).copyWith(
        progress: _number(data['progress']),
        completedLessons: completed,
      );
      courses.add(await _withResources(course));
    }
    return courses;
  }

  Future<Map<String, Object>> teacherSummary(User teacher) async {
    final result = await _database.execute(
      '''
      SELECT COUNT(DISTINCT c.id) AS course_count,
        COUNT(e.id) AS student_count,
        COALESCE(AVG(e.progress), 0) AS average_progress
      FROM courses c
      LEFT JOIN enrollments e ON e.course_id = c.id
      WHERE c.teacher_id = :teacher_id
      ''',
      {'teacher_id': teacher.id},
    );
    final row = result.rows.first.assoc();
    return {
      'courseCount': int.parse(row['course_count'].toString()),
      'studentCount': int.parse(row['student_count'].toString()),
      'averageProgress': _number(row['average_progress']),
    };
  }

  Future<Map<String, Object>> updateLessonProgress({
    required User student,
    required int courseId,
    required int lessonIndex,
    required bool completed,
  }) async {
    final enrollmentResult = await _database.execute(
      '''
      SELECT c.*, e.id AS enrollment_id
      FROM enrollments e JOIN courses c ON c.id = e.course_id
      WHERE e.student_id = :student_id AND c.id = :course_id LIMIT 1
      ''',
      {'student_id': student.id, 'course_id': courseId},
    );
    if (enrollmentResult.rows.isEmpty) {
      throw const ApiException(
        403,
        'enrollment_required',
        'Inscrivez-vous au cours pour enregistrer votre progression.',
      );
    }
    final row = enrollmentResult.rows.first.assoc();
    final course = _courseFromRow(row);
    if (lessonIndex < 0 || lessonIndex >= course.modules.length) {
      throw const ApiException(
        400,
        'invalid_lesson',
        'Cette leçon n’existe pas dans le cours.',
      );
    }

    final enrollmentId = int.parse(row['enrollment_id'].toString());
    if (completed) {
      await _database.execute(
        '''
        INSERT INTO completed_lessons (enrollment_id, lesson_index)
        VALUES (:enrollment_id, :lesson_index)
        ON DUPLICATE KEY UPDATE completed_at = CURRENT_TIMESTAMP
        ''',
        {'enrollment_id': enrollmentId, 'lesson_index': lessonIndex},
      );
    } else {
      await _database.execute(
        'DELETE FROM completed_lessons WHERE enrollment_id = :enrollment_id AND lesson_index = :lesson_index',
        {'enrollment_id': enrollmentId, 'lesson_index': lessonIndex},
      );
    }
    final completedLessons = await _completedLessonIndices(enrollmentId);
    final progress = (completedLessons.length * 100 / course.modules.length)
        .roundToDouble();
    await _database.execute(
      'UPDATE enrollments SET progress = :progress WHERE id = :id',
      {'progress': progress, 'id': enrollmentId},
    );
    return {'completedLessons': completedLessons, 'progress': progress};
  }

  Future<Map<String, Object>> uploadResource({
    required User teacher,
    required int courseId,
    required String fileName,
    required String resourceType,
    required String contentType,
    required int contentLength,
    required Stream<List<int>> data,
  }) async {
    await _requireCourseAccess(
      courseId: courseId,
      user: teacher,
      ownerOnly: true,
    );
    final safeName = fileName.replaceAll('\\', '/').split('/').last.trim();
    final extension = safeName.contains('.')
        ? safeName.substring(safeName.lastIndexOf('.') + 1).toLowerCase()
        : '';
    final allowedExtensions = resourceType == 'pdf'
        ? {'pdf'}
        : resourceType == 'video'
        ? {'mp4', 'webm', 'mov'}
        : <String>{};
    final maxSize = resourceType == 'pdf' ? _maxPdfSize : _maxVideoSize;
    if (!allowedExtensions.contains(extension) ||
        safeName.isEmpty ||
        safeName.length > 180 ||
        contentLength <= 0 ||
        contentLength > maxSize) {
      throw const ApiException(
        400,
        'invalid_resource',
        'Le fichier est vide, trop volumineux ou son format n’est pas pris en charge.',
      );
    }
    final storageKey = _newStorageKey();
    final file = File(
      '${_mediaDirectory.path}${Platform.pathSeparator}$storageKey',
    );
    await _mediaDirectory.create(recursive: true);
    final sink = file.openWrite(mode: FileMode.writeOnly);
    var sinkClosed = false;
    var size = 0;
    final signature = <int>[];
    try {
      await for (final chunk in data) {
        size += chunk.length;
        if (size > maxSize || size > contentLength) {
          throw const ApiException(
            413,
            'resource_too_large',
            'Le fichier dépasse la taille maximale autorisée.',
          );
        }
        if (signature.length < 16) {
          signature.addAll(chunk.take(16 - signature.length));
        }
        sink.add(chunk);
      }
      await sink.flush();
      await sink.close();
      sinkClosed = true;
      if (size != contentLength || !_validSignature(resourceType, signature)) {
        throw const ApiException(
          400,
          'invalid_resource_content',
          'Le contenu du fichier ne correspond pas au format annoncé.',
        );
      }
      final result = await _database.execute(
        '''
        INSERT INTO course_resources
          (course_id, uploader_id, original_file_name, storage_key,
           resource_type, content_type, size_bytes)
        VALUES (:course_id, :uploader_id, :file_name, :storage_key,
                :resource_type, :content_type, :size_bytes)
        ''',
        {
          'course_id': courseId,
          'uploader_id': teacher.id,
          'file_name': safeName,
          'storage_key': storageKey,
          'resource_type': resourceType,
          'content_type': resourceType == 'pdf'
              ? 'application/pdf'
              : extension == 'webm'
              ? 'video/webm'
              : 'video/mp4',
          'size_bytes': size,
        },
      );
      final resource = await _database.execute(
        'SELECT * FROM course_resources WHERE id = :id LIMIT 1',
        {'id': result.lastInsertID.toInt()},
      );
      return _resourceFromRow(resource.rows.first.assoc()).toJson();
    } catch (_) {
      if (!sinkClosed) await sink.close();
      if (await file.exists()) await file.delete();
      rethrow;
    }
  }

  Future<Map<String, Object>> getResource({
    required User user,
    required int courseId,
    required int resourceId,
  }) async {
    await _requireCourseAccess(courseId: courseId, user: user);
    final result = await _database.execute(
      '''
      SELECT * FROM course_resources
      WHERE id = :resource_id AND course_id = :course_id LIMIT 1
      ''',
      {'resource_id': resourceId, 'course_id': courseId},
    );
    if (result.rows.isEmpty) {
      throw const ApiException(
        404,
        'resource_not_found',
        'Fichier introuvable.',
      );
    }
    final resource = _resourceFromRow(result.rows.first.assoc());
    final file = _resourceFile(resource.storageKey);
    if (!await file.exists()) {
      throw const ApiException(
        404,
        'resource_file_not_found',
        'Le fichier associé à cette ressource est introuvable.',
      );
    }
    return {...resource.toJson(), '_file': file.path};
  }

  Future<void> _requireCourseAccess({
    required int courseId,
    required User user,
    bool ownerOnly = false,
  }) async {
    final courseResult = await _database.execute(
      'SELECT teacher_id FROM courses WHERE id = :id LIMIT 1',
      {'id': courseId},
    );
    if (courseResult.rows.isEmpty) {
      throw const ApiException(404, 'course_not_found', 'Cours introuvable.');
    }
    final teacherId = int.parse(
      courseResult.rows.first.assoc()['teacher_id'].toString(),
    );
    if (user.role == 'teacher' && teacherId == user.id) return;
    if (ownerOnly || user.role != 'student') {
      throw const ApiException(
        403,
        'resource_forbidden',
        'Vous n’êtes pas autorisé à accéder à cette ressource.',
      );
    }
    final enrollment = await _database.execute(
      'SELECT id FROM enrollments WHERE course_id = :course_id AND student_id = :student_id LIMIT 1',
      {'course_id': courseId, 'student_id': user.id},
    );
    if (enrollment.rows.isEmpty) {
      throw const ApiException(
        403,
        'enrollment_required',
        'Inscrivez-vous au cours pour accéder à ses ressources.',
      );
    }
  }

  Future<List<int>> _completedLessonIndices(int enrollmentId) async {
    final result = await _database.execute(
      'SELECT lesson_index FROM completed_lessons WHERE enrollment_id = :id ORDER BY lesson_index',
      {'id': enrollmentId},
    );
    return result.rows
        .map((row) => int.parse(row.assoc()['lesson_index'].toString()))
        .toList();
  }

  Future<Map<String, Object>> _withResources(Course course) async {
    final result = await _database.execute(
      'SELECT * FROM course_resources WHERE course_id = :course_id ORDER BY created_at',
      {'course_id': course.id},
    );
    final resources = result.rows
        .map((row) => _resourceFromRow(row.assoc()))
        .toList();
    return course.copyWith(resources: resources).toJson();
  }

  Course _courseFromRow(Map<String, dynamic> row) {
    final lessonCount =
        int.tryParse(row['lesson_count']?.toString() ?? '') ?? 1;
    final rawModules = row['modules_json'];
    List<String> modules;
    try {
      final decoded = jsonDecode(rawModules?.toString() ?? '[]');
      modules = decoded is List
          ? decoded.whereType<String>().toList()
          : <String>[];
    } on FormatException {
      modules = [];
    }
    if (modules.isEmpty) {
      modules = List.generate(lessonCount, (index) => 'Leçon ${index + 1}');
    }
    return Course(
      id: int.parse(row['id'].toString()),
      teacherId: int.parse(row['teacher_id'].toString()),
      title: row['title'].toString(),
      description: row['description'].toString(),
      category: row['category'].toString(),
      lessonCount: modules.length,
      modules: modules,
      teacherName: row['teacher_name']?.toString() ?? '',
      enrollmentCount:
          int.tryParse(row['student_count']?.toString() ?? '') ?? 0,
      averageProgress: _number(row['average_progress']),
      enrolled:
          row['is_enrolled']?.toString() == '1' ||
          row['is_enrolled']?.toString().toLowerCase() == 'true',
      progress: _number(row['progress']),
    );
  }

  CourseResource _resourceFromRow(Map<String, dynamic> row) => CourseResource(
    id: int.parse(row['id'].toString()),
    courseId: int.parse(row['course_id'].toString()),
    fileName: row['original_file_name'].toString(),
    type: row['resource_type'].toString(),
    contentType: row['content_type'].toString(),
    sizeBytes: int.parse(row['size_bytes'].toString()),
    storageKey: row['storage_key'].toString(),
  );

  File _resourceFile(String storageKey) =>
      File('${_mediaDirectory.path}${Platform.pathSeparator}$storageKey');

  bool _validSignature(String type, List<int> bytes) {
    if (type == 'pdf') {
      return bytes.length >= 5 &&
          bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46 &&
          bytes[4] == 0x2d;
    }
    if (bytes.length < 12) return false;
    final isMp4 = String.fromCharCodes(bytes.sublist(4, 8)) == 'ftyp';
    final isWebm =
        bytes.length >= 4 &&
        bytes[0] == 0x1a &&
        bytes[1] == 0x45 &&
        bytes[2] == 0xdf &&
        bytes[3] == 0xa3;
    return isMp4 || isWebm;
  }

  String _newStorageKey() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  double _number(Object? value) =>
      double.tryParse(value?.toString() ?? '') ?? 0;
}
