enum ExerciseType {
  pushups,
  squats,
  planks,
  burpees,
  jumpingJacks,
}

class ExerciseSession {
  final String id;
  final String userId;
  final ExerciseType exerciseType;
  final DateTime startTime;
  final DateTime endTime;
  final int repsCompleted;
  final int minutesEarned;
  final double averageFormScore;
  final List<RepData> repsData;
  final String? videoPath; // Local only
  final DateTime createdAt;

  const ExerciseSession({
    required this.id,
    required this.userId,
    required this.exerciseType,
    required this.startTime,
    required this.endTime,
    required this.repsCompleted,
    required this.minutesEarned,
    required this.averageFormScore,
    required this.repsData,
    this.videoPath,
    required this.createdAt,
  });

  // JSON serialization methods removed for preview

  ExerciseSession copyWith({
    String? id,
    String? userId,
    ExerciseType? exerciseType,
    DateTime? startTime,
    DateTime? endTime,
    int? repsCompleted,
    int? minutesEarned,
    double? averageFormScore,
    List<RepData>? repsData,
    String? videoPath,
    DateTime? createdAt,
  }) {
    return ExerciseSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      exerciseType: exerciseType ?? this.exerciseType,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      repsCompleted: repsCompleted ?? this.repsCompleted,
      minutesEarned: minutesEarned ?? this.minutesEarned,
      averageFormScore: averageFormScore ?? this.averageFormScore,
      repsData: repsData ?? this.repsData,
      videoPath: videoPath ?? this.videoPath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Duration get duration => endTime.difference(startTime);
  String get exerciseTypeName => exerciseType.name.toUpperCase();
}

class RepData {
  final int repNumber;
  final DateTime timestamp;
  final double formScore;
  final Map<String, double> keyAngles;
  final String feedback;

  const RepData({
    required this.repNumber,
    required this.timestamp,
    required this.formScore,
    required this.keyAngles,
    required this.feedback,
  });

  // JSON serialization methods removed for preview

  RepData copyWith({
    int? repNumber,
    DateTime? timestamp,
    double? formScore,
    Map<String, double>? keyAngles,
    String? feedback,
  }) {
    return RepData(
      repNumber: repNumber ?? this.repNumber,
      timestamp: timestamp ?? this.timestamp,
      formScore: formScore ?? this.formScore,
      keyAngles: keyAngles ?? this.keyAngles,
      feedback: feedback ?? this.feedback,
    );
  }
}
