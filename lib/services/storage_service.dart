import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Explicit exception thrown when local persistence fails.
class StorageException implements Exception {
  final String message;
  final Object? cause;

  const StorageException(this.message, [this.cause]);

  @override
  String toString() => 'StorageException: $message';
}

/// Thin, readable SharedPreferences wrapper with user-scoped keys
/// and explicit persistence failure handling.
class StorageService {
  static const String keyThemeMode = 'cf_theme_mode';
  static const String keyLocale = 'cf_locale';
  static const String keyUsers = 'cf_users';
  static const String keyActiveUserId = 'cf_active_user_id';
  static const String keyCourses = 'cf_courses';
  static const String keySchedule = 'cf_schedule';
  static const String keyTasks = 'cf_tasks';
  static const String keyFocusSessions = 'cf_focus_sessions';
  static const String keyFocusSettings = 'cf_focus_settings';
  static const String keyFocusTimerState = 'cf_focus_timer_state';
  static const String keyFavoriteBooks = 'cf_favorite_books';
  static const String keyHasSeededDemo = 'cf_has_seeded_demo';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  /// Scopes a base key to a specific authenticated user ID so accounts
  /// never leak academic data across local logins.
  static String scopedKey(String baseKey, String userId) =>
      '${baseKey}_$userId';

  bool hasSeededDemoForUser(String userId) =>
      _prefs.getBool(scopedKey(keyHasSeededDemo, userId)) ?? false;

  Future<void> markDemoSeededForUser(String userId) async {
    await setBool(scopedKey(keyHasSeededDemo, userId), true);
  }

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) async {
    try {
      final ok = await _prefs.setString(key, value);
      if (!ok) {
        throw StorageException('Failed to write value for "$key".');
      }
    } on StorageException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to write value for "$key".', e);
    }
  }

  Future<void> setBool(String key, bool value) async {
    try {
      final ok = await _prefs.setBool(key, value);
      if (!ok) {
        throw StorageException('Failed to write flag for "$key".');
      }
    } on StorageException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to write flag for "$key".', e);
    }
  }

  Future<void> remove(String key) async {
    try {
      final ok = await _prefs.remove(key);
      if (!ok) {
        throw StorageException('Failed to remove "$key".');
      }
    } on StorageException {
      rethrow;
    } catch (e) {
      throw StorageException('Failed to remove "$key".', e);
    }
  }

  List<Map<String, dynamic>> readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {
      // Ignore corrupt storage entries safely.
    }
    return [];
  }

  Future<void> writeJsonList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    await setString(key, jsonEncode(items));
  }

  Map<String, dynamic>? readJsonMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      // Ignore corrupt storage entries safely.
    }
    return null;
  }

  Future<void> writeJsonMap(String key, Map<String, dynamic> map) async {
    await setString(key, jsonEncode(map));
  }

  /// Clears all academic records for a specific user while preserving
  /// other users, auth accounts, theme, and language settings.
  Future<void> clearAcademicDataForUser(String userId) async {
    await remove(scopedKey(keyCourses, userId));
    await remove(scopedKey(keySchedule, userId));
    await remove(scopedKey(keyTasks, userId));
    await remove(scopedKey(keyFocusSessions, userId));
    await remove(scopedKey(keyFocusTimerState, userId));
    await remove(scopedKey(keyFavoriteBooks, userId));
  }
}
