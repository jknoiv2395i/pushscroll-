class AppConstants {
  // App Information
  static const String appName = 'Pushscroll';
  static const String appTagline = 'One Exercise Rep = One Minute of App Access';
  static const String appVersion = '1.0.0';
  
  // Subscription Plans
  static const int monthlyPrice = 990; // INR
  static const int yearlyPrice = 2900; // INR
  static const double yearlyMonthlyEquivalent = 241.66; // INR
  static const int trialDays = 7;
  
  // Time Bank System
  static const int repToMinuteRatio = 1; // 1 rep = 1 minute
  static const int initialTimeBalance = 0;
  static const int lowBalanceThreshold = 10; // minutes
  
  // Exercise Types
  static const String pushups = 'pushups';
  static const String squats = 'squats';
  
  // Exercise Validation
  static const int minElbowAngle = 80;
  static const int maxElbowAngle = 100;
  static const int minKneeAngle = 80;
  static const int maxKneeAngle = 100;
  static const int minTempoMs = 800;
  static const int maxTempoMs = 2500;
  
  // Camera Settings
  static const int cameraResolution = 720;
  static const int cameraFps = 30;
  
  // Storage Keys
  static const String userProfileKey = 'user_profile';
  static const String timeBalanceKey = 'time_balance';
  static const String blockedAppsKey = 'blocked_apps';
  static const String exerciseHistoryKey = 'exercise_history';
  static const String subscriptionKey = 'subscription';
  static const String onboardingCompletedKey = 'onboarding_completed';
  static const String instagramUsageKey = 'instagram_usage';
  static const String blockingActiveKey = 'blocking_active';
  
  // Animation Durations
  static const int fastAnimationMs = 200;
  static const int normalAnimationMs = 300;
  static const int slowAnimationMs = 500;
  
  // API Endpoints (if needed for future backend integration)
  static const String baseUrl = 'https://api.pushscroll.app';
  static const String analyticsEndpoint = '/analytics';
  static const String subscriptionEndpoint = '/subscription';
  
  // Notification IDs
  static const int reminderNotificationId = 1001;
  static const int lowBalanceNotificationId = 1002;
  static const int achievementNotificationId = 1003;
  static const int streakNotificationId = 1004;
  
  // Achievement Thresholds
  static const int firstExerciseAchievement = 1;
  static const int weekStreakAchievement = 7;
  static const int monthStreakAchievement = 30;
  static const int hundredRepsAchievement = 100;
  static const int thousandRepsAchievement = 1000;
  
  // App Package Names for Blocking
  static const List<String> commonBlockedApps = [
    'com.instagram.android',
    'com.google.android.youtube',
    'com.twitter.android',
    'com.facebook.katana',
    'com.snapchat.android',
    'com.tiktok.android',
    'com.whatsapp',
    'com.netflix.mediaclient',
    'com.spotify.music',
    'com.discord',
  ];
}
