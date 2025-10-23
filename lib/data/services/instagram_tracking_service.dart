import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/instagram_usage.dart';
import '../models/app_usage_record.dart';
import '../../core/constants/app_constants.dart';

class InstagramTrackingService {
  static final InstagramTrackingService _instance = InstagramTrackingService._internal();
  factory InstagramTrackingService() => _instance;
  InstagramTrackingService._internal();

  Timer? _trackingTimer;
  bool _isTracking = false;
  DateTime? _sessionStartTime;
  int _reelViews = 0;
  int _totalTimeSpent = 0;
  List<InstagramUsage> _usageHistory = [];

  // Getters
  bool get isTracking => _isTracking;
  int get reelViews => _reelViews;
  int get totalTimeSpent => _totalTimeSpent;
  List<InstagramUsage> get usageHistory => _usageHistory;

  // Start tracking Instagram usage
  Future<void> startTracking() async {
    if (_isTracking) return;

    _isTracking = true;
    _sessionStartTime = DateTime.now();
    _reelViews = 0;
    _totalTimeSpent = 0;

    debugPrint('Instagram tracking started');

    // Start periodic tracking
    _trackingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _checkInstagramUsage();
    });

    await _loadUsageHistory();
  }

  // Stop tracking Instagram usage
  Future<void> stopTracking() async {
    if (!_isTracking) return;

    _isTracking = false;
    _trackingTimer?.cancel();
    _trackingTimer = null;

    if (_sessionStartTime != null) {
      final sessionDuration = DateTime.now().difference(_sessionStartTime!);
      _totalTimeSpent += sessionDuration.inSeconds;
    }

    await _saveUsageHistory();
    debugPrint('Instagram tracking stopped');
  }

  // Check if Instagram is being used
  Future<void> _checkInstagramUsage() async {
    // Simulate checking if Instagram is active
    // In a real app, this would use app usage monitoring
    final isInstagramActive = await _simulateInstagramDetection();
    
    if (isInstagramActive) {
      _handleInstagramUsage();
    }
  }

  // Simulate Instagram detection (replace with real app monitoring)
  Future<bool> _simulateInstagramDetection() async {
    // This is a simulation - in reality you'd use:
    // - App usage monitoring APIs
    // - Accessibility services
    // - Screen content analysis
    // - Network monitoring
    
    // For demo purposes, randomly detect Instagram usage
    final random = DateTime.now().millisecondsSinceEpoch % 10;
    return random < 3; // 30% chance of detecting Instagram usage
  }

  // Handle Instagram usage detection
  void _handleInstagramUsage() {
    _reelViews++;
    _totalTimeSpent += 5; // 5 seconds per check

    // Create usage record
    final usage = InstagramUsage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      reelViews: 1,
      timeSpent: 5,
      sessionDuration: _sessionStartTime != null 
          ? DateTime.now().difference(_sessionStartTime!).inSeconds 
          : 0,
    );

    _usageHistory.add(usage);
    debugPrint('Instagram usage detected: ${_reelViews} reels viewed');
  }

  // Check if user should be blocked from Instagram
  bool shouldBlockInstagram() {
    // Block if user has viewed more than 5 reels in current session
    return _reelViews > 5;
  }

  // Get current session stats
  Map<String, dynamic> getSessionStats() {
    return {
      'reelViews': _reelViews,
      'totalTimeSpent': _totalTimeSpent,
      'sessionDuration': _sessionStartTime != null 
          ? DateTime.now().difference(_sessionStartTime!).inSeconds 
          : 0,
      'shouldBlock': shouldBlockInstagram(),
    };
  }

  // Reset session
  Future<void> resetSession() async {
    _reelViews = 0;
    _totalTimeSpent = 0;
    _sessionStartTime = DateTime.now();
    await _saveUsageHistory();
  }

  // Load usage history from storage
  Future<void> _loadUsageHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList(AppConstants.instagramUsageKey) ?? [];
      
      _usageHistory = historyJson
          .map((json) => InstagramUsage.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      debugPrint('Error loading Instagram usage history: $e');
      _usageHistory = [];
    }
  }

  // Save usage history to storage
  Future<void> _saveUsageHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = _usageHistory
          .map((usage) => jsonEncode(usage.toJson()))
          .toList();
      
      await prefs.setStringList(AppConstants.instagramUsageKey, historyJson);
    } catch (e) {
      debugPrint('Error saving Instagram usage history: $e');
    }
  }

  // Get daily usage stats
  Map<String, dynamic> getDailyStats() {
    final today = DateTime.now();
    final todayUsage = _usageHistory.where((usage) {
      return usage.timestamp.year == today.year &&
             usage.timestamp.month == today.month &&
             usage.timestamp.day == today.day;
    }).toList();

    final totalReels = todayUsage.fold(0, (sum, usage) => sum + usage.reelViews);
    final totalTime = todayUsage.fold(0, (sum, usage) => sum + usage.timeSpent);

    return {
      'totalReels': totalReels,
      'totalTime': totalTime,
      'sessions': todayUsage.length,
    };
  }

  // Get weekly usage stats
  Map<String, dynamic> getWeeklyStats() {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    
    final weekUsage = _usageHistory.where((usage) {
      return usage.timestamp.isAfter(weekAgo);
    }).toList();

    final totalReels = weekUsage.fold(0, (sum, usage) => sum + usage.reelViews);
    final totalTime = weekUsage.fold(0, (sum, usage) => sum + usage.timeSpent);

    return {
      'totalReels': totalReels,
      'totalTime': totalTime,
      'sessions': weekUsage.length,
      'averagePerDay': weekUsage.length / 7,
    };
  }

  // Clear all usage data
  Future<void> clearAllData() async {
    _usageHistory.clear();
    _reelViews = 0;
    _totalTimeSpent = 0;
    await _saveUsageHistory();
  }
}
