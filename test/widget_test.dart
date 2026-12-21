import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:e_learning/main.dart';

void main() {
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
    await tester.pumpWidget(const ELearningApp());
    await tester.pumpWidget(const MaterialApp(home: TeacherShell()));
    expect(find.text('Votre tableau de bord'), findsOneWidget);
    expect(find.text('Cours récents'), findsOneWidget);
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
    await tester.pump();
    expect(find.textContaining('Inscription à'), findsOneWidget);
  });

  testWidgets('Teacher can publish a course to the student catalogue', (
    WidgetTester tester,
  ) async {
    const title = 'Cours de test publié';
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
}
