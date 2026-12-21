import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/demo_manager_provider.dart';
import 'providers/focus_provider.dart';
import 'providers/locale_provider.dart';
import 'providers/storage_provider.dart';
import 'providers/theme_provider.dart';
import 'routing/app_router.dart';

class CampusFlowApp extends ConsumerStatefulWidget {
  const CampusFlowApp({super.key});

  @override
  ConsumerState<CampusFlowApp> createState() => _CampusFlowAppState();
}

class _CampusFlowAppState extends ConsumerState<CampusFlowApp>
    with WidgetsBindingObserver {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() {
      ref.read(demoDataManagerProvider).seedOnceForDemoUserIfNeeded();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Recover focus timer accurately from wall-clock timestamp after backgrounding.
      ref.read(focusProvider.notifier).syncWithClock();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final router = ref.watch(routerProvider);

    ref.listen<String?>(authProvider.select((s) => s.currentUser?.id), (
      prev,
      next,
    ) {
      if (next != null && next != prev) {
        Future.microtask(() {
          ref.read(demoDataManagerProvider).seedOnceForDemoUserIfNeeded();
        });
      }
    });

    ref.listen<String?>(storageErrorProvider, (prev, next) {
      if (next != null) {
        final l10n = AppLocalizations(locale);
        _messengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(l10n.storageErrorTitle)),
        );
        Future.microtask(() {
          ref.read(storageErrorProvider.notifier).state = null;
        });
      }
    });

    return MaterialApp.router(
      title: 'CampusFlow',
      scaffoldMessengerKey: _messengerKey,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
