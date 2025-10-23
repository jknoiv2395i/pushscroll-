import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:battery_plus/battery_plus.dart';

import '../services/analytics_service.dart';

class PerformanceService {
  static final PerformanceService _instance = PerformanceService._internal();
  factory PerformanceService() => _instance;
  PerformanceService._internal();

  final AnalyticsService _analytics = AnalyticsService();
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();
  final Battery _battery = Battery();

  // Performance metrics
  int _frameDrops = 0;
  int _memoryUsage = 0;
  double _cpuUsage = 0.0;
  int _batteryLevel = 100;
  bool _isLowPowerMode = false;
  String _deviceModel = '';
  String _osVersion = '';

  // Performance monitoring
  Timer? _performanceTimer;
  bool _isMonitoring = false;

  // Getters
  int get frameDrops => _frameDrops;
  int get memoryUsage => _memoryUsage;
  double get cpuUsage => _cpuUsage;
  int get batteryLevel => _batteryLevel;
  bool get isLowPowerMode => _isLowPowerMode;
  String get deviceModel => _deviceModel;
  String get osVersion => _osVersion;

  Future<void> initialize() async {
    try {
      await _getDeviceInfo();
      await _getBatteryInfo();
      await _startPerformanceMonitoring();
    } catch (e) {
      debugPrint('Error initializing performance service: $e');
    }
  }

