class Course {
  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.lessonCount,
    required this.modules,
    required this.teacherId,
    this.teacherName = '',
    this.resources = const [],
    this.completedLessons = const [],
    this.progress = 0,
    this.enrollmentCount = 0,
    this.averageProgress = 0,
    this.enrolled = false,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final int lessonCount;
  final List<String> modules;
  final List<CourseResource> resources;
  final int teacherId;
  final String teacherName;
  final List<int> completedLessons;
  final double progress;
  final int enrollmentCount;
  final double averageProgress;
  final bool enrolled;

  Course copyWith({
    List<CourseResource>? resources,
    List<int>? completedLessons,
    double? progress,
  }) => Course(
    id: id,
    title: title,
    description: description,
    category: category,
    lessonCount: lessonCount,
    modules: modules,
    resources: resources ?? this.resources,
    teacherId: teacherId,
    teacherName: teacherName,
    completedLessons: completedLessons ?? this.completedLessons,
    progress: progress ?? this.progress,
    enrollmentCount: enrollmentCount,
    averageProgress: averageProgress,
    enrolled: enrolled,
  );

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'lessons': lessonCount,
    'modules': modules,
    'resources': resources.map((resource) => resource.toJson()).toList(),
    'teacherId': teacherId,
    'teacherName': teacherName,
    'completedLessons': completedLessons,
    'progress': progress,
    'enrollmentCount': enrollmentCount,
    'averageProgress': averageProgress,
    'enrolled': enrolled,
  };
}

class CourseResource {
  const CourseResource({
    required this.id,
    required this.courseId,
    required this.fileName,
    required this.type,
    required this.contentType,
    required this.sizeBytes,
    required this.storageKey,
  });

  final int id;
  final int courseId;
  final String fileName;
  final String type;
  final String contentType;
  final int sizeBytes;
  final String storageKey;

  Map<String, Object> toJson() => {
    'id': id,
    'courseId': courseId,
    'fileName': fileName,
    'resourceType': type,
    'contentType': contentType,
    'sizeBytes': sizeBytes,
    'url': '/api/courses/$courseId/resources/$id/file',
  };
}
