import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  FirebaseAnalytics? _analytics;
  FirebaseCrashlytics? _crashlytics;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _analytics = FirebaseAnalytics.instance;
      _crashlytics = FirebaseCrashlytics.instance;

      // Set up crash reporting
      if (!kDebugMode) {
        FlutterError.onError = (errorDetails) {
          FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
        };
        
        PlatformDispatcher.instance.onError = (error, stack) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
          return true;
        };
      }

      _isInitialized = true;
    } catch (e) {
      debugPrint('Error initializing analytics: $e');
    }
  }

  // User Events
  Future<void> logUserSignUp({
    required String method,
    String? userId,
  }) async {
    await _analytics?.logSignUp(signUpMethod: method);
    await _analytics?.setUserId(id: userId);
  }

  Future<void> logUserLogin({
    required String method,
    String? userId,
  }) async {
    await _analytics?.logLogin(loginMethod: method);
    await _analytics?.setUserId(id: userId);
  }

  Future<void> logUserLogout() async {
    await _analytics?.logEvent(name: 'user_logout');
  }

  // Exercise Events
  Future<void> logExerciseStarted({
    required String exerciseType,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'exercise_started',
      parameters: {
        'exercise_type': exerciseType,
        'user_id': userId,
      },
    );
  }

  Future<void> logExerciseCompleted({
    required String exerciseType,
    required int repsCompleted,
    required double formScore,
    required int minutesEarned,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'exercise_completed',
      parameters: {
        'exercise_type': exerciseType,
        'reps_completed': repsCompleted,
        'form_score': formScore,
        'minutes_earned': minutesEarned,
        'user_id': userId,
      },
    );
  }

  Future<void> logExerciseAbandoned({
    required String exerciseType,
    required int repsCompleted,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'exercise_abandoned',
      parameters: {
        'exercise_type': exerciseType,
        'reps_completed': repsCompleted,
        'user_id': userId,
      },
    );
  }

  // Time Bank Events
  Future<void> logTimeEarned({
    required int minutes,
    required String source,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'time_earned',
      parameters: {
        'minutes': minutes,
        'source': source,
        'user_id': userId,
      },
    );
  }

  Future<void> logTimeSpent({
    required int minutes,
    required String appName,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'time_spent',
      parameters: {
        'minutes': minutes,
        'app_name': appName,
        'user_id': userId,
      },
    );
  }

  Future<void> logLowBalance({
    required int remainingMinutes,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'low_balance',
      parameters: {
        'remaining_minutes': remainingMinutes,
        'user_id': userId,
      },
    );
  }

  // App Blocking Events
  Future<void> logAppBlocked({
    required String appName,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'app_blocked',
      parameters: {
        'app_name': appName,
        'user_id': userId,
      },
    );
  }

  Future<void> logAppUnblocked({
    required String appName,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'app_unblocked',
      parameters: {
        'app_name': appName,
        'user_id': userId,
      },
    );
  }

  // Subscription Events
  Future<void> logSubscriptionStarted({
    required String planType,
    required double price,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'subscription_started',
      parameters: {
        'plan_type': planType,
        'price': price,
        'user_id': userId,
      },
    );
  }

  Future<void> logSubscriptionCancelled({
    required String planType,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'subscription_cancelled',
      parameters: {
        'plan_type': planType,
        'user_id': userId,
      },
    );
  }

  // Onboarding Events
  Future<void> logOnboardingStarted({
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'onboarding_started',
      parameters: {
        'user_id': userId,
      },
    );
  }

  Future<void> logOnboardingCompleted({
    required String userId,
    required int durationSeconds,
  }) async {
    await _analytics?.logEvent(
      name: 'onboarding_completed',
      parameters: {
        'user_id': userId,
        'duration_seconds': durationSeconds,
      },
    );
  }

  Future<void> logOnboardingStepCompleted({
    required String stepName,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'onboarding_step_completed',
      parameters: {
        'step_name': stepName,
        'user_id': userId,
      },
    );
  }

  // Permission Events
  Future<void> logPermissionGranted({
    required String permission,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'permission_granted',
      parameters: {
        'permission': permission,
        'user_id': userId,
      },
    );
  }

  Future<void> logPermissionDenied({
    required String permission,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'permission_denied',
      parameters: {
        'permission': permission,
        'user_id': userId,
      },
    );
  }

  // Achievement Events
  Future<void> logAchievementUnlocked({
    required String achievementId,
    required String achievementName,
    required String userId,
  }) async {
    await _analytics?.logEvent(
      name: 'achievement_unlocked',
      parameters: {
        'achievement_id': achievementId,
        'achievement_name': achievementName,
        'user_id': userId,
      },
    );
  }

  // Error Events
  Future<void> logError({
    required String errorType,
    required String errorMessage,
    required String userId,
    Map<String, dynamic>? additionalData,
  }) async {
    await _analytics?.logEvent(
      name: 'error_occurred',
      parameters: {
        'error_type': errorType,
        'error_message': errorMessage,
        'user_id': userId,
        ...?additionalData,
      },
    );
  }

  // Custom Events
  Future<void> logCustomEvent({
    required String eventName,
    required Map<String, dynamic> parameters,
  }) async {
    await _analytics?.logEvent(
      name: eventName,
      parameters: parameters,
    );
  }

  // User Properties
  Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    await _analytics?.setUserProperty(name: name, value: value);
  }

  Future<void> setUserId(String userId) async {
    await _analytics?.setUserId(id: userId);
  }

  // Screen Tracking
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    await _analytics?.logScreenView(
      screenName: screenName,
      screenClass: screenClass,
    );
  }

  // Crash Reporting
  Future<void> recordError({
    required dynamic exception,
    StackTrace? stackTrace,
    String? reason,
    bool fatal = false,
  }) async {
    await _crashlytics?.recordError(
      exception,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
  }

  Future<void> setCustomKey({
    required String key,
    required dynamic value,
  }) async {
    await _crashlytics?.setCustomKey(key, value);
  }

  Future<void> setUserId(String userId) async {
    await _crashlytics?.setUserIdentifier(userId);
  }

  // Performance Monitoring
  Future<void> logPerformance({
    required String metricName,
    required int value,
    String? unit,
  }) async {
    await _analytics?.logEvent(
      name: 'performance_metric',
      parameters: {
        'metric_name': metricName,
        'value': value,
        'unit': unit ?? 'ms',
      },
    );
  }
}
