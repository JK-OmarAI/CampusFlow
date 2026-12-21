enum FocusMode {
  study,
  shortBreak;

  String get label => this == FocusMode.study ? 'Focus' : 'Break';
}

class FocusSession {
  final String id;
  final String? courseId;
  final int durationMinutes;
  final DateTime completedAt;
  final FocusMode mode;
  final bool isSample;

  const FocusSession({
    required this.id,
    this.courseId,
    required this.durationMinutes,
    required this.completedAt,
    this.mode = FocusMode.study,
    this.isSample = false,
  });

  FocusSession copyWith({
    String? courseId,
    bool clearCourse = false,
    int? durationMinutes,
    DateTime? completedAt,
    FocusMode? mode,
    bool? isSample,
  }) {
    return FocusSession(
      id: id,
      courseId: clearCourse ? null : (courseId ?? this.courseId),
      durationMinutes: durationMinutes ?? this.durationMinutes,
      completedAt: completedAt ?? this.completedAt,
      mode: mode ?? this.mode,
      isSample: isSample ?? this.isSample,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'courseId': courseId,
    'durationMinutes': durationMinutes,
    'completedAt': completedAt.toIso8601String(),
    'mode': mode.name,
    'isSample': isSample,
  };

  factory FocusSession.fromJson(Map<String, dynamic> json) {
    return FocusSession(
      id: json['id'] as String,
      courseId: json['courseId'] as String?,
      durationMinutes: json['durationMinutes'] as int,
      completedAt: DateTime.parse(json['completedAt'] as String),
      mode: json['mode'] == FocusMode.shortBreak.name
          ? FocusMode.shortBreak
          : FocusMode.study,
      isSample: (json['isSample'] as bool?) ?? false,
    );
  }
}
