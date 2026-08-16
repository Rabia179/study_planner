import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:study_planner/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'Study Planner app starts successfully',
        (WidgetTester tester) async {
      await tester.pumpWidget(const StudyPlannerApp());

      await tester.runAsync(() async {
        await Future.delayed(
          const Duration(milliseconds: 800),
        );
      });

      await tester.pump();

      // App should start successfully.
      expect(find.byType(StudyPlannerApp), findsOneWidget);
      expect(find.byType(StudyHomePage), findsOneWidget);
    },
  );
}