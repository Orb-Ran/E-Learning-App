import 'package:material_ui/material_ui.dart';

class AppCourse {
  const AppCourse({
    required this.title,
    required this.description,
    required this.category,
    required this.lessons,
    required this.icon,
    required this.color,
    this.id,
    this.modules = const [],
    this.resources = const [],
    this.completedLessons = const [],
    this.progress = 0,
    this.enrolled = false,
    this.teacherName = '',
    this.enrollmentCount = 0,
    this.averageProgress = 0,
  });

  final int? id;
  final String title;
  final String description;
  final String category;
  final int lessons;
  final IconData icon;
  final Color color;
  final List<String> modules;
  final List<AppResource> resources;
  final List<int> completedLessons;
  final double progress;
  final bool enrolled;
  final String teacherName;
  final int enrollmentCount;
  final double averageProgress;

  String get subtitle => '$category · $lessons leçons';

  AppCourse copyWith({
    List<int>? completedLessons,
    double? progress,
    bool? enrolled,
    List<AppResource>? resources,
  }) => AppCourse(
    id: id,
    title: title,
    description: description,
    category: category,
    lessons: lessons,
    icon: icon,
    color: color,
    modules: modules,
    resources: resources ?? this.resources,
    completedLessons: completedLessons ?? this.completedLessons,
    progress: progress ?? this.progress,
    enrolled: enrolled ?? this.enrolled,
    teacherName: teacherName,
    enrollmentCount: enrollmentCount,
    averageProgress: averageProgress,
  );
}

class AppResource {
  const AppResource({
    required this.id,
    required this.courseId,
    required this.fileName,
    required this.type,
    required this.contentType,
    required this.sizeBytes,
    required this.url,
  });

  final int id;
  final int courseId;
  final String fileName;
  final String type;
  final String contentType;
  final int sizeBytes;
  final String url;
}

class CourseCatalog {
  static final List<AppCourse> courses = [];
}
