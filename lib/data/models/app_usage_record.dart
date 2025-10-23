import 'package:json_annotation/json_annotation.dart';

part 'app_usage_record.g.dart';

@JsonSerializable()
class AppUsageRecord {
  final String id;
  final String userId;
  final String appPackage;
  final String appName;
  final DateTime date;
  final int minutesUsed;
  final int timesOpened;
  final List<UsageSession> sessions;
  final DateTime createdAt;

  const AppUsageRecord({
    required this.id,
    required this.userId,
    required this.appPackage,
    required this.appName,
    required this.date,
    required this.minutesUsed,
    required this.timesOpened,
    required this.sessions,
    required this.createdAt,
  });

  factory AppUsageRecord.fromJson(Map<String, dynamic> json) =>
      _$AppUsageRecordFromJson(json);

  Map<String, dynamic> toJson() => _$AppUsageRecordToJson(this);

  AppUsageRecord copyWith({
    String? id,
    String? userId,
    String? appPackage,
    String? appName,
    DateTime? date,
    int? minutesUsed,
    int? timesOpened,
    List<UsageSession>? sessions,
    DateTime? createdAt,
  }) {
    return AppUsageRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      appPackage: appPackage ?? this.appPackage,
      appName: appName ?? this.appName,
      date: date ?? this.date,
      minutesUsed: minutesUsed ?? this.minutesUsed,
      timesOpened: timesOpened ?? this.timesOpened,
      sessions: sessions ?? this.sessions,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

@JsonSerializable()
class UsageSession {
  final DateTime startTime;
  final DateTime endTime;
  final int durationMinutes;

  const UsageSession({
    required this.startTime,
    required this.endTime,
    required this.durationMinutes,
  });

  factory UsageSession.fromJson(Map<String, dynamic> json) =>
      _$UsageSessionFromJson(json);

  Map<String, dynamic> toJson() => _$UsageSessionToJson(this);

  UsageSession copyWith({
    DateTime? startTime,
    DateTime? endTime,
    int? durationMinutes,
  }) {
    return UsageSession(
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationMinutes: durationMinutes ?? this.durationMinutes,
    );
  }
}
