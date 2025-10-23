class InstagramUsage {
  final String id;
  final DateTime timestamp;
  final int reelViews;
  final int timeSpent; // in seconds
  final int sessionDuration; // in seconds
  final String? appVersion;
  final Map<String, dynamic>? metadata;

  const InstagramUsage({
    required this.id,
    required this.timestamp,
    required this.reelViews,
    required this.timeSpent,
    required this.sessionDuration,
    this.appVersion,
    this.metadata,
  });

  factory InstagramUsage.fromJson(Map<String, dynamic> json) {
    return InstagramUsage(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      reelViews: json['reelViews'] as int,
      timeSpent: json['timeSpent'] as int,
      sessionDuration: json['sessionDuration'] as int,
      appVersion: json['appVersion'] as String?,
      metadata: json['metadata'] != null 
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'reelViews': reelViews,
      'timeSpent': timeSpent,
      'sessionDuration': sessionDuration,
      'appVersion': appVersion,
      'metadata': metadata,
    };
  }

  InstagramUsage copyWith({
    String? id,
    DateTime? timestamp,
    int? reelViews,
    int? timeSpent,
    int? sessionDuration,
    String? appVersion,
    Map<String, dynamic>? metadata,
  }) {
    return InstagramUsage(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      reelViews: reelViews ?? this.reelViews,
      timeSpent: timeSpent ?? this.timeSpent,
      sessionDuration: sessionDuration ?? this.sessionDuration,
      appVersion: appVersion ?? this.appVersion,
      metadata: metadata ?? this.metadata,
    );
  }

  // Helper methods
  String get formattedTimeSpent {
    final minutes = timeSpent ~/ 60;
    final seconds = timeSpent % 60;
    return '${minutes}m ${seconds}s';
  }

  String get formattedSessionDuration {
    final minutes = sessionDuration ~/ 60;
    final seconds = sessionDuration % 60;
    return '${minutes}m ${seconds}s';
  }

  double get averageTimePerReel {
    if (reelViews == 0) return 0.0;
    return timeSpent / reelViews;
  }

  bool get isLongSession => sessionDuration > 300; // 5 minutes
  bool get isHighUsage => reelViews > 10;
}
