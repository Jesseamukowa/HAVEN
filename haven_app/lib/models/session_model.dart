// Removed Cloud Firestore dependency; dates stored as ISO strings in maps.

enum SessionType { video, audio }

enum SessionStatus { scheduled, ongoing, completed, cancelled }

class CounselingSession {
  final String sessionId;
  final String studentId;
  final String counselorId;
  final String studentName;
  final String counselorName;
  final SessionType sessionType;
  final SessionStatus status;
  final DateTime scheduledTime;
  final DateTime? startTime;
  final DateTime? endTime;
  final int durationMinutes;
  final String? topic;
  final String? notes; // Private notes for counselor
  final String? channelName; // For Agora
  final String? token; // Agora token

  CounselingSession({
    required this.sessionId,
    required this.studentId,
    required this.counselorId,
    required this.studentName,
    required this.counselorName,
    required this.sessionType,
    this.status = SessionStatus.scheduled,
    required this.scheduledTime,
    this.startTime,
    this.endTime,
    this.durationMinutes = 30,
    this.topic,
    this.notes,
    this.channelName,
    this.token,
  });

  Map<String, dynamic> toMap() {
    return {
      'sessionId': sessionId,
      'studentId': studentId,
      'counselorId': counselorId,
      'studentName': studentName,
      'counselorName': counselorName,
      'sessionType': sessionType.name,
      'status': status.name,
      'scheduledTime': scheduledTime.toIso8601String(),
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'durationMinutes': durationMinutes,
      'topic': topic,
      'notes': notes,
      'channelName': channelName,
      'token': token,
    };
  }

  factory CounselingSession.fromMap(Map<String, dynamic> map) {
    return CounselingSession(
      sessionId: map['sessionId'] ?? '',
      studentId: map['studentId'] ?? '',
      counselorId: map['counselorId'] ?? '',
      studentName: map['studentName'] ?? '',
      counselorName: map['counselorName'] ?? '',
      sessionType: SessionType.values.firstWhere(
            (e) => e.name == map['sessionType'],
        orElse: () => SessionType.video,
      ),
      status: SessionStatus.values.firstWhere(
            (e) => e.name == map['status'],
        orElse: () => SessionStatus.scheduled,
      ),
      scheduledTime: map['scheduledTime'] is String
          ? DateTime.parse(map['scheduledTime'])
          : DateTime.tryParse(map['scheduledTime']?.toString() ?? '') ??
          DateTime.now(),
      startTime: map['startTime'] is String
          ? DateTime.parse(map['startTime'])
          : (map['startTime'] != null
          ? DateTime.tryParse(map['startTime'].toString())
          : null),
      endTime: map['endTime'] is String
          ? DateTime.parse(map['endTime'])
          : (map['endTime'] != null
          ? DateTime.tryParse(map['endTime'].toString())
          : null),
      durationMinutes: map['durationMinutes'] ?? 30,
      topic: map['topic'],
      notes: map['notes'],
      channelName: map['channelName'],
      token: map['token'],
    );
  }

  CounselingSession copyWith({
    String? sessionId,
    String? studentId,
    String? counselorId,
    String? studentName,
    String? counselorName,
    SessionType? sessionType,
    SessionStatus? status,
    DateTime? scheduledTime,
    DateTime? startTime,
    DateTime? endTime,
    int? durationMinutes,
    String? topic,
    String? notes,
    String? channelName,
    String? token,
  }) {
    return CounselingSession(
      sessionId: sessionId ?? this.sessionId,
      studentId: studentId ?? this.studentId,
      counselorId: counselorId ?? this.counselorId,
      studentName: studentName ?? this.studentName,
      counselorName: counselorName ?? this.counselorName,
      sessionType: sessionType ?? this.sessionType,
      status: status ?? this.status,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      topic: topic ?? this.topic,
      notes: notes ?? this.notes,
      channelName: channelName ?? this.channelName,
      token: token ?? this.token,
    );
  }

  Duration? get actualDuration {
    if (startTime != null && endTime != null) {
      return endTime!.difference(startTime!);
    }
    return null;
  }

  bool get isUpcoming =>
      status == SessionStatus.scheduled &&
          scheduledTime.isAfter(DateTime.now());

  bool get isOngoing => status == SessionStatus.ongoing;

  bool get isPast =>
      status == SessionStatus.completed ||
          (status == SessionStatus.scheduled &&
              scheduledTime.isBefore(DateTime.now()));
}
