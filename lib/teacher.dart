import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'auth.dart';
import 'course.dart';

class TeacherShell extends StatefulWidget {
  const TeacherShell({super.key});

  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      TeacherHomeScreen(onCreateCourse: () => setState(() => index = 1)),
      AddCourseScreen(onCourseCreated: () => setState(() => index = 0)),
      TeacherProfileScreen(),
    ];
    final labels = ['Tableau', 'Mes cours', 'Profil'];
    final icons = [
      Icons.dashboard_outlined,
      Icons.add_box_outlined,
      Icons.person_rounded,
    ];

    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE8EAF2))),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: List.generate(labels.length, (itemIndex) {
                final selected = index == itemIndex;
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => index = itemIndex),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            icons[itemIndex],
                            color: selected
                                ? Colors.white
                                : const Color(0xFF94A3B8),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            labels[itemIndex],
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF94A3B8),
                              fontSize: 11,
                              fontWeight: selected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({super.key, required this.onCreateCourse});

  final VoidCallback onCreateCourse;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 23,
                backgroundColor: Color(0xFFE0E7FF),
                child: Icon(Icons.person_rounded, color: Color(0xFF172554)),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bonjour, professeur',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                    ),
                    Text(
                      'Marie Dupont',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => showNotifications(context),
                icon: Icon(Icons.notifications_none_rounded),
              ),
            ],
          ),
          const SizedBox(height: 26),
          const Text(
            'Votre tableau de bord',
            style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Suivez vos cours, vos groupes et l’activité des étudiants.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          const Row(
            children: [
              Expanded(
                child: _TeacherStat(
                  value: '6',
                  label: 'Cours actifs',
                  color: Color(0xFFEEF2FF),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _TeacherStat(
                  value: '148',
                  label: 'Étudiants',
                  color: Color(0xFFDCFCE7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: _TeacherStat(
                  value: '12',
                  label: 'À corriger',
                  color: Color(0xFFFFEDD5),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _TeacherStat(
                  value: '82 %',
                  label: 'Assiduité',
                  color: Color(0xFFE0F2FE),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Cours récents',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          for (final course in CourseCatalog.courses)
            _TeacherCourseTile(
              course: course,
              students: _enrollmentCount(course),
              progress: _courseProgress(course),
            ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: onCreateCourse,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Créer un nouveau cours'),
          ),
        ],
      ),
    );
  }
}

class _TeacherStat extends StatelessWidget {
  const _TeacherStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
          ),
          Text(label, style: const TextStyle(color: Color(0xFF475569))),
        ],
      ),
    );
  }
}

class _TeacherCourseTile extends StatelessWidget {
  const _TeacherCourseTile({
    required this.course,
    required this.students,
    required this.progress,
  });

  final AppCourse course;
  final String students;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openCourseDetails(context, course),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              course.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              students,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              color: const Color(0xFF4F46E5),
              backgroundColor: const Color(0xFFE8EAF2),
            ),
          ],
        ),
      ),
    );
  }
}

class TeacherProfileScreen extends StatefulWidget {
  const TeacherProfileScreen({super.key});

  @override
  State<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends State<TeacherProfileScreen> {
  String name = 'Marie Dupont';

  Future<void> editProfile() async {
    final controller = TextEditingController(text: name);
    final updatedName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier mon profil'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nom complet'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || updatedName == null) return;
    if (updatedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le nom ne peut pas être vide.')),
      );
      return;
    }
    setState(() => name = updatedName);
  }

  Future<void> logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quitter la session ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    Navigator.pushAndRemoveUntil<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.navy, Color(0xFF293879)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person_rounded,
                    size: 48,
                    color: Color(0xFF172554),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Professeure · Design numérique',
                  style: TextStyle(color: Color(0xFFCBD5E1)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.school_outlined),
            title: Text('Mes cours'),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const TeacherCoursesScreen(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.group_outlined),
            title: Text('Mes groupes'),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const TeacherGroupsScreen(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.assessment_outlined),
            title: Text('Rapports et statistiques'),
            trailing: Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const TeacherReportsScreen(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.tonal(
            onPressed: editProfile,
            child: const Text('Modifier mon profil'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: logout,
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Quitter la session'),
          ),
        ],
      ),
    );
  }
}

class TeacherCoursesScreen extends StatefulWidget {
  const TeacherCoursesScreen({super.key});

  @override
  State<TeacherCoursesScreen> createState() => _TeacherCoursesScreenState();
}

class _TeacherCoursesScreenState extends State<TeacherCoursesScreen> {
  void createCourse() {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AddCourseScreen(
          onCourseCreated: () {
            setState(() {});
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes cours')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            '${CourseCatalog.courses.length} cours au catalogue',
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 14),
          for (final course in CourseCatalog.courses)
            _TeacherCourseTile(
              course: course,
              students: _enrollmentCount(course),
              progress: _courseProgress(course),
            ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: createCourse,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Créer un nouveau cours'),
          ),
        ],
      ),
    );
  }
}

