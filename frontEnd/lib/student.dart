import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'auth.dart';
import 'app.dart';
import 'course.dart';

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int index = 0;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    try {
      await ApiClient.instance.loadCourses();
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = const [
      HomeScreen(),
      CoursesScreen(),
      ProgressScreen(),
      ProfileScreen(),
    ];
    final labels = [
      AppStrings.of(context, 'home'),
      AppStrings.of(context, 'courses'),
      'Ma progression',
      AppStrings.of(context, 'profile'),
    ];
    final icons = [
      Icons.home_rounded,
      Icons.menu_book_rounded,
      Icons.donut_large_rounded,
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final searchController = TextEditingController();
  final searchFocus = FocusNode();

  @override
  void dispose() {
    searchController.dispose();
    searchFocus.dispose();
    super.dispose();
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
                radius: 23,
                backgroundColor: Color(0xFFE8EEF8),
                child: Icon(Icons.person, color: Color(0xFF334155)),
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
                      ApiClient.instance.currentUser?.name ?? 'Étudiant',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => searchFocus.requestFocus(),
                icon: const Icon(Icons.search, size: 28),
              ),
              Stack(
                children: [
                  IconButton(
                    onPressed: () => showNotifications(context),
                    icon: const Icon(Icons.notifications_none, size: 28),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: IgnorePointer(
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          const SizedBox(height: 10),
          const Text(
            'Que souhaitez-vous apprendre aujourd’hui ?',
            style: TextStyle(
              fontSize: 28,
              height: 1.08,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Recherchez un cours ou explorez les formations disponibles.',
            style: TextStyle(color: Color(0xFF64748B), height: 1.4),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: searchController,
            focusNode: searchFocus,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Rechercher un cours ou un formateur',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Cours disponibles',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const CoursesScreen(),
                  ),
                ),
                child: const Text('Voir tout'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (searchController.text.isEmpty) const _FeaturedCourseCard(),
          const SizedBox(height: 14),
          for (final course in CourseCatalog.courses.where((course) {
            final query = searchController.text.trim().toLowerCase();
            return query.isEmpty ||
                course.title.toLowerCase().contains(query) ||
                course.category.toLowerCase().contains(query) ||
                course.description.toLowerCase().contains(query);
          }))
            _SimpleCourseTile(course: course),
          if (CourseCatalog.courses.where((course) {
            final query = searchController.text.trim().toLowerCase();
            return query.isEmpty ||
                course.title.toLowerCase().contains(query) ||
                course.category.toLowerCase().contains(query) ||
                course.description.toLowerCase().contains(query);
          }).isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('Aucun cours ne correspond à votre recherche.'),
            ),
        ],
      ),
    );
  }
}

class _FeaturedCourseCard extends StatelessWidget {
  const _FeaturedCourseCard();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openCourseDetails(context, CourseCatalog.courses.first),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 205,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4F46E5), Color(0xFF3478F6)],
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -35,
              top: -35,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .10),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Cours populaire',
                        style: TextStyle(
                          color: Color(0xFFBFDBFE),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Découvrir',
                          style: TextStyle(
                            color: Color(0xFF4F46E5),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const Text(
                    'Fondamentaux du design',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Composition · couleur · typographie',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: .48,
                          minHeight: 6,
                          backgroundColor: Colors.white24,
                          color: Color(0xFF67E8F9),
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        '48 %',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SimpleCourseTile extends StatelessWidget {
  const _SimpleCourseTile({required this.course});

  final AppCourse course;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openCourseDetails(context, course),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A0F172A),
              blurRadius: 14,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            leading: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: course.color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(course.icon, color: const Color(0xFF4F46E5)),
            ),
            title: Text(
              course.title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            subtitle: Text(
              course.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12,
                height: 1.3,
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_rounded),
          ),
        ),
      ),
    );
  }
}

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  final searchController = TextEditingController();
  String? selectedCategory;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = <String>[
      AppStrings.of(context, 'all'),
      AppStrings.of(context, 'design'),
      AppStrings.of(context, 'programming'),
      AppStrings.of(context, 'business'),
      AppStrings.of(context, 'language'),
    ];
    final categoryValues = <String, String>{
      categories[1]: 'Design',
      categories[2]: 'Programmation',
      categories[3]: 'Business',
      categories[4]: 'Langue',
    };
    final query = searchController.text.trim().toLowerCase();
    final filteredCourses = CourseCatalog.courses.where((course) {
      final matchesCategory =
          selectedCategory == null ||
          course.category == categoryValues[selectedCategory];
      final matchesSearch =
          query.isEmpty ||
          course.title.toLowerCase().contains(query) ||
          course.category.toLowerCase().contains(query) ||
          course.description.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        children: [
          Text(
            AppStrings.of(context, 'courses'),
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: AppStrings.of(context, 'search'),
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: categories.map((category) {
              final selected =
                  selectedCategory == category ||
                  (selectedCategory == null && category == categories.first);
              return ChoiceChip(
                label: Text(category),
                selected: selected,
                onSelected: (_) => setState(() {
                  selectedCategory = category == categories.first
                      ? null
                      : category;
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
          if (filteredCourses.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('Aucun cours ne correspond à ces filtres.'),
            ),
          for (final course in filteredCourses) _CourseTile(course: course),
        ],
      ),
    );
  }
}

class _CourseTile extends StatelessWidget {
  const _CourseTile({required this.course});

  final AppCourse course;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      child: InkWell(
        onTap: () => openCourseDetails(context, course),
        borderRadius: BorderRadius.circular(20),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: course.color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(course.icon, color: const Color(0xFF334155)),
          ),
          title: Text(
            course.title,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(course.subtitle),
          trailing: const Icon(Icons.arrow_forward_rounded),
        ),
      ),
    );
  }
}

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<AppCourse> courses = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final enrolledCourses = await ApiClient.instance.loadEnrolledCourses();
      if (mounted) setState(() => courses = enrolledCourses);
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            AppStrings.of(context, 'learning'),
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 18),
          if (loading)
            const Center(child: CircularProgressIndicator())
          else if (courses.isEmpty)
            const Text(
              'Inscrivez-vous à un cours pour suivre votre progression.',
            )
          else
            for (final course in courses)
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(14),
                  leading: CircleAvatar(
                    backgroundColor: course.color,
                    child: Icon(course.icon, color: const Color(0xFF334155)),
                  ),
                  title: Text(
                    course.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${course.completedLessons.length}/${course.lessons} leçons · ${course.progress.round()} %',
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: (course.progress / 100)
                              .clamp(0.0, 1.0)
                              .toDouble(),
                        ),
                      ],
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CourseLearningScreen(course: course),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String name = ApiClient.instance.currentUser?.name ?? 'Étudiant';
  String email = ApiClient.instance.currentUser?.email ?? '';
  String phone = ApiClient.instance.currentUser?.phone ?? '';
  List<AppCourse> enrolledCourses = [];

  @override
  void initState() {
    super.initState();
    _loadEnrolledCourses();
  }

  Future<void> _loadEnrolledCourses() async {
    try {
      final courses = await ApiClient.instance.loadEnrolledCourses();
      if (mounted) setState(() => enrolledCourses = courses);
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> editProfile() async {
    final nameController = TextEditingController(text: name);
    final emailController = TextEditingController(text: email);
    final phoneController = TextEditingController(text: phone);
    final updatedProfile = await showDialog<(String, String, String)>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nom complet'),
            ),
            const SizedBox(height: 12),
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
        content: const Text('Vous pourrez vous reconnecter à tout moment.'),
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
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF172554), Color(0xFF312E81)],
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
                    color: Color(0xFF4F46E5),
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
                SizedBox(height: 3),
                Text(email, style: TextStyle(color: Color(0xFFCBD5E1))),
                SizedBox(height: 3),
                Text(phone, style: TextStyle(color: Color(0xFFCBD5E1))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: editProfile,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Modifier'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFEF4444),
                  ),
                  onPressed: logout,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Quitter'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Vos cours',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const CoursesScreen(),
                  ),
                ),
                child: const Text('Voir tout'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final course in enrolledCourses.take(4))
                  _ProfileCourseCard(course: course),
                if (enrolledCourses.isEmpty)
                  const Text('Aucun cours suivi pour le moment.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCourseCard extends StatelessWidget {
  const _ProfileCourseCard({required this.course});

  final AppCourse course;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width - 52) / 2;
    return InkWell(
      onTap: () => openCourseDetails(context, course),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: width,
        height: 118,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEEF2FF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFDDE4FF)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(course.icon, color: const Color(0xFF4F46E5)),
            const Spacer(),
            Text(
              course.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF1E293B),
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
