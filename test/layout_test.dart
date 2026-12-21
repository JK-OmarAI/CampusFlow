import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:campusflow/app.dart';
import 'package:campusflow/providers/storage_provider.dart';
import 'package:campusflow/providers/courses_provider.dart';
import 'package:campusflow/routing/app_router.dart';
import 'package:campusflow/services/storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const capture = bool.fromEnvironment('CAPTURE');
  for (final width in capture ? [390] : [320, 1024]) {
    for (final ar in capture ? [false] : [false, true]) {
      testWidgets('CampusFlow routes at $width, Arabic $ar', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(
          width.toDouble(),
          width == 320
              ? 568
              : width == 390
              ? 844
              : 1366,
        );
        addTearDown(tester.view.reset);
        if (capture) {
          await tester.runAsync(() async {
            final folder = Platform.environment['FONT_DIR'];
            for (final family in ['Roboto', 'MaterialIcons']) {
              final loader = FontLoader(family);
              for (final name
                  in family == 'Roboto'
                      ? [
                          'roboto-regular.ttf',
                          'roboto-medium.ttf',
                          'roboto-bold.ttf',
                        ]
                      : ['materialicons-regular.otf']) {
                loader.addFont(
                  File('$folder/$name')
                      .readAsBytes()
                      .then((b) => ByteData.sublistView(b)),
                );
              }
              await loader.load();
            }
          });
        }
        SharedPreferences.setMockInitialValues({
          StorageService.keyLocale: ar ? 'ar' : 'en',
          StorageService.keyThemeMode: ar ? 'light' : 'dark',
        });
        final prefs = await SharedPreferences.getInstance();
        final boundary = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: ProviderScope(
              overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
              child: const CampusFlowApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        Future<void> snapshot(String name) async {
          if (!capture) return;
          await tester.runAsync(() async {
            final obj =
                boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            final image = await obj.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            await Directory('docs').create();
            await File('docs/$name.png')
                .writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }

        final container = ProviderScope.containerOf(
          tester.element(find.byType(CampusFlowApp)),
        );
        final router = container.read(routerProvider);
        Future<void> visit(String path) async {
          router.go(path);
          await tester.pumpAndSettle();
          expect(router.state.uri.path, path);
        }

        await visit(AppRoutes.register);
        await visit(AppRoutes.login);
        final demo = find.byKey(const Key('login_demo_button'));
        await tester.ensureVisible(demo);
        await tester.pumpAndSettle();
        await tester.tap(demo);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, AppRoutes.dashboard);
        await snapshot('dashboard');
        await visit(AppRoutes.tools);
        expect(find.byType(GridView), findsOneWidget);
        await snapshot('tools');
        if (capture) return;
        await visit(AppRoutes.courses);
        await visit('/courses/${container.read(coursesProvider).first.id}');
        for (final route in [
          AppRoutes.tasks,
          AppRoutes.schedule,
          AppRoutes.gpa,
          AppRoutes.focus,
          AppRoutes.library,
          AppRoutes.analytics,
          AppRoutes.profile,
        ]) {
          await visit(route);
        }
      });
    }
  }
}
