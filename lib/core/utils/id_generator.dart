import 'dart:math';

/// Generates stable, collision-resistant local record IDs without extra packages.
class IdGenerator {
  static final Random _random = Random();
  static int _counter = 0;

  static String next(String prefix) {
    _counter = (_counter + 1) % 100000;
    final ts = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final rand = _random.nextInt(46656).toRadixString(36).padLeft(3, '0');
    return '${prefix}_${ts}_${_counter}_$rand';
  }
}
