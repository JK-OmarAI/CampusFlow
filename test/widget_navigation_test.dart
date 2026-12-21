import 'package:campusflow/app.dart';
import 'package:campusflow/providers/storage_provider.dart';
import 'package:campusflow/providers/theme_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'unauthenticated route guard redirects to login, demo login opens dashboard, and theme switches cleanly',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const CampusFlowApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Auth guard should show LoginScreen
      expect(find.text('Sign In'), findsWidgets);
      expect(find.byKey(const Key('login_demo_button')), findsOneWidget);

      // Sign in as Demo Student
      final demoBtn = find.byKey(const Key('login_demo_button'));
      await tester.ensureVisible(demoBtn);
      await tester.pumpAndSettle();
      await tester.tap(demoBtn);
      await tester.pumpAndSettle();

      // Should land on DashboardScreen with seeded courses & greeting
      expect(find.text('Weekly Task Progress'), findsOneWidget);
      expect(find.text('Courses'), findsWidgets);

      // Navigate to Tasks tab and add a new task
      await tester.tap(find.text('Tasks'));
      await tester.pumpAndSettle();
      expect(find.text('Assignments & Tasks'), findsOneWidget);

      await tester.tap(find.byKey(const Key('add_task_fab')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('task_title_field')),
        'Prepare Final Viva Slides',
      );
      await tester.tap(find.byKey(const Key('task_save_button')));
      await tester.pumpAndSettle();

      expect(find.text('Prepare Final Viva Slides'), findsOneWidget);

      // Navigate to Tools -> Profile & Settings -> switch to Light theme
      await tester.tap(find.text('Tools'));
      await tester.pumpAndSettle();
      final profileTile = find.text('Profile & Settings');
      await tester.ensureVisible(profileTile);
      await tester.pumpAndSettle();
      await tester.tap(profileTile);
      await tester.pumpAndSettle();

      final themeSelector = find.byKey(const Key('theme_mode_selector'));
      await tester.ensureVisible(themeSelector);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();

      // Verify persisted theme mode in provider container
      final container = ProviderScope.containerOf(
        tester.element(find.byType(CampusFlowApp)),
      );
      expect(container.read(themeModeProvider), ThemeMode.light);
    },
  );
}
