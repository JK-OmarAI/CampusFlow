import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';
import 'storage_provider.dart';

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final storage = ref.watch(storageServiceProvider);
    final code = storage.getString(StorageService.keyLocale);
    if (code == 'ar') return const Locale('ar');
    return const Locale('en');
  }

  Future<bool> setLocale(Locale locale) async {
    final previous = state;
    state = locale;
    try {
      final storage = ref.read(storageServiceProvider);
      await storage.setString(StorageService.keyLocale, locale.languageCode);
      return true;
    } on StorageException catch (e) {
      state = previous;
      ref.read(storageErrorProvider.notifier).state = e.message;
      return false;
    }
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
