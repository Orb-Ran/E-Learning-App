import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as localizations
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;

void main() => runApp(const ELearningApp());

class ELearningApp extends StatefulWidget {
  const ELearningApp({super.key});

  @override
  State<ELearningApp> createState() => _ELearningAppState();
}

class _ELearningAppState extends State<ELearningApp> {
  String locale = 'fr';

  @override
  Widget build(BuildContext context) {
    return AppLocaleScope(
      locale: locale,
      setLocale: (value) => setState(() => locale = value),
      child: MaterialApp(
        title: 'NOVA Learning',
        debugShowCheckedModeBanner: false,
        locale: Locale(locale),
        supportedLocales: const [Locale('fr'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          localizations.GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF7F8FC),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF4F46E5),
            surface: const Color(0xFFF7F8FC),
          ),
          textTheme: const TextTheme(
            headlineMedium: TextStyle(
              color: Color(0xFF18203A),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        home: const WelcomeScreen(),
      ),
    );
  }
}

class AppLocaleScope extends InheritedWidget {
  const AppLocaleScope({
    super.key,
    required this.locale,
    required this.setLocale,
    required super.child,
  });

  final String locale;
  final ValueChanged<String> setLocale;

  static AppLocaleScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppLocaleScope>()!;

  @override
  bool updateShouldNotify(AppLocaleScope oldWidget) =>
      locale != oldWidget.locale;
}

class AppStrings {
  static const data = <String, Map<String, String>>{
    'fr': {
      'welcome': 'Apprendre,',
      'welcome2': 'à votre rythme.',
      'welcomeText':
          'Des cours simples, des compétences utiles et une progression qui vous ressemble.',
      'start': 'Commencer',
      'signin': 'J’ai déjà un compte',
      'home': 'Accueil',
      'courses': 'Cours',
      'progress': 'Progrès',
      'profile': 'Profil',
      'hello': 'Bonjour',
      'explore': 'Explorer',
      'search': 'Rechercher un cours',
      'continueLearning': 'Continuer l’apprentissage',
      'recommended': 'Recommandés pour vous',
      'seeAll': 'Voir tout',
      'completed': 'terminé',
      'lessons': 'leçons',
      'all': 'Tout',
      'design': 'Design',
      'programming': 'Programmation',
      'business': 'Business',
      'language': 'Langue',
      'fr': 'Français',
      'en': 'Anglais',
      'details': 'Détails du cours',
      'enroll': 'S’inscrire',
      'about': 'À propos',
      'learning': 'Votre apprentissage',
      'calendar': 'Emploi du temps',
      'editProfile': 'Modifier le profil',
    },
    'en': {
      'welcome': 'Learn',
      'welcome2': 'at your own pace.',
      'welcomeText':
          'Simple courses, useful skills and progress that fits your goals.',
      'start': 'Get started',
      'signin': 'I already have an account',
      'home': 'Home',
      'courses': 'Courses',
      'progress': 'Progress',
      'profile': 'Profile',
      'hello': 'Hello',
      'explore': 'Explore',
      'search': 'Search for a course',
      'continueLearning': 'Continue learning',
      'recommended': 'Recommended for you',
      'seeAll': 'See all',
      'completed': 'completed',
      'lessons': 'lessons',
      'all': 'All',
      'design': 'Design',
      'programming': 'Programming',
      'business': 'Business',
      'language': 'Language',
      'fr': 'French',
      'en': 'English',
      'details': 'Course details',
      'enroll': 'Enroll',
      'about': 'About',
      'learning': 'Your learning',
      'calendar': 'Schedule',
      'editProfile': 'Edit profile',
    },
  };

