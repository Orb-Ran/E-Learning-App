import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:video_player/video_player.dart';

import 'api_client.dart';
import 'course_model.dart';

export 'course_model.dart';

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({super.key, required this.course});

  final AppCourse course;

  Future<void> _openCourse(BuildContext context) async {
    final courseId = course.id;
    if (courseId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Cours indisponible.')));
      return;
    }
    if (ApiClient.instance.currentUser?.role == 'teacher') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) =>
              CourseLearningScreen(course: course, teacherPreview: true),
        ),
      );
      return;
    }
    try {
      if (!course.enrolled) await ApiClient.instance.enroll(courseId);
      final enrolledCourses = await ApiClient.instance.loadEnrolledCourses();
      AppCourse? enrolledCourse;
      for (final item in enrolledCourses) {
        if (item.id == courseId) {
          enrolledCourse = item;
          break;
        }
      }
      if (!context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CourseLearningScreen(
            course: enrolledCourse ?? course.copyWith(enrolled: true),
          ),
        ),
      );
    } on ApiClientException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Détails du cours')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: course.color,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(course.icon, size: 76, color: const Color(0xFF334155)),
          ),
          const SizedBox(height: 22),
          Text(
            course.category,
            style: const TextStyle(
              color: Color(0xFF4F46E5),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            course.title,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Text(
            course.description,
            style: const TextStyle(
              color: Color(0xFF475569),
              height: 1.5,
              fontSize: 16,
            ),
          ),
          if (course.teacherName.isNotEmpty)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.person_outline),
              title: Text(course.teacherName),
              subtitle: const Text('Professeur'),
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.menu_book_outlined),
            title: Text('${course.lessons} leçons'),
            subtitle: Text('${course.resources.length} ressource(s) jointe(s)'),
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: () => _openCourse(context),
            child: Text(
              ApiClient.instance.currentUser?.role == 'teacher'
                  ? 'Aperçu du cours'
                  : course.enrolled
                  ? 'Continuer le cours'
                  : 'Commencer ce cours',
            ),
          ),
        ],
      ),
    );
  }
}

class CourseLearningScreen extends StatefulWidget {
  const CourseLearningScreen({
    super.key,
    required this.course,
    this.teacherPreview = false,
  });

  final AppCourse course;
  final bool teacherPreview;

  @override
  State<CourseLearningScreen> createState() => _CourseLearningScreenState();
}

class _CourseLearningScreenState extends State<CourseLearningScreen> {
  late AppCourse course = widget.course;
  bool loading = false;
  int? selectedLesson;

