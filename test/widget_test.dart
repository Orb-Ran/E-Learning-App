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

  testWidgets('Teacher shell uses its own dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ELearningApp());
    await tester.pumpWidget(const MaterialApp(home: TeacherShell()));
    expect(find.text('Votre tableau de bord'), findsOneWidget);
    expect(find.text('Cours récents'), findsOneWidget);
  });
}