  static String of(BuildContext context, String key) {
    final locale = AppLocaleScope.of(context).locale;
    return data[locale]![key]!;
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFF172554),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'NOVA',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        _LanguagePill(
                          label: 'FR',
                          selected: locale.locale == 'fr',
                          onTap: () => locale.setLocale('fr'),
                        ),
                        _LanguagePill(
                          label: 'EN',
                          selected: locale.locale == 'en',
                          onTap: () => locale.setLocale('en'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                height: 210,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF243B78),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: const Icon(
                  Icons.auto_stories_rounded,
                  size: 112,
                  color: Color(0xFF67E8F9),
                ),
              ),
              const Spacer(),
              Text(
                '${AppStrings.of(context, 'welcome')}\n${AppStrings.of(context, 'welcome2')}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  height: 1.02,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.of(context, 'welcomeText'),
                style: const TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 16,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF67E8F9),
                    foregroundColor: const Color(0xFF172554),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: Text(
                    AppStrings.of(context, 'start'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: Text(
                    AppStrings.of(context, 'signin'),
                    style: const TextStyle(
                      color: Colors.white70,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguagePill extends StatelessWidget {
  const _LanguagePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFF172554) : Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String role = 'student';
  bool obscurePassword = true;
  bool remember = true;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void submit() {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (!email.contains('@') || password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Saisissez une adresse valide et un mot de passe de 6 caractères.',
          ),
        ),
      );
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => role == 'teacher'
            ? const TeacherShell()
            : const StudentShell(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final form = _LoginForm(
      role: role,
      obscurePassword: obscurePassword,
      remember: remember,
      emailController: emailController,
      passwordController: passwordController,
      onRoleChanged: (value) => setState(() => role = value),
      onObscureChanged: () =>
          setState(() => obscurePassword = !obscurePassword),
      onRememberChanged: (value) =>
          setState(() => remember = value ?? false),
      onSubmit: submit,
    );

    if (wide) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F6FB),
        body: Row(
          children: [
            const Expanded(flex: 5, child: _LoginInformationPanel()),
            Expanded(
              flex: 6,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(48),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: form,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const _LoginMobileHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              child: form,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginMobileHeader extends StatelessWidget {
  const _LoginMobileHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
      decoration: const BoxDecoration(
        color: Color(0xFF172554),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NOVA',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 24),
          Text(
            'Votre espace\nd’apprentissage',
            style: TextStyle(
              color: Colors.white,
              fontSize: 29,
              height: 1.05,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Cours, suivi de progression et échanges au même endroit.',
            style: TextStyle(color: Color(0xFFCBD5E1)),
          ),
        ],
      ),
    );
  }
}

class _LoginInformationPanel extends StatelessWidget {
  const _LoginInformationPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF172554), Color(0xFF312E81)],
        ),
      ),
      child: const SingleChildScrollView(
        padding: EdgeInsets.all(56),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'NOVA',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
              ),
            ),
            SizedBox(height: 90),
            Text(
              'L’apprentissage,\npensé pour avancer.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 42,
                height: 1.05,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 18),
            Text(
              'Une plateforme unique pour suivre les cours, accompagner les apprenants et donner vie aux compétences.',
              style: TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 16,
                height: 1.5,
              ),
            ),
            SizedBox(height: 34),
            _InfoFeature(
              icon: Icons.school_outlined,
              title: 'Pour les étudiants',
              text: 'Accédez à vos cours, ressources et évaluations.',
            ),
            SizedBox(height: 14),
            _InfoFeature(
              icon: Icons.person_search_outlined,
              title: 'Pour les enseignants',
              text: 'Suivez les groupes, publiez et mesurez les progrès.',
            ),
            SizedBox(height: 34),
            Text(
              'Plus de 120 parcours • interface simple • suivi personnalisé',
              style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoFeature extends StatelessWidget {
  const _InfoFeature({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF67E8F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF172554)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w800)),
                Text(text,
                    style: const TextStyle(
                        color: Color(0xFFCBD5E1), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({
    required this.role,
    required this.obscurePassword,
    required this.remember,
    required this.emailController,
    required this.passwordController,
    required this.onRoleChanged,
    required this.onObscureChanged,
    required this.onRememberChanged,
    required this.onSubmit,
  });

  final String role;
  final bool obscurePassword;
  final bool remember;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final ValueChanged<String> onRoleChanged;
  final VoidCallback onObscureChanged;
  final ValueChanged<bool?> onRememberChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Connexion',
          style: TextStyle(
            color: Color(0xFF18203A),
            fontSize: 34,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Retrouvez vos cours et votre espace personnel.',
          style: TextStyle(color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 24),
        const Text(
          'Je suis',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8EAF2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Expanded(
                child: _RoleButton(
                  label: 'Étudiant',
                  icon: Icons.school_outlined,
                  selected: role == 'student',
                  onTap: () => onRoleChanged('student'),
                ),
              ),
              Expanded(
                child: _RoleButton(
                  label: 'Professeur',
                  icon: Icons.person_search_outlined,
                  selected: role == 'teacher',
                  onTap: () => onRoleChanged('teacher'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text('Adresse e-mail',
            style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'nom@ecole.fr',
            prefixIcon: const Icon(Icons.mail_outline),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Mot de passe',
            style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: passwordController,
          obscureText: obscurePassword,
          decoration: InputDecoration(
            hintText: '6 caractères minimum',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              onPressed: onObscureChanged,
              icon: Icon(
                obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            Checkbox(value: remember, onChanged: onRememberChanged),
            const Text('Se souvenir de moi'),
            TextButton(
              onPressed: () {},
              child: const Text('Mot de passe oublié ?'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF4F46E5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: onSubmit,
            child: const Text(
              'Se connecter',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Row(
          children: [
            Expanded(child: Divider()),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text('nouveau sur NOVA ?',
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
            ),
            Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () {},
            child: const Text('Créer un compte'),
          ),
        ),
      ],
    );
  }
}

class _RoleButton extends StatelessWidget {
  const _RoleButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x140F172A),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected
                  ? const Color(0xFF4F46E5)
                  : const Color(0xFF64748B),
            ),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? const Color(0xFF4F46E5)
                    : const Color(0xFF64748B),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StudentShell extends StatefulWidget {
  const StudentShell({super.key});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [
      HomeScreen(),
      ProgressScreen(),
      ProfileScreen(),
    ];
    final labels = [
      AppStrings.of(context, 'home'),
      'Ma progression',
      AppStrings.of(context, 'profile'),
    ];
    final icons = [
      Icons.home_rounded,
      Icons.donut_large_rounded,
      Icons.person_rounded,
    ];

    return Scaffold(
      body: pages[index],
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
                            ? const Color(0xFF17151E)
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

class TeacherShell extends StatefulWidget {
  const TeacherShell({super.key});

  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [
      TeacherHomeScreen(),
      AddCourseScreen(),
      TeacherProfileScreen(),
    ];
    final labels = ['Tableau', 'Mes cours', 'Profil'];
    final icons = [
      Icons.dashboard_outlined,
      Icons.add_box_outlined,
      Icons.person_rounded,
    ];

    return Scaffold(
      body: pages[index],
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
                            ? const Color(0xFF172554)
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
  final courses = const [
    ('Fondamentaux du design', 'Découvrir les bases de la composition et de la couleur'),
    ('Marketing digital', 'Créer une stratégie digitale efficace et mesurable'),
    ('Développement mobile', 'Concevoir une application Flutter complète'),
  ];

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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bienvenue !',
                        style: TextStyle(color: Color(0xFF64748B))),
                    Text('Ai Oshino',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.search, size: 28),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.notifications_none, size: 28),
              ),
              Container(
                width: 8,
                height: 8,
                margin: const EdgeInsets.only(bottom: 18, right: 5),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const SizedBox(height: 10),
          const Text(
            'Que souhaitez-vous apprendre aujourd’hui ?',
            style: TextStyle(fontSize: 28, height: 1.08, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Recherchez un cours ou explorez les formations disponibles.',
            style: TextStyle(color: Color(0xFF64748B), height: 1.4),
          ),
          const SizedBox(height: 16),
          TextField(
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
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Cours disponibles',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Text('Voir tout',
                  style: TextStyle(color: Color(0xFF4F46E5), fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 12),
          const _FeaturedCourseCard(),
          const SizedBox(height: 14),
          for (final course in courses)
            _SimpleCourseTile(title: course.$1, description: course.$2),
        ],
      ),
    );
  }
}

class _FeaturedCourseCard extends StatelessWidget {
  const _FeaturedCourseCard();

  @override
  Widget build(BuildContext context) {
    return Container(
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
                    const Text('Cours populaire',
                        style: TextStyle(
                            color: Color(0xFFBFDBFE),
                            fontWeight: FontWeight.w700)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20)),
                      child: const Text('Découvrir',
                          style: TextStyle(
                              color: Color(0xFF4F46E5),
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                    ),
                  ],
                ),
                const Spacer(),
                const Text('Fondamentaux du design',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                const Text('Composition · couleur · typographie',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: .48,
                        minHeight: 6,
                        backgroundColor: Colors.white24,
                        color: Color(0xFF67E8F9),
                        borderRadius:
                            BorderRadius.all(Radius.circular(20)),
                      ),
                    ),
                    SizedBox(width: 10),
                    Text('48 %',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleCourseTile extends StatelessWidget {
  const _SimpleCourseTile({
    required this.title,
    required this.description,
  });

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: const Color(0xFFEEF2FF),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.menu_book_rounded,
              color: Color(0xFF4F46E5)),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        subtitle: Text(description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Color(0xFF64748B), fontSize: 12, height: 1.3)),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_horiz),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'continue', child: Text('Continuer')),
            PopupMenuItem(value: 'delete', child: Text('Supprimer')),
            PopupMenuItem(value: 'archive', child: Text('Archiver')),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text(AppStrings.of(context, 'seeAll'),
              style: const TextStyle(
                  color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      AppStrings.of(context, 'all'),
      AppStrings.of(context, 'design'),
      AppStrings.of(context, 'programming'),
      AppStrings.of(context, 'business'),
    ];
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
            children: categories
                .map((category) => Chip(
                      label: Text(category),
                      backgroundColor: category == categories.first
                          ? const Color(0xFFEEF2FF)
                          : Colors.white,
                    ))
                .toList(),
          ),
          const SizedBox(height: 8),
          const _CourseTile(
            title: 'Fondamentaux du design',
            subtitle: 'Design · 12 leçons',
            color: Color(0xFFDDD6FE),
            icon: Icons.palette_outlined,
          ),
          const _CourseTile(
            title: 'Développement mobile',
            subtitle: 'Programmation · 24 leçons',
            color: Color(0xFFBAE6FD),
            icon: Icons.phone_android_rounded,
          ),
          const _CourseTile(
            title: 'Stratégie d’entreprise',
            subtitle: 'Business · 18 leçons',
            color: Color(0xFFBBF7D0),
            icon: Icons.business_center_outlined,
          ),
        ],
      ),
    );
  }
}

class _CourseTile extends StatelessWidget {
  const _CourseTile({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: const Color(0xFF334155)),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_rounded),
      ),
    );
  }
}

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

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
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF172554),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fondamentaux du design',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text('68 % terminé',
                    style: TextStyle(color: Color(0xFF67E8F9))),
                SizedBox(height: 14),
                LinearProgressIndicator(
                  value: .68,
                  backgroundColor: Colors.white24,
                  color: Color(0xFF67E8F9),
                ),
              ],
            ),
          ),
          _SectionTitle(AppStrings.of(context, 'calendar')),
          const _LessonTile(
              title: 'Principes de composition', duration: '23 min'),
          const _LessonTile(
              title: 'Typographie essentielle', duration: '32 min'),
          const _LessonTile(
              title: 'Exercice pratique', duration: '48 min'),
        ],
      ),
    );
  }
}