  Future<void> _setLessonComplete(int index, bool completed) async {
    final courseId = course.id;
    if (courseId == null || loading) return;
    setState(() => loading = true);
    try {
      final result = await ApiClient.instance.updateLessonProgress(
        courseId: courseId,
        lessonIndex: index,
        completed: completed,
      );
      if (!mounted) return;
      setState(() {
        course = course.copyWith(
          completedLessons: (result['completedLessons'] as List<dynamic>)
              .map((item) => (item as num).toInt())
              .toList(),
          progress: (result['progress'] as num).toDouble(),
        );
        selectedLesson = index;
      });
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _openResource(AppResource resource) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CourseResourceScreen(resource: resource),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = (course.progress / 100).clamp(0.0, 1.0).toDouble();
    return Scaffold(
      appBar: AppBar(title: Text(course.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.teacherPreview ? 'Aperçu enseignant' : 'Votre apprentissage',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(course.description),
          const SizedBox(height: 20),
          if (!widget.teacherPreview) ...[
            Text(
              '${course.progress.round()} % terminé',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress, minHeight: 8),
          ],
          const SizedBox(height: 22),
          const Text(
            'Leçons',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < course.modules.length; index++)
            Card(
              child: ListTile(
                selected: selectedLesson == index,
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(course.modules[index]),
                trailing: Icon(
                  course.completedLessons.contains(index)
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: course.completedLessons.contains(index)
                      ? Colors.green
                      : null,
                ),
                onTap: () => setState(() => selectedLesson = index),
              ),
            ),
          if (selectedLesson case final index?) ...[
            const SizedBox(height: 14),
            Card(
              color: const Color(0xFFF1F5F9),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.modules[index],
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.teacherPreview
                          ? 'Aperçu du contenu et des ressources de cette leçon.'
                          : 'Consultez les documents et vidéos associés, puis validez cette leçon pour enregistrer votre progression.',
                    ),
                    if (!widget.teacherPreview) ...[
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: loading
                            ? null
                            : () => _setLessonComplete(
                                index,
                                !course.completedLessons.contains(index),
                              ),
                        icon: Icon(
                          course.completedLessons.contains(index)
                              ? Icons.undo
                              : Icons.check,
                        ),
                        label: Text(
                          course.completedLessons.contains(index)
                              ? 'Annuler la validation'
                              : 'Marquer comme terminée',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Text(
            'Documents et vidéos',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (course.resources.isEmpty)
            const Text('Aucune ressource jointe pour le moment.')
          else
            for (final resource in course.resources)
              Card(
                child: ListTile(
                  leading: Icon(
                    resource.type == 'pdf'
                        ? Icons.picture_as_pdf_outlined
                        : Icons.play_circle_outline,
                  ),
                  title: Text(resource.fileName),
                  subtitle: Text(
                    '${resource.type == 'pdf' ? 'Document PDF' : 'Vidéo'} · ${(resource.sizeBytes / (1024 * 1024)).toStringAsFixed(1)} Mo',
                  ),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _openResource(resource),
                ),
              ),
        ],
      ),
    );
  }
}

class CourseResourceScreen extends StatefulWidget {
  const CourseResourceScreen({super.key, required this.resource});

  final AppResource resource;

  @override
  State<CourseResourceScreen> createState() => _CourseResourceScreenState();
}

class _CourseResourceScreenState extends State<CourseResourceScreen> {
  VideoPlayerController? videoController;
  Object? videoError;

  @override
  void initState() {
    super.initState();
    if (widget.resource.type == 'video') _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    final controller = VideoPlayerController.networkUrl(
      ApiClient.instance.resourceUri(widget.resource.url),
      httpHeaders: ApiClient.instance.authorizationHeaders,
    );
    videoController = controller;
    try {
      await controller.initialize();
      if (mounted) setState(() {});
    } catch (error) {
      videoError = error;
      await controller.dispose();
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resource = widget.resource;
    return Scaffold(
      appBar: AppBar(title: Text(resource.fileName)),
      body: resource.type == 'pdf'
          ? PdfViewer.uri(
              ApiClient.instance.resourceUri(resource.url),
              headers: ApiClient.instance.authorizationHeaders,
              params: const PdfViewerParams(
                errorBannerBuilder: _pdfErrorBanner,
              ),
            )
          : _videoBody(),
    );
  }

  Widget _videoBody() {
    final controller = videoController;
    if (videoError != null) {
      return const Center(child: Text('Impossible de lire cette vidéo.'));
    }
    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: AspectRatio(
        aspectRatio: controller.value.aspectRatio,
        child: Stack(
          alignment: Alignment.center,
          children: [
            VideoPlayer(controller),
            IconButton.filled(
              iconSize: 48,
              onPressed: () {
                setState(() {
                  controller.value.isPlaying
                      ? controller.pause()
                      : controller.play();
                });
              },
              icon: Icon(
                controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _pdfErrorBanner(
  BuildContext context,
  Object error,
  StackTrace? stackTrace,
  PdfDocumentRef documentRef,
) {
  return const Center(child: Text('Impossible d’ouvrir ce document PDF.'));
}

void openCourseDetails(BuildContext context, AppCourse course) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CourseDetailsScreen(course: course),
    ),
  );
}

void showNotifications(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Notifications'),
      content: const Text('Vous êtes à jour. Aucune nouvelle notification.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    ),
  );
}
