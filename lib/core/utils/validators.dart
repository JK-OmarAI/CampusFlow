import '../l10n/app_localizations.dart';

/// Reusable input validators for forms across CampusFlow (English & Arabic).
class Validators {
  static String? requiredText(
    String? value, {
    String fieldName = 'This field',
    AppLocalizations? l10n,
  }) {
    if (value == null || value.trim().isEmpty) {
      return l10n?.fieldRequired(fieldName) ?? '$fieldName is required.';
    }
    return null;
  }

  static String? email(String? value, {AppLocalizations? l10n}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) {
      return l10n?.errEmailRequired ?? 'Email is required.';
    }
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(v)) {
      return l10n?.errEmailInvalid ?? 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value, {AppLocalizations? l10n}) {
    final v = value ?? '';
    if (v.isEmpty) {
      return l10n?.errPasswordRequired ?? 'Password is required.';
    }
    if (v.length < 6) {
      return l10n?.errPasswordShort ??
          'Password must be at least 6 characters.';
    }
    return null;
  }

  static String? positiveNumber(
    String? value, {
    String fieldName = 'Value',
    double min = 0.5,
    double max = 30.0,
    AppLocalizations? l10n,
  }) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) {
      return l10n?.fieldRequired(fieldName) ?? '$fieldName is required.';
    }
    final parsed = double.tryParse(v);
    if (parsed == null) {
      return l10n?.errValidNumber ?? 'Enter a valid number.';
    }
    if (parsed < min || parsed > max) {
      return l10n?.errNumberRange(fieldName, min, max) ??
          '$fieldName must be between $min and $max.';
    }
    return null;
  }

  static String? positiveInt(
    String? value, {
    String fieldName = 'Value',
    int min = 1,
    int max = 180,
    AppLocalizations? l10n,
  }) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) {
      return l10n?.fieldRequired(fieldName) ?? '$fieldName is required.';
    }
    final parsed = int.tryParse(v);
    if (parsed == null) {
      return l10n?.errWholeNumber ?? 'Enter a whole number.';
    }
    if (parsed < min || parsed > max) {
      return l10n?.errNumberRange(fieldName, min, max) ??
          '$fieldName must be between $min and $max.';
    }
    return null;
  }
}
