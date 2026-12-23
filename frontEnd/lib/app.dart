import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'auth.dart';

import 'package:flutter_localizations/flutter_localizations.dart'
    as localizations
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;

class AppColors {
  static const primary = Color(0xFF4F46E5);
  static const navy = Color(0xFF172554);
  static const accent = Color(0xFF22D3EE);
  static const background = Color(0xFFF6F7FB);
  static const text = Color(0xFF18203A);
  static const muted = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
}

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
          scaffoldBackgroundColor: AppColors.background,
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            hintStyle: const TextStyle(color: AppColors.muted),
            labelStyle: const TextStyle(color: Color(0xFF334155)),
            prefixIconColor: AppColors.muted,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.8,
              ),
            ),
          ),
          textSelectionTheme: const TextSelectionThemeData(
            cursorColor: AppColors.primary,
            selectionColor: Color(0x334F46E5),
            selectionHandleColor: AppColors.primary,
          ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary,
            surface: AppColors.background,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.background,
            foregroundColor: AppColors.text,
            elevation: 0,
            scrolledUnderElevation: 0,
            titleTextStyle: TextStyle(
              color: AppColors.text,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 50),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: const Size(0, 48),
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          chipTheme: ChipThemeData(
            backgroundColor: Colors.white,
            selectedColor: const Color(0xFFE9E7FF),
            side: const BorderSide(color: AppColors.border),
            labelStyle: const TextStyle(
              color: Color(0xFF334155),
              fontWeight: FontWeight.w600,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          checkboxTheme: CheckboxThemeData(
            fillColor: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? AppColors.primary
                  : null,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          progressIndicatorTheme: const ProgressIndicatorThemeData(
            color: AppColors.primary,
            linearTrackColor: Color(0xFFE7E9F2),
            linearMinHeight: 7,
          ),
          snackBarTheme: SnackBarThemeData(
            backgroundColor: AppColors.text,
            contentTextStyle: const TextStyle(color: Colors.white),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          textTheme: const TextTheme(
            bodyLarge: TextStyle(color: AppColors.text),
            headlineMedium: TextStyle(
              color: AppColors.text,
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
      'welcomeText': 'Des cours simples, des compétences utiles et une progression qui vous ressemble.',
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
