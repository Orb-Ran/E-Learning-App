import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:e_learning/api_client.dart';
import 'package:e_learning/main.dart';

final _requestPaths = <String>[];

void main() {
  setUp(() {
    CourseCatalog.courses.clear();
    _requestPaths.clear();
    final client = MockClient((request) async {
      _requestPaths.add('${request.method} ${request.url.path}');
      final body = request.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(request.body) as Map<String, dynamic>;
      if (request.url.path == '/api/auth/login' ||
          request.url.path == '/api/auth/register') {
        return _jsonResponse({
          'token': 'widget-test-token',
          'user': {
            'id': 7,
            'name': body['name'] ?? 'Marie Dupont',
            'email': body['email'] ?? 'marie@example.com',
            'phone': body['phone'] ?? '+33123456789',
            'role': body['role'] ?? 'student',
          },
        });
      }
      if (request.url.path == '/api/courses' && request.method == 'GET') {
        return _jsonResponse({'courses': _courses});
      }
      if (request.url.path == '/api/courses' && request.method == 'POST') {
        return _jsonResponse({
          'course': {
            ...body,
            'id': 5,
            'lessons': (body['modules'] as List).isEmpty
                ? 1
                : (body['modules'] as List).length,
            'teacherId': 7,
            'enrolled': false,
          },
        }, statusCode: 201);
      }
      if (request.url.path == '/api/me/courses' && request.method == 'GET') {
        return _jsonResponse({'courses': []});
      }
      if (request.url.path == '/api/teacher/summary') {
        return _jsonResponse({
          'summary': {
            'courseCount': 5,
            'studentCount': 3,
            'averageProgress': 37,
          },
        });
      }
      if (request.url.path.endsWith('/enroll')) {
        return _jsonResponse({
          'message': 'Inscription enregistrée.',
        }, statusCode: 201);
      }
      if (request.url.path == '/api/me' && request.method == 'PATCH') {
        return _jsonResponse({
          'user': {'id': 7, ...body, 'role': 'student'},
        });
      }
      if (request.url.path == '/api/auth/logout') {
        return _jsonResponse({'message': 'Session fermée.'});
      }
      return _jsonResponse({
        'error': {'code': 'not_found', 'message': 'Not found.'},
      }, statusCode: 404);
    });
    ApiClient.instance
      ..setClientForTesting(client)
      ..token = null
      ..currentUser = null;
    addTearDown(client.close);
  });

  testWidgets('App starts in French onboarding', (WidgetTester tester) async {
    await tester.pumpWidget(const ELearningApp());
    expect(find.textContaining('Apprendre'), findsOneWidget);
    expect(find.text('Commencer'), findsOneWidget);
    expect(find.text('FR'), findsOneWidget);
  });

  testWidgets('Onboarding opens login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ELearningApp());
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    expect(find.text('Connexion'), findsOneWidget);
    expect(find.text('Étudiant'), findsOneWidget);
    expect(find.text('Professeur'), findsOneWidget);
  });

  testWidgets('Teacher shell uses its own dashboard', (
    WidgetTester tester,
  ) async {
    ApiClient.instance
      ..token = 'widget-test-token'
      ..currentUser = const AppUser(
        id: 7,
        name: 'Professeur',
        email: 'teacher@example.com',
        phone: '+33123456789',
        role: 'teacher',
      );
    await tester.pumpWidget(const MaterialApp(home: TeacherShell()));
    await tester.pumpAndSettle();
    expect(find.text('Votre tableau de bord'), findsOneWidget);
    expect(find.text('Cours récents'), findsOneWidget);
    expect(find.text('37 %'), findsOneWidget);
  });

  testWidgets('Student catalog refreshes from the API after loading', (
    WidgetTester tester,
  ) async {
    ApiClient.instance
      ..token = 'widget-test-token'
      ..currentUser = const AppUser(
        id: 7,
        name: 'Marie Dupont',
        email: 'marie@example.com',
        phone: '+33123456789',
        role: 'student',
      );
    await tester.pumpWidget(
      AppLocaleScope(
        locale: 'fr',
        setLocale: (_) {},
        child: const MaterialApp(home: StudentShell()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cours API personnalisé'), findsOneWidget);
    expect(find.text('Cours populaire'), findsNothing);
    expect(find.text('48 %'), findsNothing);
  });

  testWidgets('Student can search courses and open course details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ELearningApp());
    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).first,
      'etudiant@example.com',
    );
    await tester.enterText(find.byType(TextField).last, 'motdepasse');
    await tester.ensureVisible(find.text('Se connecter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cours').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Marketing');
    await tester.pumpAndSettle();
    expect(find.text('Marketing digital'), findsOneWidget);
    expect(find.text('Fondamentaux du design'), findsNothing);

    await tester.tap(find.text('Marketing digital'));
    await tester.pumpAndSettle();
    expect(find.text('Détails du cours'), findsOneWidget);
    await tester.tap(find.text('Commencer ce cours'));
    await tester.pumpAndSettle();
    expect(find.text('Votre apprentissage'), findsOneWidget);
  });

  testWidgets('Teacher can publish a course to the student catalogue', (
    WidgetTester tester,
  ) async {
    const title = 'Cours de test publié';
    ApiClient.instance
      ..token = 'widget-test-token'
      ..currentUser = const AppUser(
        id: 7,
        name: 'Professeur',
        email: 'teacher@example.com',
        phone: '+33123456789',
        role: 'teacher',
      );
    CourseCatalog.courses.removeWhere((course) => course.title == title);
    addTearDown(
      () =>
          CourseCatalog.courses.removeWhere((course) => course.title == title),
    );
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AddCourseScreen())),
    );

    await tester.enterText(find.byType(TextField).first, title);
    await tester.enterText(
      find.byType(TextField).last,
      'Description de test du cours.',
    );
    await tester.scrollUntilVisible(
      find.text('Publier le cours'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publier le cours'));
    await tester.pumpAndSettle();

    expect(
      CourseCatalog.courses.any((course) => course.title == title),
      isTrue,
    );
  });

  testWidgets('Teacher can preview an owned course without enrolling', (
    WidgetTester tester,
  ) async {
    ApiClient.instance
      ..token = 'widget-test-token'
      ..currentUser = const AppUser(
        id: 7,
        name: 'Professeur',
        email: 'teacher@example.com',
        phone: '+33123456789',
        role: 'teacher',
      );
    const course = AppCourse(
      id: 42,
      title: 'Cours du professeur',
      description: 'Description du cours.',
      category: 'Design',
      lessons: 1,
      modules: ['Introduction'],
      icon: Icons.palette_outlined,
      color: Color(0xFFDDD6FE),
    );
    await tester.pumpWidget(
      const MaterialApp(home: CourseDetailsScreen(course: course)),
    );
    await tester.tap(find.text('Aperçu du cours'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Introduction'));
    await tester.pumpAndSettle();

    expect(find.text('Aperçu enseignant'), findsOneWidget);
    expect(find.text('Marquer comme terminée'), findsNothing);
    expect(_requestPaths.where((path) => path.endsWith('/enroll')), isEmpty);
  });

  testWidgets('Teacher reports show API course statistics, not demo values', (
    WidgetTester tester,
  ) async {
    await ApiClient.instance.loadCourses();
    await tester.pumpWidget(const MaterialApp(home: TeacherReportsScreen()));

    expect(find.text('Cours API personnalisé'), findsOneWidget);
    expect(find.text('37 % terminé · 5 inscription(s)'), findsOneWidget);
    expect(find.text('82 %'), findsNothing);
    expect(find.text('148'), findsNothing);
  });

  testWidgets('Teacher groups do not display fabricated group data', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: TeacherGroupsScreen()));

    expect(
      find.text('La gestion des groupes n’est pas encore disponible.'),
      findsOneWidget,
    );
    expect(find.text('Groupe A'), findsNothing);
  });
}

