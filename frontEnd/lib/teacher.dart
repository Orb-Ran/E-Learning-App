import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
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
  int courseCount = 0;
  int studentCount = 0;

  @override
  void initState() {
    super.initState();
    _loadTeacherData();
  }

  Future<void> _loadTeacherData() async {
    try {
      await ApiClient.instance.loadCourses();
      final summary = await ApiClient.instance.loadTeacherSummary();
      if (!mounted) return;
      setState(() {
        courseCount = (summary['courseCount'] as num).toInt();
        studentCount = (summary['studentCount'] as num).toInt();
      });
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      TeacherHomeScreen(
        onCreateCourse: () => setState(() => index = 1),
        courseCount: courseCount,
        studentCount: studentCount,
      ),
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
  const TeacherHomeScreen({
    super.key,
    required this.onCreateCourse,
    required this.courseCount,
    required this.studentCount,
  });

  final VoidCallback onCreateCourse;
  final int courseCount;
  final int studentCount;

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bonjour, professeur',
                      style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                    ),
                    Text(
                      ApiClient.instance.currentUser?.name ?? 'Professeur',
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
          Row(
            children: [
              Expanded(
                child: _TeacherStat(
                  value: '$courseCount',
                  label: 'Cours actifs',
                  color: Color(0xFFEEF2FF),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _TeacherStat(
                  value: '$studentCount',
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
              students: '${course.enrollmentCount} étudiants',
              progress: course.averageProgress / 100,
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
  String name = ApiClient.instance.currentUser?.name ?? 'Professeur';
  String email = ApiClient.instance.currentUser?.email ?? '';
  String phone = ApiClient.instance.currentUser?.phone ?? '';

  Future<void> editProfile() async {
    final nameController = TextEditingController(text: name);
    final emailController = TextEditingController(text: email);
    final phoneController = TextEditingController(text: phone);
    final updatedProfile = await showDialog<(String, String, String)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier mon profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nom complet'),
            ),
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Adresse e-mail'),
            ),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Téléphone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (
              nameController.text.trim(),
              emailController.text.trim(),
              phoneController.text.trim(),
            )),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    if (!mounted || updatedProfile == null) return;
    if (updatedProfile.$1.isEmpty ||
        !updatedProfile.$2.contains('@') ||
        updatedProfile.$3.replaceAll(RegExp(r'\D'), '').length < 7) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vérifiez le nom, l’adresse e-mail et le téléphone.'),
        ),
      );
      return;
    }
    try {
      await ApiClient.instance.updateProfile(
        name: updatedProfile.$1,
        email: updatedProfile.$2,
        phone: updatedProfile.$3,
      );
      if (!mounted) return;
      setState(() {
        name = updatedProfile.$1;
        email = updatedProfile.$2;
        phone = updatedProfile.$3;
      });
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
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
    try {
      await ApiClient.instance.logout();
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
      return;
    }
    if (!mounted) return;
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
                Text(email, style: TextStyle(color: Color(0xFFCBD5E1))),
                Text(phone, style: TextStyle(color: Color(0xFFCBD5E1))),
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
              students: '${course.enrollmentCount} étudiants',
              progress: course.averageProgress / 100,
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
  final resources = <_PendingCourseResource>[];
  String category = 'Design';
  int? draftCourseId;
  bool uploading = false;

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

  Future<void> attachResource(String type) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: type == 'pdf'
          ? const ['pdf']
          : const ['mp4', 'webm', 'mov'],
    );
    if (!mounted || result.isEmpty) return;
    final maxSize = type == 'pdf' ? 25 * 1024 * 1024 : 200 * 1024 * 1024;
    final accepted = <_PendingCourseResource>[];
    final rejected = <String>[];
    for (final file in result) {
      final size = await file.length();
      if (size == null || size <= 0 || size > maxSize) {
        rejected.add(file.name);
      } else {
        accepted.add(
          _PendingCourseResource(file: file, type: type, size: size),
        );
      }
    }
    if (!mounted) return;
    setState(() => resources.addAll(accepted));
    if (rejected.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Fichier(s) ignoré(s), taille ou accès non pris en charge : ${rejected.join(', ')}',
          ),
        ),
      );
    }
  }

  Future<void> publishCourse() async {
    if (uploading) return;
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    if (draftCourseId == null && (title.length < 3 || description.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ajoutez un titre (3 caractères minimum) et une description.',
          ),
        ),
      );
      return;
    }
    if (draftCourseId == null &&
        CourseCatalog.courses.any(
          (course) => course.title.toLowerCase() == title.toLowerCase(),
        )) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Un cours porte déjà ce titre.')),
      );
      return;
    }
    try {
      setState(() => uploading = true);
      if (draftCourseId == null) {
        final course = await ApiClient.instance.createCourse(
          title: title,
          description: description,
          category: category,
          modules: List.of(modules),
        );
        draftCourseId = course.id;
      }
      final failedFiles = <String>[];
      for (final resource in List<_PendingCourseResource>.of(resources)) {
        try {
          await ApiClient.instance.uploadResource(
            courseId: draftCourseId!,
            fileName: resource.file.name,
            sizeBytes: resource.size,
            resourceType: resource.type,
            data: resource.file.readAsByteStream(),
          );
          resources.remove(resource);
        } on ApiClientException {
          failedFiles.add(resource.file.name);
        }
      }
      if (failedFiles.isNotEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Cours créé. Sélectionnez à nouveau les fichiers non envoyés : ${failedFiles.join(', ')}',
            ),
          ),
        );
        return;
      }
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
      return;
    } finally {
      if (mounted) setState(() => uploading = false);
    }
    if (!mounted) return;
    titleController.clear();
    descriptionController.clear();
    setState(() {
      modules.clear();
      resources.clear();
      draftCourseId = null;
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bienvenue !',
                      style: TextStyle(color: Color(0xFF64748B)),
                    ),
                    Text(
                      ApiClient.instance.currentUser?.name ?? 'Professeur',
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
            label: 'Sélectionner des PDF',
            filename:
                '${resources.where((file) => file.type == 'pdf').length} fichier(s)',
            onTap: () => attachResource('pdf'),
          ),
          const SizedBox(height: 10),
          _UploadField(
            icon: Icons.play_circle_outline,
            label: 'Sélectionner des vidéos',
            filename:
                '${resources.where((file) => file.type == 'video').length} fichier(s)',
            onTap: () => attachResource('video'),
          ),
          for (final resource in resources)
            ListTile(
              dense: true,
              leading: Icon(
                resource.type == 'pdf'
                    ? Icons.picture_as_pdf_outlined
                    : Icons.video_file_outlined,
              ),
              title: Text(resource.file.name),
              subtitle: Text(
                '${(resource.size / (1024 * 1024)).toStringAsFixed(1)} Mo',
              ),
              trailing: IconButton(
                onPressed: uploading
                    ? null
                    : () => setState(() => resources.remove(resource)),
                icon: const Icon(Icons.close),
              ),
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
            onPressed: uploading ? null : addModule,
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
            onPressed: uploading ? null : publishCourse,
            icon: const Icon(Icons.publish_rounded),
            label: Text(
              uploading
                  ? 'Envoi en cours…'
                  : draftCourseId == null
                  ? 'Publier le cours'
                  : 'Envoyer les fichiers restants',
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingCourseResource {
  const _PendingCourseResource({
    required this.file,
    required this.type,
    required this.size,
  });

  final PlatformFile file;
  final String type;
  final int size;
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
