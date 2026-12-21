import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Salted SHA-256 helper for local demo authentication.
/// Ensures plaintext passwords are never persisted to SharedPreferences.
class AuthCrypto {
  static final Random _random = Random.secure();

  static String generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPassword(String password, String salt) {
    final input = utf8.encode('$salt::$password');
    return sha256.convert(input).toString();
  }

  static bool verifyPassword(
    String password,
    String salt,
    String expectedHash,
  ) {
    final actualHash = hashPassword(password, salt);
    if (actualHash.length != expectedHash.length) return false;
    var diff = 0;
    for (var i = 0; i < actualHash.length; i++) {
      diff |= actualHash.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }
}
