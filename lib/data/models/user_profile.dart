enum SubscriptionStatus {
  trial,
  active,
  expired,
  cancelled,
}

enum SubscriptionPlan {
  monthly,
  yearly,
}

enum ExerciseFrequencyGoal {
  never,
  oneToThreeWeek,
  threeToFiveWeek,
  everyday,
}

class UserProfile {
  final String id;
  final String email;
  final String displayName;
  final DateTime joinDate;
  final SubscriptionStatus subscriptionStatus;
  final SubscriptionPlan subscriptionPlan;
  final DateTime? subscriptionEndDate;
  final List<String> blockedApps;
  final ExerciseFrequencyGoal exerciseFrequencyGoal;
  final DateTime? reminderTime;
  final bool reminderEnabled;
  final int totalMinutesEarned;
  final int totalMinutesUsed;
  final int currentStreak;
  final int longestStreak;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.joinDate,
    required this.subscriptionStatus,
    required this.subscriptionPlan,
    this.subscriptionEndDate,
    required this.blockedApps,
    required this.exerciseFrequencyGoal,
    this.reminderTime,
    required this.reminderEnabled,
    required this.totalMinutesEarned,
    required this.totalMinutesUsed,
    required this.currentStreak,
    required this.longestStreak,
    required this.createdAt,
    required this.updatedAt,
  });

  // JSON serialization methods removed for preview

  UserProfile copyWith({
    String? id,
    String? email,
    String? displayName,
    DateTime? joinDate,
    SubscriptionStatus? subscriptionStatus,
    SubscriptionPlan? subscriptionPlan,
    DateTime? subscriptionEndDate,
    List<String>? blockedApps,
    ExerciseFrequencyGoal? exerciseFrequencyGoal,
    DateTime? reminderTime,
    bool? reminderEnabled,
    int? totalMinutesEarned,
    int? totalMinutesUsed,
    int? currentStreak,
    int? longestStreak,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      joinDate: joinDate ?? this.joinDate,
      subscriptionStatus: subscriptionStatus ?? this.subscriptionStatus,
      subscriptionPlan: subscriptionPlan ?? this.subscriptionPlan,
      subscriptionEndDate: subscriptionEndDate ?? this.subscriptionEndDate,
      blockedApps: blockedApps ?? this.blockedApps,
      exerciseFrequencyGoal: exerciseFrequencyGoal ?? this.exerciseFrequencyGoal,
      reminderTime: reminderTime ?? this.reminderTime,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      totalMinutesEarned: totalMinutesEarned ?? this.totalMinutesEarned,
      totalMinutesUsed: totalMinutesUsed ?? this.totalMinutesUsed,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get name => displayName;
  int get currentTimeBalance => totalMinutesEarned - totalMinutesUsed;
  bool get isSubscriptionActive => 
      subscriptionStatus == SubscriptionStatus.active || 
      subscriptionStatus == SubscriptionStatus.trial;
  bool get isOnTrial => subscriptionStatus == SubscriptionStatus.trial;
}

// TimeOfDay converter removed for preview
