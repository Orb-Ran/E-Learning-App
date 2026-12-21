import 'package:material_ui/material_ui.dart';

class AppCourse {
  const AppCourse({
    required this.title,
    required this.description,
    required this.category,
    required this.lessons,
    required this.icon,
    required this.color,
  });

  final String title;
  final String description;
  final String category;
  final int lessons;
  final IconData icon;
  final Color color;

  String get subtitle => '$category · $lessons leçons';
}

class CourseCatalog {
  static final List<AppCourse> courses = [
    const AppCourse(
      title: 'Fondamentaux du design',
      description: 'Découvrir les bases de la composition, de la couleur et de la typographie.',
      category: 'Design',
      lessons: 12,
      icon: Icons.palette_outlined,
      color: Color(0xFFDDD6FE),
    ),
    const AppCourse(
      title: 'Développement mobile',
      description: 'Concevoir une application mobile avec Flutter.',
      category: 'Programmation',
      lessons: 24,
      icon: Icons.phone_android_rounded,
      color: Color(0xFFBAE6FD),
    ),
    const AppCourse(
      title: 'Stratégie d’entreprise',
      description: 'Construire une stratégie claire et durable.',
      category: 'Business',
      lessons: 18,
      icon: Icons.business_center_outlined,
      color: Color(0xFFBBF7D0),
    ),
    const AppCourse(
      title: 'Marketing digital',
      description: 'Créer une stratégie digitale efficace et mesurable.',
      category: 'Business',
      lessons: 16,
      icon: Icons.campaign_outlined,
      color: Color(0xFFFFEDD5),
    ),
  ];
}

class CourseDetailsScreen extends StatelessWidget {
  const CourseDetailsScreen({super.key, required this.course});

  final AppCourse course;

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
          const SizedBox(height: 20),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.menu_book_outlined),
            title: Text('${course.lessons} leçons'),
            subtitle: const Text('À votre rythme'),
          ),
          const SizedBox(height: 22),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Inscription à « ${course.title} » confirmée.'),
                ),
              );
            },
            child: const Text('Commencer ce cours'),
          ),
        ],
      ),
    );
  }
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
