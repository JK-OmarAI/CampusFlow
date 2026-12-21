import 'dart:async';

import 'package:campusflow/app.dart';
import 'package:campusflow/models/book_item.dart';
import 'package:campusflow/models/focus_session.dart';
import 'package:campusflow/providers/auth_provider.dart';
import 'package:campusflow/providers/courses_provider.dart';
import 'package:campusflow/providers/focus_provider.dart';
import 'package:campusflow/providers/library_provider.dart';
import 'package:campusflow/providers/locale_provider.dart';
import 'package:campusflow/providers/storage_provider.dart';
import 'package:campusflow/providers/tasks_provider.dart';
import 'package:campusflow/screens/tools/gpa_calculator_screen.dart';
import 'package:campusflow/services/demo_seed_service.dart';
import 'package:campusflow/services/library_api_service.dart';
import 'package:campusflow/services/storage_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campusflow/core/l10n/app_localizations.dart';

class _ControlledLibraryApi extends LibraryApiService {
  final Map<String, Completer<LibrarySearchResult>> completers = {};

  @override
  Future<LibrarySearchResult> searchBooks(String query, {int page = 1}) {
    final c = Completer<LibrarySearchResult>();
    completers[query] = c;
    return c.future;
  }
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  group('User-data isolation & demo account protection', () {
    test(
      'isolates courses and tasks strictly per authenticated user',
      () async {
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        // Register User A and add data
        await container
            .read(authProvider.notifier)
            .register(
              name: 'User A',
              email: 'a@uni.edu',
              password: 'Password1!',
            );
        await container
            .read(coursesProvider.notifier)
            .addCourse(
              name: 'Physics I',
              code: 'PHY 101',
              instructor: 'Dr. A',
              creditHours: 3.0,
              colorValue: 0xFF6366F1,
              location: 'Lab A',
            );
        await container
            .read(tasksProvider.notifier)
            .addTask(
              title: 'User A Task',
              dueDate: DateTime.now().add(const Duration(days: 1)),
            );
        expect(container.read(coursesProvider).length, 1);
        expect(container.read(tasksProvider).length, 1);

        // Logout and register User B -> must see empty academic workspace
        await container.read(authProvider.notifier).logout();
        await container
            .read(authProvider.notifier)
            .register(
              name: 'User B',
              email: 'b@uni.edu',
              password: 'Password2!',
            );
        expect(container.read(coursesProvider), isEmpty);
        expect(container.read(tasksProvider), isEmpty);

        // Sign back into User A -> User A's data is intact
        await container.read(authProvider.notifier).logout();
        await container
            .read(authProvider.notifier)
            .login(email: 'a@uni.edu', password: 'Password1!');
        expect(container.read(coursesProvider).length, 1);
        expect(container.read(coursesProvider).first.name, 'Physics I');
        expect(container.read(tasksProvider).first.title, 'User A Task');
      },
    );

    test(
      'protects demo account email from being broken by profile edits',
      () async {
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);

        await container.read(authProvider.notifier).loginWithDemoAccount();
        final err = await container
            .read(authProvider.notifier)
            .updateProfile(name: 'Alex Updated', email: 'hijacked@other.com');
        expect(err, AuthErrorCode.demoEmailLocked);
        expect(
          container.read(authProvider).currentUser?.email,
          DemoSeedService.demoEmail,
        );

        // Updating only the display name is permitted and keeps demo login working
        final okErr = await container
            .read(authProvider.notifier)
            .updateProfile(
              name: 'Alex Updated',
              email: DemoSeedService.demoEmail,
            );
        expect(okErr, isNull);
        await container.read(authProvider.notifier).logout();
        final reloginErr = await container
            .read(authProvider.notifier)
            .loginWithDemoAccount();
        expect(reloginErr, isNull);
      },
    );
  });

  group('Focus timer persistence across restarts', () {
    test(
      'persists running timer and recovers elapsed session on cold restart',
      () async {
        final container1 = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container1.dispose);
        await container1.read(authProvider.notifier).loginWithDemoAccount();

        final notifier1 = container1.read(focusProvider.notifier);
        await notifier1.updateDurations(studyMinutes: 20, breakMinutes: 5);
        notifier1.start();
        await Future<void>.delayed(const Duration(milliseconds: 50));

        // Cold restart while timer is still running
        final container2 = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container2.dispose);
        final restored = container2.read(focusProvider);
        expect(restored.isRunning, isTrue);
        expect(restored.studyMinutes, 20);
        expect(restored.remainingSeconds, inInclusiveRange(19 * 60, 20 * 60));

        // Simulate saved targetEndTime in the past before another cold restart
        final storage = StorageService(prefs);
        final key = StorageService.scopedKey(
          StorageService.keyFocusTimerState,
          DemoSeedService.demoUserId,
        );
        await storage.writeJsonMap(key, {
          'mode': FocusMode.study.name,
          'remainingSeconds': 60,
          'isRunning': true,
          'targetEndTime': DateTime.now()
              .subtract(const Duration(minutes: 2))
              .toIso8601String(),
          'selectedCourseId': null,
        });

        final container3 = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container3.dispose);
        final afterElapsed = container3.read(focusProvider);
        expect(afterElapsed.isRunning, isFalse);
        expect(afterElapsed.history.length, 1);
        expect(afterElapsed.history.first.durationMinutes, 20);
      },
    );
  });

  group('Library search freshness', () {
    test('discards stale earlier async response when a newer search finishes first', () async {
      final fakeApi = _ControlledLibraryApi();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          libraryApiServiceProvider.overrideWithValue(fakeApi),
        ],
      );
      addTearDown(container.dispose);
      await container.read(authProvider.notifier).loginWithDemoAccount();

      final notifier = container.read(libraryProvider.notifier);
      final slowFirst = notifier.search('Old Query');
      final fastSecond = notifier.search('Fresh Query');

      // Resolve second (newer) query FIRST
      fakeApi.completers['Fresh Query']!.complete(
        const LibrarySearchResult(
          books: [
            BookItem(id: 'new_1', title: 'Fresh Book', author: 'Author B'),
          ],
          status: LibrarySearchStatus.success,
        ),
      );
      await fastSecond;
      expect(container.read(libraryProvider).results.first.title, 'Fresh Book');

      // Now resolve first (stale) query AFTERWARDS -> must be ignored
      fakeApi.completers['Old Query']!.complete(
        const LibrarySearchResult(
          books: [
            BookItem(id: 'old_1', title: 'Stale Book', author: 'Author A'),
          ],
          status: LibrarySearchStatus.success,
        ),
      );
      await slowFirst;

      final state = container.read(libraryProvider);
      expect(state.query, 'Fresh Query');
      expect(state.results.length, 1);
      expect(state.results.first.title, 'Fresh Book');
    });
  });

  group('Localization, RTL layout & GPA default behavior', () {
    test(
      'persists Arabic locale selection across container restarts',
      () async {
        final c1 = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(c1.dispose);

        await c1.read(localeProvider.notifier).setLocale(const Locale('ar'));
        expect(c1.read(localeProvider), const Locale('ar'));

        final c2 = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(c2.dispose);
        expect(c2.read(localeProvider), const Locale('ar'));
      },
    );

    testWidgets(
      'GPA calculator assumes no fictional grades when courses are empty or ungraded',
      (tester) async {
        final container = ProviderContainer(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        );
        addTearDown(container.dispose);
        await container.read(authProvider.notifier).loginWithDemoAccount();
        // Add one ungraded course (gradeLetter: null)
        await container
            .read(coursesProvider.notifier)
            .addCourse(
              name: 'Linear Algebra',
              code: 'MATH 210',
              instructor: 'Dr. Noor',
              creditHours: 3.0,
              colorValue: 0xFF6366F1,
              location: 'Room 201',
            );

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              locale: Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: GpaCalculatorScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('0.00'), findsOneWidget);
        expect(find.text('0.0'), findsOneWidget);
        expect(find.text('Select grade'), findsOneWidget);
      },
    );

    testWidgets(
      'switching to Arabic enables RTL directionality and renders Arabic UI cleanly',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
            child: const CampusFlowApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Tap language toggle on LoginScreen -> Arabic
        await tester.tap(find.byKey(const Key('login_language_toggle')));
        await tester.pumpAndSettle();

        // Verify RTL Directionality and Arabic text
        final ctx = tester.element(find.byKey(const Key('login_demo_button')));
        expect(Directionality.of(ctx), TextDirection.rtl);
        expect(find.text('تسجيل الدخول'), findsWidgets);

        // Sign in as Demo Student in Arabic and verify Arabic dashboard
        final demoBtn = find.byKey(const Key('login_demo_button'));
        await tester.ensureVisible(demoBtn);
        await tester.pumpAndSettle();
        await tester.tap(demoBtn);
        await tester.pumpAndSettle();

        expect(find.text('تقدم المهام الأسبوعي'), findsOneWidget);
      },
    );
  });
}
