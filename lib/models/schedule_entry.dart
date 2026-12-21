class ScheduleEntry {
  final String id;
  final String courseId;
  final int dayOfWeek; // 1 = Monday .. 7 = Sunday
  final int startMinutes; // minutes from midnight (0..1439)
  final int endMinutes; // minutes from midnight (1..1440)
  final String location;
  final String note;
  final bool isSample;

  const ScheduleEntry({
    required this.id,
    required this.courseId,
    required this.dayOfWeek,
    required this.startMinutes,
    required this.endMinutes,
    required this.location,
    this.note = '',
    this.isSample = false,
  });

  bool overlapsWith(ScheduleEntry other) {
    if (id == other.id) return false;
    if (dayOfWeek != other.dayOfWeek) return false;
    return startMinutes < other.endMinutes && other.startMinutes < endMinutes;
  }

  ScheduleEntry copyWith({
    String? courseId,
    int? dayOfWeek,
    int? startMinutes,
    int? endMinutes,
    String? location,
    String? note,
    bool? isSample,
  }) {
    return ScheduleEntry(
      id: id,
      courseId: courseId ?? this.courseId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startMinutes: startMinutes ?? this.startMinutes,
      endMinutes: endMinutes ?? this.endMinutes,
      location: location ?? this.location,
      note: note ?? this.note,
      isSample: isSample ?? this.isSample,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'courseId': courseId,
    'dayOfWeek': dayOfWeek,
    'startMinutes': startMinutes,
    'endMinutes': endMinutes,
    'location': location,
    'note': note,
    'isSample': isSample,
  };

  factory ScheduleEntry.fromJson(Map<String, dynamic> json) {
    return ScheduleEntry(
      id: json['id'] as String,
      courseId: json['courseId'] as String,
      dayOfWeek: json['dayOfWeek'] as int,
      startMinutes: json['startMinutes'] as int,
      endMinutes: json['endMinutes'] as int,
      location: (json['location'] as String?) ?? '',
      note: (json['note'] as String?) ?? '',
      isSample: (json['isSample'] as bool?) ?? false,
    );
  }
}
