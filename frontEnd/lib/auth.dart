import 'package:material_ui/material_ui.dart';

import 'api_client.dart';
import 'app.dart';
import 'student.dart';
import 'teacher.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocaleScope.of(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF111B3D), Color(0xFF242B68)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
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
                  const SizedBox(height: 32),
                  Container(
                    height: (MediaQuery.sizeOf(context).height * .32)
                        .clamp(150, 210)
                        .toDouble(),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF283A7A), Color(0xFF3549A0)],
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .1),
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          right: 24,
                          top: 20,
                          child: Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .07),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 28,
                          bottom: 20,
                          child: Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: .12),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Container(
                          width: 116,
                          height: 116,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .09),
                            borderRadius: BorderRadius.circular(34),
                          ),
                          child: const Icon(
                            Icons.auto_stories_rounded,
                            size: 70,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 34),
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
                  const SizedBox(height: 24),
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
  bool isSubmitting = false;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> submit() async {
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
    setState(() => isSubmitting = true);
    try {
      await ApiClient.instance.login(
        email: email,
        password: password,
        role: role,
      );
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
      setState(() => isSubmitting = false);
      return;
    }
    if (!mounted) return;
    setState(() => isSubmitting = false);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ApiClient.instance.currentUser?.role == 'teacher'
            ? const TeacherShell()
            : const StudentShell(),
      ),
    );
  }

  Future<void> resetPassword() async {
    final resetRequested = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mot de passe oublié ?'),
        content: TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Adresse e-mail',
            hintText: 'nom@ecole.fr',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              emailController.text.trim().contains('@'),
            ),
            child: const Text('Envoyer le lien'),
          ),
        ],
      ),
    );
    if (!mounted || resetRequested == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          resetRequested
              ? 'Un lien de réinitialisation a été préparé pour cette adresse.'
              : 'Saisissez une adresse e-mail valide.',
        ),
      ),
    );
  }

  void openRegistration() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RegistrationScreen(initialRole: role),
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
      onRememberChanged: (value) => setState(() => remember = value ?? false),
      onSubmit: submit,
      onForgotPassword: resetPassword,
      onRegister: openRegistration,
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
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF172554), Color(0xFF293879)],
        ),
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
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  text,
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 12,
                  ),
                ),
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
    required this.onForgotPassword,
    required this.onRegister,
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
  final VoidCallback onForgotPassword;
  final VoidCallback onRegister;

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
        const Text('Je suis', style: TextStyle(fontWeight: FontWeight.w700)),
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
        const Text(
          'Adresse e-mail',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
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
        const Text(
          'Mot de passe',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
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
              onPressed: onForgotPassword,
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
              child: Text(
                'nouveau sur NOVA ?',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
            ),
            Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: onRegister,
            child: const Text('Créer un compte'),
          ),
        ),
      ],
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key, required this.initialRole});

  final String initialRole;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  late String role = widget.initialRole;
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> createAccount() async {
    if (nameController.text.trim().isEmpty ||
        !emailController.text.trim().contains('@') ||
        phoneController.text.trim().replaceAll(RegExp(r'\D'), '').length < 7 ||
        passwordController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Complétez le nom, un e-mail valide, un téléphone et 6 caractères minimum.',
          ),
        ),
      );
      return;
    }
    try {
      await ApiClient.instance.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        password: passwordController.text,
        role: role,
      );
    } on ApiClientException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
      return;
    }
    if (!mounted) return;
    Navigator.pushAndRemoveUntil<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ApiClient.instance.currentUser?.role == 'teacher'
            ? const TeacherShell()
            : const StudentShell(),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Créer un compte')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Rejoignez NOVA',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Créez votre espace étudiant ou professeur.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 24),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'student', label: Text('Étudiant')),
              ButtonSegment(value: 'teacher', label: Text('Professeur')),
            ],
            selected: {role},
            onSelectionChanged: (selection) =>
                setState(() => role = selection.first),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nom complet'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Adresse e-mail'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Téléphone'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: passwordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Mot de passe'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: createAccount,
            child: const Text('Créer mon compte'),
          ),
        ],
      ),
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