class _LessonTile extends StatelessWidget {
  const _LessonTile({required this.title, required this.duration});

  final String title;
  final String duration;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFEEF2FF),
          child: Icon(Icons.play_arrow_rounded, color: Color(0xFF4F46E5)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: Text(duration),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
            child: const Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person_rounded,
                      size: 48, color: Color(0xFF4F46E5)),
                ),
                SizedBox(height: 10),
                Text('Marie Dupont',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800)),
                SizedBox(height: 3),
                Text('marie.dupont@nova.fr',
                    style: TextStyle(color: Color(0xFFCBD5E1))),
                SizedBox(height: 3),
                Text('+229 01 XX XX XX XX',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                  child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Modifier'))),
              const SizedBox(width: 10),
              Expanded(
                  child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFEF4444)),
                      onPressed: () {},
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Quitter'))),
            ],
          ),
          const SizedBox(height: 24),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Vos cours',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              Text('Voir tout',
                  style: TextStyle(
                      color: Color(0xFF4F46E5), fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 12),
          const Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _ProfileCourseCard(title: 'Design', icon: Icons.palette_outlined),
                _ProfileCourseCard(title: 'Marketing', icon: Icons.campaign_outlined),
                _ProfileCourseCard(title: 'Flutter', icon: Icons.phone_android_rounded),
                _ProfileCourseCard(title: 'Business', icon: Icons.business_center_outlined),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileCourseCard extends StatelessWidget {
  const _ProfileCourseCard({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.sizeOf(context).width - 52) / 2;
    return Container(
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
          Icon(icon, color: const Color(0xFF4F46E5)),
          const Spacer(),
          Text(title,
              style: const TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 16,
                  fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 23,
                backgroundColor: Color(0xFFE0E7FF),
                child: Icon(Icons.person_rounded, color: Color(0xFF172554)),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bonjour, professeur',
                        style: TextStyle(
                            color: Color(0xFF64748B), fontSize: 12)),
                    Text('Marie Dupont',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Icon(Icons.notifications_none_rounded),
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
                    value: '6', label: 'Cours actifs', color: Color(0xFFEEF2FF)),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _TeacherStat(
                    value: '148',
                    label: 'Étudiants',
                    color: Color(0xFFDCFCE7)),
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
                    color: Color(0xFFFFEDD5)),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _TeacherStat(
                    value: '82 %',
                    label: 'Assiduité',
                    color: Color(0xFFE0F2FE)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Cours récents',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          const _TeacherCourseTile(
              title: 'Fondamentaux du design',
              students: '42 étudiants',
              progress: .76),
          const _TeacherCourseTile(
              title: 'Marketing digital',
              students: '38 étudiants',
              progress: .61),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF172554),
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () {},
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
          Text(value,
              style:
                  const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          Text(label, style: const TextStyle(color: Color(0xFF475569))),
        ],
      ),
    );
  }
}