const _courses = [
  {
    'id': 1,
    'title': 'Fondamentaux du design',
    'description': 'Découvrir les bases de la composition, de la couleur et de la typographie.',
    'category': 'Design',
    'lessons': 12,
    'modules': <String>[],
    'resources': <dynamic>[],
    'teacherId': 1,
    'teacherName': 'NOVA Learning',
    'completedLessons': <int>[],
    'progress': 0,
    'enrollmentCount': 0,
    'averageProgress': 0,
    'enrolled': false,
  },
  {
    'id': 2,
    'title': 'Développement mobile',
    'description': 'Concevoir une application mobile avec Flutter.',
    'category': 'Programmation',
    'lessons': 24,
    'modules': <String>[],
    'resources': <dynamic>[],
    'teacherId': 1,
    'enrolled': false,
  },
  {
    'id': 3,
    'title': 'Stratégie d’entreprise',
    'description': 'Construire une stratégie claire et durable.',
    'category': 'Business',
    'lessons': 18,
    'modules': <String>[],
    'resources': <dynamic>[],
    'teacherId': 1,
    'enrolled': false,
  },
  {
    'id': 5,
    'title': 'Cours API personnalisé',
    'description': 'Cours chargé depuis le serveur.',
    'category': 'Design',
    'lessons': 2,
    'modules': <String>['Introduction', 'Conclusion'],
    'resources': <dynamic>[],
    'teacherId': 7,
    'teacherName': 'Professeur API',
    'completedLessons': <int>[],
    'progress': 0,
    'enrollmentCount': 5,
    'averageProgress': 37,
    'enrolled': false,
  },
  {
    'id': 4,
    'title': 'Marketing digital',
    'description': 'Créer une stratégie digitale efficace et mesurable.',
    'category': 'Business',
    'lessons': 16,
    'modules': <String>[],
    'resources': <dynamic>[],
    'teacherId': 1,
    'enrolled': false,
  },
];

http.Response _jsonResponse(Object body, {int statusCode = 200}) =>
    http.Response(
      jsonEncode(body),
      statusCode,
      headers: {'content-type': 'application/json'},
    );
