import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/user_profile.dart';
import '../../core/constants/app_constants.dart';

class UserProvider extends ChangeNotifier {
  UserProfile? _userProfile;
  bool _isLoading = true;
  bool _hasCompletedOnboarding = false;

  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get isLoggedIn => _userProfile != null;

  UserProvider() {
    _initializeUser();
  }

  Future<void> _initializeUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hasCompletedOnboarding = prefs.getBool(AppConstants.onboardingCompletedKey) ?? false;
      
      // Load user profile if exists
      final userProfileJson = prefs.getString(AppConstants.userProfileKey);
      if (userProfileJson != null) {
        // TODO: Parse user profile from JSON
        // _userProfile = UserProfile.fromJson(jsonDecode(userProfileJson));
      }
    } catch (e) {
      debugPrint('Error initializing user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.onboardingCompletedKey, true);
      _hasCompletedOnboarding = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error completing onboarding: $e');
    }
  }

  Future<void> createUserProfile({
    required String email,
    required String displayName,
    required List<String> blockedApps,
    required ExerciseFrequencyGoal exerciseFrequencyGoal,
    DateTime? reminderTime,
  }) async {
    try {
      final now = DateTime.now();
      _userProfile = UserProfile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email,
        displayName: displayName,
        joinDate: now,
        subscriptionStatus: SubscriptionStatus.trial,
        subscriptionPlan: SubscriptionPlan.monthly,
        subscriptionEndDate: now.add(const Duration(days: 7)), // 7-day trial
        blockedApps: blockedApps,
        exerciseFrequencyGoal: exerciseFrequencyGoal,
        reminderTime: reminderTime,
        reminderEnabled: reminderTime != null,
        totalMinutesEarned: 0,
        totalMinutesUsed: 0,
        currentStreak: 0,
        longestStreak: 0,
        createdAt: now,
        updatedAt: now,
      );

      // Save to local storage
      final prefs = await SharedPreferences.getInstance();
      // TODO: Save user profile as JSON
      // await prefs.setString(AppConstants.userProfileKey, jsonEncode(_userProfile!.toJson()));

      notifyListeners();
    } catch (e) {
      debugPrint('Error creating user profile: $e');
    }
  }

  Future<void> updateUserProfile(UserProfile updatedProfile) async {
    try {
      _userProfile = updatedProfile.copyWith(updatedAt: DateTime.now());
      
      // Save to local storage
      final prefs = await SharedPreferences.getInstance();
      // TODO: Save updated user profile as JSON
      // await prefs.setString(AppConstants.userProfileKey, jsonEncode(_userProfile!.toJson()));

      notifyListeners();
    } catch (e) {
      debugPrint('Error updating user profile: $e');
    }
  }

  Future<void> updateSubscription({
    required SubscriptionStatus status,
    required SubscriptionPlan plan,
    DateTime? endDate,
  }) async {
    if (_userProfile == null) return;

    try {
      final updatedProfile = _userProfile!.copyWith(
        subscriptionStatus: status,
        subscriptionPlan: plan,
        subscriptionEndDate: endDate,
      );
      
      await updateUserProfile(updatedProfile);
    } catch (e) {
      debugPrint('Error updating subscription: $e');
    }
  }

  Future<void> updateExerciseStats({
    int? minutesEarned,
    int? minutesUsed,
    int? currentStreak,
    int? longestStreak,
  }) async {
    if (_userProfile == null) return;

    try {
      final updatedProfile = _userProfile!.copyWith(
        totalMinutesEarned: (_userProfile!.totalMinutesEarned + (minutesEarned ?? 0)),
        totalMinutesUsed: (_userProfile!.totalMinutesUsed + (minutesUsed ?? 0)),
        currentStreak: currentStreak ?? _userProfile!.currentStreak,
        longestStreak: longestStreak ?? _userProfile!.longestStreak,
      );
      
      await updateUserProfile(updatedProfile);
    } catch (e) {
      debugPrint('Error updating exercise stats: $e');
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.userProfileKey);
      await prefs.setBool(AppConstants.onboardingCompletedKey, false);
      
      _userProfile = null;
      _hasCompletedOnboarding = false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error logging out: $e');
    }
  }
}