  Future<void> _getDeviceInfo() async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await _deviceInfo.androidInfo;
        _deviceModel = androidInfo.model;
        _osVersion = 'Android ${androidInfo.version.release}';
      } else if (Platform.isIOS) {
        final iosInfo = await _deviceInfo.iosInfo;
        _deviceModel = iosInfo.model;
        _osVersion = 'iOS ${iosInfo.systemVersion}';
      }
    } catch (e) {
      debugPrint('Error getting device info: $e');
    }
  }

  Future<void> _getBatteryInfo() async {
    try {
      _batteryLevel = await _battery.batteryLevel;
      _isLowPowerMode = await _battery.isInBatterySaveMode;
    } catch (e) {
      debugPrint('Error getting battery info: $e');
    }
  }

  Future<void> _startPerformanceMonitoring() async {
    if (_isMonitoring) return;

    _isMonitoring = true;
    _performanceTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _collectPerformanceMetrics();
    });
  }

  void _collectPerformanceMetrics() async {
    try {
      // Collect memory usage
      await _updateMemoryUsage();
      
      // Collect battery info
      await _getBatteryInfo();
      
      // Log performance metrics
      await _analytics.logPerformance(
        metricName: 'memory_usage',
        value: _memoryUsage,
        unit: 'MB',
      );

      await _analytics.logPerformance(
        metricName: 'battery_level',
        value: _batteryLevel,
        unit: '%',
      );

      // Check for performance issues
      _checkPerformanceIssues();
    } catch (e) {
      debugPrint('Error collecting performance metrics: $e');
    }
  }

  Future<void> _updateMemoryUsage() async {
    try {
      // This is a simplified memory usage calculation
      // In a real app, you'd use more sophisticated methods
      final runtime = ProcessInfo.currentRss;
      _memoryUsage = (runtime / 1024 / 1024).round();
    } catch (e) {
      debugPrint('Error updating memory usage: $e');
    }
  }

  void _checkPerformanceIssues() {
    // Check for low battery
    if (_batteryLevel < 20 && !_isLowPowerMode) {
      _analytics.logError(
        errorType: 'low_battery',
        errorMessage: 'Battery level is low: $_batteryLevel%',
        userId: 'system',
      );
    }

    // Check for high memory usage
    if (_memoryUsage > 500) { // 500MB threshold
      _analytics.logError(
        errorType: 'high_memory_usage',
        errorMessage: 'Memory usage is high: ${_memoryUsage}MB',
        userId: 'system',
      );
    }

    // Check for frame drops
    if (_frameDrops > 10) { // 10 frame drops threshold
      _analytics.logError(
        errorType: 'frame_drops',
        errorMessage: 'High frame drops detected: $_frameDrops',
        userId: 'system',
      );
    }
  }

  // Performance optimization methods
  Future<void> optimizeForLowBattery() async {
    if (_batteryLevel < 30) {
      // Reduce animation quality
      // Reduce background processing
      // Optimize camera usage
      debugPrint('Optimizing for low battery');
    }
  }

  Future<void> optimizeForLowMemory() async {
    if (_memoryUsage > 400) {
      // Clear caches
      // Reduce image quality
      // Limit background processes
      debugPrint('Optimizing for low memory');
    }
  }

  Future<void> optimizeForOldDevice() async {
    // Check if device is old based on model
    if (_deviceModel.contains('SM-G') || _deviceModel.contains('iPhone 6')) {
      // Reduce visual effects
      // Limit concurrent operations
      // Use simpler animations
      debugPrint('Optimizing for old device: $_deviceModel');
    }
  }

  // Performance recommendations
  List<String> getPerformanceRecommendations() {
    List<String> recommendations = [];

    if (_batteryLevel < 30) {
      recommendations.add('Consider charging your device for better performance');
    }

    if (_memoryUsage > 400) {
      recommendations.add('Close other apps to free up memory');
    }

    if (_frameDrops > 5) {
      recommendations.add('Restart the app to improve performance');
    }

    if (_isLowPowerMode) {
      recommendations.add('Disable low power mode for better app performance');
    }

    return recommendations;
  }

  // Performance testing
  Future<Map<String, dynamic>> runPerformanceTest() async {
    final stopwatch = Stopwatch()..start();
    
    try {
      // Test camera initialization
      final cameraTest = await _testCameraPerformance();
      
      // Test ML Kit performance
      final mlTest = await _testMLPerformance();
      
      // Test database operations
      final dbTest = await _testDatabasePerformance();
      
      stopwatch.stop();
      
      final results = {
        'total_time': stopwatch.elapsedMilliseconds,
        'camera_test': cameraTest,
        'ml_test': mlTest,
        'database_test': dbTest,
        'device_info': {
          'model': _deviceModel,
          'os': _osVersion,
          'battery': _batteryLevel,
          'memory': _memoryUsage,
        },
      };

      // Log performance test results
      await _analytics.logCustomEvent(
        eventName: 'performance_test_completed',
        parameters: results,
      );

      return results;
    } catch (e) {
      await _analytics.logError(
        errorType: 'performance_test_failed',
        errorMessage: e.toString(),
        userId: 'system',
      );
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _testCameraPerformance() async {
    final stopwatch = Stopwatch()..start();
    
    try {
      // Simulate camera initialization
      await Future.delayed(const Duration(milliseconds: 100));
      stopwatch.stop();
      
      return {
        'success': true,
        'duration': stopwatch.elapsedMilliseconds,
        'error': null,
      };
    } catch (e) {
      stopwatch.stop();
      return {
        'success': false,
        'duration': stopwatch.elapsedMilliseconds,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> _testMLPerformance() async {
    final stopwatch = Stopwatch()..start();
    
    try {
      // Simulate ML Kit initialization
      await Future.delayed(const Duration(milliseconds: 200));
      stopwatch.stop();
      
      return {
        'success': true,
        'duration': stopwatch.elapsedMilliseconds,
        'error': null,
      };
    } catch (e) {
      stopwatch.stop();
      return {
        'success': false,
        'duration': stopwatch.elapsedMilliseconds,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> _testDatabasePerformance() async {
    final stopwatch = Stopwatch()..start();
    
    try {
      // Simulate database operations
      await Future.delayed(const Duration(milliseconds: 50));
      stopwatch.stop();
      
      return {
        'success': true,
        'duration': stopwatch.elapsedMilliseconds,
        'error': null,
      };
    } catch (e) {
      stopwatch.stop();
      return {
        'success': false,
        'duration': stopwatch.elapsedMilliseconds,
        'error': e.toString(),
      };
    }
  }

  // Cleanup
  void dispose() {
    _performanceTimer?.cancel();
    _isMonitoring = false;
  }
}
