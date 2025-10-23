import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/blocked_app.dart';
import '../../core/constants/app_constants.dart';

class AppBlockingService {
  static final AppBlockingService _instance = AppBlockingService._internal();
  factory AppBlockingService() => _instance;
  AppBlockingService._internal();

  List<BlockedApp> _blockedApps = [];
  bool _isBlockingActive = false;
  Timer? _blockingTimer;

  // Getters
  List<BlockedApp> get blockedApps => _blockedApps;
  bool get isBlockingActive => _isBlockingActive;

  // Initialize the service
  Future<void> initialize() async {
    await _loadBlockedApps();
    await _loadBlockingState();
    debugPrint('App blocking service initialized');
  }

  // Start app blocking
  Future<void> startBlocking() async {
    if (_isBlockingActive) return;

    _isBlockingActive = true;
    await _saveBlockingState();

    // Start periodic checking for blocked apps
    _blockingTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      _checkForBlockedApps();
    });

    debugPrint('App blocking started');
  }

  // Stop app blocking
  Future<void> stopBlocking() async {
    if (!_isBlockingActive) return;

    _isBlockingActive = false;
    _blockingTimer?.cancel();
    _blockingTimer = null;
    await _saveBlockingState();

    debugPrint('App blocking stopped');
  }

  // Add app to blocked list
  Future<void> addBlockedApp(String packageName, String appName, {String? iconPath}) async {
    final blockedApp = BlockedApp(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      packageName: packageName,
      appName: appName,
      iconPath: iconPath,
      isBlocked: true,
      addedAt: DateTime.now(),
      blockCount: 0,
    );

    _blockedApps.add(blockedApp);
    await _saveBlockedApps();
    debugPrint('Added blocked app: $appName');
  }

  // Remove app from blocked list
  Future<void> removeBlockedApp(String packageName) async {
    _blockedApps.removeWhere((app) => app.packageName == packageName);
    await _saveBlockedApps();
    debugPrint('Removed blocked app: $packageName');
  }

  // Check if app is blocked
  bool isAppBlocked(String packageName) {
    return _blockedApps.any((app) => 
        app.packageName == packageName && app.isBlocked);
  }

  // Get blocked app by package name
  BlockedApp? getBlockedApp(String packageName) {
    try {
      return _blockedApps.firstWhere((app) => app.packageName == packageName);
    } catch (e) {
      return null;
    }
  }

  // Check for blocked apps and show blocking screen
  Future<void> _checkForBlockedApps() async {
    // Simulate checking for blocked apps
    // In a real app, this would use:
    // - App usage monitoring
    // - Accessibility services
    // - System overlay detection
    
    final isBlockedAppActive = await _simulateBlockedAppDetection();
    
    if (isBlockedAppActive) {
      await _showBlockingScreen();
    }
  }

  // Simulate blocked app detection
  Future<bool> _simulateBlockedAppDetection() async {
    // This is a simulation - in reality you'd use:
    // - App usage monitoring APIs
    // - Accessibility services
    // - System overlay detection
    // - Network monitoring
    
    // For demo purposes, randomly detect blocked app usage
    final random = DateTime.now().millisecondsSinceEpoch % 20;
    return random < 2; // 10% chance of detecting blocked app usage
  }

  // Show blocking screen
  Future<void> _showBlockingScreen() async {
    // In a real app, this would show a system overlay
    // For now, we'll just log the blocking event
    debugPrint('Blocking screen shown - user tried to access blocked app');
    
    // Increment block count for the app
    final blockedApp = _blockedApps.firstWhere(
      (app) => app.isBlocked,
      orElse: () => _blockedApps.first,
    );
    
    blockedApp.blockCount++;
    await _saveBlockedApps();
  }

  // Get blocking statistics
  Map<String, dynamic> getBlockingStats() {
    final totalBlocks = _blockedApps.fold(0, (sum, app) => sum + app.blockCount);
    final activeBlocks = _blockedApps.where((app) => app.isBlocked).length;
    
    return {
      'totalBlocks': totalBlocks,
      'activeBlocks': activeBlocks,
      'blockedApps': _blockedApps.length,
    };
  }

  // Get daily blocking stats
  Map<String, dynamic> getDailyBlockingStats() {
    final today = DateTime.now();
    final todayBlocks = _blockedApps.where((app) {
      return app.addedAt.year == today.year &&
             app.addedAt.month == today.month &&
             app.addedAt.day == today.day;
    }).toList();

    final totalBlocks = todayBlocks.fold(0, (sum, app) => sum + app.blockCount);
    
    return {
      'todayBlocks': totalBlocks,
      'appsBlockedToday': todayBlocks.length,
    };
  }

  // Load blocked apps from storage
  Future<void> _loadBlockedApps() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final appsJson = prefs.getStringList(AppConstants.blockedAppsKey) ?? [];
      
      _blockedApps = appsJson
          .map((json) => BlockedApp.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      debugPrint('Error loading blocked apps: $e');
      _blockedApps = [];
    }
  }

  // Save blocked apps to storage
  Future<void> _saveBlockedApps() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final appsJson = _blockedApps
          .map((app) => jsonEncode(app.toJson()))
          .toList();
      
      await prefs.setStringList(AppConstants.blockedAppsKey, appsJson);
    } catch (e) {
      debugPrint('Error saving blocked apps: $e');
    }
  }

  // Load blocking state from storage
  Future<void> _loadBlockingState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isBlockingActive = prefs.getBool(AppConstants.blockingActiveKey) ?? false;
    } catch (e) {
      debugPrint('Error loading blocking state: $e');
      _isBlockingActive = false;
    }
  }

  // Save blocking state to storage
  Future<void> _saveBlockingState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.blockingActiveKey, _isBlockingActive);
    } catch (e) {
      debugPrint('Error saving blocking state: $e');
    }
  }

  // Clear all blocking data
  Future<void> clearAllData() async {
    _blockedApps.clear();
    _isBlockingActive = false;
    _blockingTimer?.cancel();
    _blockingTimer = null;
    await _saveBlockedApps();
    await _saveBlockingState();
  }
}