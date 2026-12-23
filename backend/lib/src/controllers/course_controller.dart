import 'dart:async';

import '../models/api_exception.dart';
import '../models/user.dart';
import '../services/course_service.dart';

class CourseController {
  CourseController(this._service);

  final CourseService _service;

  Future<List<Map<String, Object>>> list(User? user) {
    return _service.listCourses(
      studentId: user?.role == 'student' ? user!.id : null,
      teacherId: user?.role == 'teacher' ? user!.id : null,
    );
  }

  Future<Map<String, Object>> get(int id, User? user) {
    return _service.getCourse(
      id,
      studentId: user?.role == 'student' ? user!.id : null,
    );
  }

  Future<Map<String, Object>> create(User? user, Map<String, dynamic> body) {
    final teacher = _requireRole(user, 'teacher');
    final title = _string(body, 'title');
    final description = _string(body, 'description');
    final category = _string(body, 'category');
    final modules = body['modules'] ?? const <dynamic>[];
    if (modules is! List || modules.any((value) => value is! String)) {
      throw const ApiException(
        400,
        'invalid_modules',
        'La liste des modules est invalide.',
      );
    }
    return _service.createCourse(
      teacher: teacher,
      title: title,
      description: description,
      category: category,
      modules: modules.cast<String>(),
    );
  }

  Future<void> enroll(User? user, int courseId) {
    return _service.enroll(
      student: _requireRole(user, 'student'),
      courseId: courseId,
    );
  }

  Future<List<Map<String, Object>>> enrolledCourses(User? user) {
    return _service.enrolledCourses(_requireRole(user, 'student'));
  }

  Future<Map<String, Object>> teacherSummary(User? user) {
    return _service.teacherSummary(_requireRole(user, 'teacher'));
  }

  Future<Map<String, Object>> uploadResource({
    required User? user,
    required int courseId,
    required String fileName,
    required String resourceType,
    required String contentType,
    required int contentLength,
    required Stream<List<int>> data,
  }) {
    return _service.uploadResource(
      teacher: _requireRole(user, 'teacher'),
      courseId: courseId,
      fileName: fileName,
      resourceType: resourceType,
      contentType: contentType,
      contentLength: contentLength,
      data: data,
    );
  }

  Future<Map<String, Object>> getResource({
    required User? user,
    required int courseId,
    required int resourceId,
  }) {
    if (user == null) {
      throw const ApiException(
        401,
        'unauthorized',
        'Une session valide est requise.',
      );
    }
    return _service.getResource(
      user: user,
      courseId: courseId,
      resourceId: resourceId,
    );
  }

  Future<Map<String, Object>> updateLessonProgress({
    required User? user,
    required int courseId,
    required int lessonIndex,
    required bool completed,
  }) {
    return _service.updateLessonProgress(
      student: _requireRole(user, 'student'),
      courseId: courseId,
      lessonIndex: lessonIndex,
      completed: completed,
    );
  }

  User _requireRole(User? user, String role) {
    if (user == null) {
      throw const ApiException(
        401,
        'unauthorized',
        'Une session valide est requise.',
      );
    }
    if (user.role != role) {
      throw ApiException(
        403,
        '${role}_only',
        'Cette action est réservée aux ${role == 'teacher' ? 'professeurs' : 'étudiants'}.',
      );
    }
    return user;
  }

  String _string(Map<String, dynamic> body, String key) {
    final value = body[key];
    if (value is! String || value.trim().isEmpty) {
      throw ApiException(400, 'invalid_$key', 'Le champ $key est obligatoire.');
    }
    return value.trim();
  }
}
