class Course {
  final String id;
  final String name;
  final String code;
  final String instructor;
  final double creditHours;
  final int colorValue;
  final String location;
  final String? gradeLetter;
  final int attendedClasses;
  final int totalClasses;
  final bool isSample;

  const Course({
    required this.id,
    required this.name,
    required this.code,
    required this.instructor,
    required this.creditHours,
    required this.colorValue,
    required this.location,
    this.gradeLetter,
    this.attendedClasses = 0,
    this.totalClasses = 0,
    this.isSample = false,
  });

  double get attendancePercent {
    if (totalClasses <= 0) return 0.0;
    return (attendedClasses / totalClasses).clamp(0.0, 1.0) * 100.0;
  }

  Course copyWith({
    String? name,
    String? code,
    String? instructor,
    double? creditHours,
    int? colorValue,
    String? location,
    String? gradeLetter,
    bool clearGrade = false,
    int? attendedClasses,
    int? totalClasses,
    bool? isSample,
  }) {
    return Course(
      id: id,
      name: name ?? this.name,
      code: code ?? this.code,
      instructor: instructor ?? this.instructor,
      creditHours: creditHours ?? this.creditHours,
      colorValue: colorValue ?? this.colorValue,
      location: location ?? this.location,
      gradeLetter: clearGrade ? null : (gradeLetter ?? this.gradeLetter),
      attendedClasses: attendedClasses ?? this.attendedClasses,
      totalClasses: totalClasses ?? this.totalClasses,
      isSample: isSample ?? this.isSample,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'code': code,
    'instructor': instructor,
    'creditHours': creditHours,
    'colorValue': colorValue,
    'location': location,
    'gradeLetter': gradeLetter,
    'attendedClasses': attendedClasses,
    'totalClasses': totalClasses,
    'isSample': isSample,
  };

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      name: json['name'] as String,
      code: (json['code'] as String?) ?? '',
      instructor: (json['instructor'] as String?) ?? '',
      creditHours: (json['creditHours'] as num).toDouble(),
      colorValue: json['colorValue'] as int,
      location: (json['location'] as String?) ?? '',
      gradeLetter: json['gradeLetter'] as String?,
      attendedClasses: (json['attendedClasses'] as int?) ?? 0,
      totalClasses: (json['totalClasses'] as int?) ?? 0,
      isSample: (json['isSample'] as bool?) ?? false,
    );
  }
}
