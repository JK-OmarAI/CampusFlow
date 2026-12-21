import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../services/storage_service.dart';
import 'storage_provider.dart';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final storage = ref.watch(storageServiceProvider);
    final saved = storage.getString(StorageService.keyThemeMode);
    switch (saved) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        // Default to dark theme to showcase CampusFlow's signature dark navy palette.
        return ThemeMode.dark;
    }
  }

  Future<bool> setThemeMode(ThemeMode mode) async {
    final previous = state;
    state = mode;
    try {
      final storage = ref.read(storageServiceProvider);
      await storage.setString(StorageService.keyThemeMode, mode.name);
      return true;
    } on StorageException catch (e) {
      state = previous;
      ref.read(storageErrorProvider.notifier).state = e.message;
      return false;
    }
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