class TeacherGroupsScreen extends StatelessWidget {
  const TeacherGroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const groups = [
      ('Design numérique · Groupe A', '42 étudiants', 'Lun. et mer. · 10:00'),
      ('Marketing digital · Groupe B', '38 étudiants', 'Mar. et jeu. · 14:00'),
      ('Initiation Flutter · Groupe C', '26 étudiants', 'Ven. · 09:00'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Mes groupes')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Vos groupes d’apprentissage',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          for (final group in groups)
            Card(
              color: Colors.white,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEEF2FF),
                  child: Icon(Icons.groups_outlined),
                ),
                title: Text(group.$1),
                subtitle: Text('${group.$2} · ${group.$3}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(group.$1),
                    content: Text(
                      '${group.$2} inscrits. Séances : ${group.$3}.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Fermer'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class TeacherReportsScreen extends StatelessWidget {
  const TeacherReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const reportItems = [
      ('Fondamentaux du design', .76),
      ('Marketing digital', .61),
      ('Développement mobile', .43),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Rapports et statistiques')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Activité pédagogique',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(
                child: _TeacherStat(
                  value: '148',
                  label: 'Étudiants inscrits',
                  color: Color(0xFFDCFCE7),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _TeacherStat(
                  value: '82 %',
                  label: 'Assiduité moyenne',
                  color: Color(0xFFE0F2FE),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Progression moyenne par cours',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          for (final report in reportItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(report.$1),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: report.$2),
                  const SizedBox(height: 4),
                  Text('${(report.$2 * 100).round()} % terminé'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _enrollmentCount(AppCourse course) => switch (course.title) {
  'Fondamentaux du design' => '42 étudiants',
  'Marketing digital' => '38 étudiants',
  _ => '0 étudiant',
};

double _courseProgress(AppCourse course) => switch (course.title) {
  'Fondamentaux du design' => .76,
  'Marketing digital' => .61,
  _ => 0,
};

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key, this.onCourseCreated});

  final VoidCallback? onCourseCreated;

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final modules = <String>[];
  final resources = <String, String>{};
  String category = 'Design';

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> addModule() async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un module'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Titre du module',
            hintText: 'Ex. Introduction',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || title == null) return;
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le titre du module est obligatoire.')),
      );
      return;
    }
    setState(() => modules.add(title));
  }

  Future<void> attachResource(String label) async {
    final controller = TextEditingController(text: resources[label]);
    final filename = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Joindre : $label'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nom du fichier (aperçu)',
            hintText: 'exemple.pdf',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Joindre'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || filename == null) return;
    setState(() {
      if (filename.isEmpty) {
        resources.remove(label);
      } else {
        resources[label] = filename;
      }
    });
  }

  void publishCourse() {
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    if (title.length < 3 || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ajoutez un titre (3 caractères minimum) et une description.',
          ),
        ),
      );
      return;
    }
    if (CourseCatalog.courses.any(
      (course) => course.title.toLowerCase() == title.toLowerCase(),
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Un cours porte déjà ce titre.')),
      );
      return;
    }
    final courseIcon = switch (category) {
      'Design' => Icons.palette_outlined,
      'Programmation' => Icons.phone_android_rounded,
      'Business' => Icons.business_center_outlined,
      _ => Icons.language_rounded,
    };
    CourseCatalog.courses.add(
      AppCourse(
        title: title,
        description: description,
        category: category,
        lessons: modules.isEmpty ? 1 : modules.length,
        icon: courseIcon,
        color: const Color(0xFFDDD6FE),
      ),
    );
    titleController.clear();
    descriptionController.clear();
    setState(() {
      modules.clear();
      resources.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cours publié dans le catalogue étudiant.')),
    );
    widget.onCourseCreated?.call();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFE6EBF5),
                child: Icon(Icons.person_rounded, color: Color(0xFF4F46E5)),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bienvenue !',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                    Text(
                      'Marie Dupont',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => showNotifications(context),
                icon: Icon(Icons.notifications_none, size: 28),
              ),
            ],
          ),
          const SizedBox(height: 26),
          const Text(
            'Créer un nouveau cours',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Structurez le contenu, les ressources et les exercices.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: titleController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Titre du cours',
              hintText: 'Ex. Introduction à la conception UI',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: descriptionController,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Description',
              hintText: 'Présentez les objectifs et le contenu du cours.',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(labelText: 'Catégorie'),
            items: const [
              DropdownMenuItem(value: 'Design', child: Text('Design')),
              DropdownMenuItem(
                value: 'Programmation',
                child: Text('Programmation'),
              ),
              DropdownMenuItem(value: 'Business', child: Text('Business')),
              DropdownMenuItem(value: 'Langue', child: Text('Langue')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => category = value);
            },
          ),
          const SizedBox(height: 18),
          const Text(
            'Ressources du module',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          _UploadField(
            icon: Icons.picture_as_pdf_outlined,
            label: 'PDF du cours',
            filename: resources['PDF du cours'],
            onTap: () => attachResource('PDF du cours'),
          ),
          const SizedBox(height: 10),
          _UploadField(
            icon: Icons.assignment_outlined,
            label: 'Exercices et corrigés',
            filename: resources['Exercices et corrigés'],
            onTap: () => attachResource('Exercices et corrigés'),
          ),
          const SizedBox(height: 10),
          _UploadField(
            icon: Icons.play_circle_outline,
            label: 'Vidéo pédagogique',
            filename: resources['Vidéo pédagogique'],
            onTap: () => attachResource('Vidéo pédagogique'),
          ),
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF4F46E5),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: addModule,
            child: const Text('Ajouter un module'),
          ),
          if (modules.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final module in modules)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(module),
                  trailing: IconButton(
                    onPressed: () => setState(() => modules.remove(module)),
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Supprimer le module',
                  ),
                ),
              ),
          ],
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: publishCourse,
            icon: const Icon(Icons.publish_rounded),
            label: const Text('Publier le cours'),
          ),
        ],
      ),
    );
  }
}

class _UploadField extends StatelessWidget {
  const _UploadField({
    required this.icon,
    required this.label,
    required this.filename,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? filename;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon),
        title: Text(filename ?? label),
        subtitle: Text(filename == null ? 'Aperçu de pièce jointe' : label),
        trailing: Icon(filename == null ? Icons.add : Icons.edit_outlined),
      ),
    );
  }
}
