/// Standard 4.0-scale letter-grade mapping used by CampusFlow.
///
/// Note: This is a standard reference 4.0 scale provided for general
/// academic estimation. Individual universities may apply different
/// plus/minus weights or pass/fail rules.
class GpaScale {
  static const Map<String, double> gradePoints = {
    'A': 4.0,
    'A-': 3.7,
    'B+': 3.3,
    'B': 3.0,
    'B-': 2.7,
    'C+': 2.3,
    'C': 2.0,
    'C-': 1.7,
    'D+': 1.3,
    'D': 1.0,
    'F': 0.0,
  };

  static List<String> get grades => gradePoints.keys.toList(growable: false);

  static double? pointsFor(String? gradeLetter) {
    if (gradeLetter == null) return null;
    return gradePoints[gradeLetter.trim().toUpperCase()];
  }

  /// Calculates credit-weighted GPA from a list of (creditHours, gradeLetter).
  /// Entries without a valid grade or with <= 0 credits are ignored.
  static double calculateWeightedGpa(List<GpaEntry> entries) {
    double totalQualityPoints = 0;
    double totalCredits = 0;

    for (final entry in entries) {
      final pts = pointsFor(entry.gradeLetter);
      if (pts != null && entry.creditHours > 0) {
        totalQualityPoints += pts * entry.creditHours;
        totalCredits += entry.creditHours;
      }
    }

    if (totalCredits == 0) return 0.0;
    return totalQualityPoints / totalCredits;
  }
}

class GpaEntry {
  final String label;
  final double creditHours;
  final String gradeLetter;

  const GpaEntry({
    required this.label,
    required this.creditHours,
    required this.gradeLetter,
  });

  GpaEntry copyWith({String? label, double? creditHours, String? gradeLetter}) {
    return GpaEntry(
      label: label ?? this.label,
      creditHours: creditHours ?? this.creditHours,
      gradeLetter: gradeLetter ?? this.gradeLetter,
    );
  }
}