class _TeacherCourseTile extends StatelessWidget {
  const _TeacherCourseTile({
    required this.title,
    required this.students,
    required this.progress,
  });

  final String title;
  final String students;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(students,
              style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progress,
            color: const Color(0xFF4F46E5),
            backgroundColor: const Color(0xFFE8EAF2),
          ),
        ],
      ),
    );
  }
}

class TeacherProfileScreen extends StatelessWidget {
  const TeacherProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF172554),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person_rounded,
                      size: 48, color: Color(0xFF172554)),
                ),
                SizedBox(height: 10),
                Text('Marie Dupont',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800)),
                Text('Professeure · Design numérique',
                    style: TextStyle(color: Color(0xFFCBD5E1))),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.school_outlined),
            title: Text('Mes cours'),
            trailing: Icon(Icons.chevron_right),
          ),
          const SizedBox(height: 8),
          const ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.group_outlined),
            title: Text('Mes groupes'),
            trailing: Icon(Icons.chevron_right),
          ),
          const SizedBox(height: 8),
          const ListTile(
            tileColor: Colors.white,
            leading: Icon(Icons.assessment_outlined),
            title: Text('Rapports et statistiques'),
            trailing: Icon(Icons.chevron_right),
          ),
          const SizedBox(height: 18),
          FilledButton.tonal(
            onPressed: () {},
            child: const Text('Modifier mon profil'),
          ),
        ],
      ),
    );
  }
}

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final modules = <Map<String, String>>[];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFE6EBF5),
                child: Icon(Icons.person_rounded, color: Color(0xFF4F46E5)),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bienvenue !',
                        style: TextStyle(color: Color(0xFF64748B))),
                    Text('Marie Dupont',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Icon(Icons.search, size: 28),
              SizedBox(width: 10),
              Icon(Icons.notifications_none, size: 28),
            ],
          ),
          const SizedBox(height: 26),
          const Text('Créer un nouveau cours',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text(
            'Structurez le contenu, les ressources et les exercices.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          const Text('Titre du cours',
              style: TextStyle(fontWeight: FontWeight.w700)),
          const Text('Titre du cours'),
          const SizedBox(height: 6),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Ex. Introduction à la conception UI',
              filled: true,
              fillColor: Color(0xFFF8FAFC),
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Module 1',
              style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text('Titre du module'),
          const SizedBox(height: 6),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Ex. Fondamentaux de la composition',
              filled: true,
              fillColor: Color(0xFFF8FAFC),
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Ressources du module',
              style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          const _UploadField(
              icon: Icons.picture_as_pdf_outlined,
              label: 'PDF du cours'),
          const SizedBox(height: 10),
          const _UploadField(
              icon: Icons.assignment_outlined,
              label: 'Exercices et corrigés'),
          const SizedBox(height: 10),
          const _UploadField(
              icon: Icons.play_circle_outline,
              label: 'Vidéo pédagogique'),
          const SizedBox(height: 18),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF4F46E5),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              setState(() => modules.add({'title': 'Nouveau module'}));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Module ajouté')),
              );
            },
            child: const Text('Ajouter un module'),
          ),
          if (modules.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final module in modules)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(module['title'] ?? ''),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _UploadField extends StatelessWidget {
  const _UploadField({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
          const Icon(Icons.add, size: 22),
        ],
      ),
    );
  }
}

