/// Utility helpers for formatting dates, times, and weekdays in English & Arabic.
class DateTimeUtils {
  static const List<String> weekdayNamesEn = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> weekdayNamesAr = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> weekdayShortEn = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> weekdayShortAr = [
    'إثن',
    'ثلا',
    'أرب',
    'خمي',
    'جمع',
    'سبت',
    'أحد',
  ];

  static const List<String> monthShortEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> monthShortAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String weekdayName(int dayOfWeek, {bool isArabic = false}) {
    final list = isArabic ? weekdayNamesAr : weekdayNamesEn;
    if (dayOfWeek < 1 || dayOfWeek > 7) return list.first;
    return list[dayOfWeek - 1];
  }

  static String weekdayAbbr(int dayOfWeek, {bool isArabic = false}) {
    final list = isArabic ? weekdayShortAr : weekdayShortEn;
    if (dayOfWeek < 1 || dayOfWeek > 7) return list.first;
    return list[dayOfWeek - 1];
  }

  /// Formats minutes from midnight (0..1439) as 12-hour time.
  static String formatMinutes(
    int minutesFromMidnight, {
    bool isArabic = false,
  }) {
    final clamped = minutesFromMidnight.clamp(0, 1439);
    final hour24 = clamped ~/ 60;
    final minute = clamped % 60;
    final period = isArabic
        ? (hour24 >= 12 ? 'م' : 'ص')
        : (hour24 >= 12 ? 'PM' : 'AM');
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minStr = minute.toString().padLeft(2, '0');
    return '$hour12:$minStr $period';
  }

  static String formatDate(DateTime dt, {bool isArabic = false}) {
    final months = isArabic ? monthShortAr : monthShortEn;
    if (isArabic) {
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    }
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  static String formatShortDate(DateTime dt, {bool isArabic = false}) {
    final months = isArabic ? monthShortAr : monthShortEn;
    if (isArabic) {
      return '${dt.day} ${months[dt.month - 1]}';
    }
    return '${months[dt.month - 1]} ${dt.day}';
  }

  static String formatTimerSeconds(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = safe ~/ 60;
    final seconds = safe % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  static String greetingForHour(int hour, {bool isArabic = false}) {
    if (isArabic) {
      if (hour < 12) return 'صباح الخير';
      if (hour < 17) return 'مساء الخير';
      return 'مساء النور';
    }
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static DateTime startOfDay(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
