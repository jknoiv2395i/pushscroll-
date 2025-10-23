import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/services/app_blocking_service.dart';
import '../../../data/services/instagram_tracking_service.dart';
import '../../../data/models/blocked_app.dart';
import '../../providers/time_bank_provider.dart';
import '../../providers/exercise_provider.dart';
import 'instagram_blocking_screen.dart';
import 'app_blocking_screen.dart';

class BlockingManagerScreen extends StatefulWidget {
  const BlockingManagerScreen({super.key});

  @override
  State<BlockingManagerScreen> createState() => _BlockingManagerScreenState();
}

class _BlockingManagerScreenState extends State<BlockingManagerScreen> {
  final AppBlockingService _blockingService = AppBlockingService();
  final InstagramTrackingService _instagramService = InstagramTrackingService();
  
  bool _isBlockingActive = false;
  List<BlockedApp> _blockedApps = [];
  Map<String, dynamic> _instagramStats = {};
  Map<String, dynamic> _blockingStats = {};

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    await _blockingService.initialize();
    await _instagramService.startTracking();
    
    setState(() {
      _isBlockingActive = _blockingService.isBlockingActive;
      _blockedApps = _blockingService.blockedApps;
      _instagramStats = _instagramService.getDailyStats();
      _blockingStats = _blockingService.getBlockingStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(AppTheme.lg),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        'Blocking Manager',
                        style: AppTheme.h2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _isBlockingActive ? Icons.block : Icons.block_flipped,
                        color: _isBlockingActive ? AppTheme.error : AppTheme.success,
                      ),
                      onPressed: _toggleBlocking,
                    ),
                  ],
                ),
              ),

              // Main Content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.md),
                  child: Column(
                    children: [
                      // Blocking Status Card
                      _buildBlockingStatusCard(),
                      
                      const SizedBox(height: AppTheme.lg),
                      
                      // Instagram Stats Card
                      _buildInstagramStatsCard(),
                      
                      const SizedBox(height: AppTheme.lg),
                      
                      // Blocked Apps Card
                      _buildBlockedAppsCard(),
                      
                      const SizedBox(height: AppTheme.lg),
                      
                      // Blocking Stats Card
                      _buildBlockingStatsCard(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBlockingStatusCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.lg),
      decoration: BoxDecoration(
        color: _isBlockingActive ? AppTheme.error.withOpacity(0.1) : AppTheme.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: _isBlockingActive ? AppTheme.error : AppTheme.success,
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                _isBlockingActive ? Icons.block : Icons.check_circle,
                color: _isBlockingActive ? AppTheme.error : AppTheme.success,
                size: 32,
              ),
              const SizedBox(width: AppTheme.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isBlockingActive ? 'Blocking Active' : 'Blocking Inactive',
                      style: AppTheme.h4.copyWith(
                        color: _isBlockingActive ? AppTheme.error : AppTheme.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _isBlockingActive 
                          ? 'Apps are being monitored and blocked'
                          : 'No apps are being blocked',
                      style: AppTheme.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.md),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _toggleBlocking,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isBlockingActive ? AppTheme.error : AppTheme.success,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              child: Text(
                _isBlockingActive ? 'Stop Blocking' : 'Start Blocking',
                style: AppTheme.body1.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideX();
  }

  Widget _buildInstagramStatsCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.lg),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.photo_library,
                color: AppTheme.primary,
                size: 24,
              ),
              const SizedBox(width: AppTheme.sm),
              Text(
                'Instagram Usage',
                style: AppTheme.h4,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.md),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Reels Today',
                  '${_instagramStats['totalReels'] ?? 0}',
                  Icons.video_library,
                  AppTheme.warning,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Time Spent',
                  '${_instagramStats['totalTime'] ?? 0}m',
                  Icons.timer,
                  AppTheme.error,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideX();
  }

  Widget _buildBlockedAppsCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.lg),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.block,
                color: AppTheme.error,
                size: 24,
              ),
              const SizedBox(width: AppTheme.sm),
              Text(
                'Blocked Apps',
                style: AppTheme.h4,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.md),
          if (_blockedApps.isEmpty)
            Container(
              padding: const EdgeInsets.all(AppTheme.lg),
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: AppTheme.success,
                    size: 48,
                  ),
                  const SizedBox(height: AppTheme.sm),
                  Text(
                    'No apps blocked',
                    style: AppTheme.body1.copyWith(
                      color: AppTheme.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'All apps are accessible',
                    style: AppTheme.caption,
                  ),
                ],
              ),
            )
          else
            ..._blockedApps.map((app) => _buildBlockedAppItem(app)),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideX();
  }

  Widget _buildBlockedAppItem(BlockedApp app) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.sm),
      padding: const EdgeInsets.all(AppTheme.md),
      decoration: BoxDecoration(
        color: AppTheme.error.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: AppTheme.error.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.error.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: app.hasIcon
                ? Image.asset(app.iconPath!)
                : Icon(
                    Icons.apps,
                    color: AppTheme.error,
                    size: 24,
                  ),
          ),
          const SizedBox(width: AppTheme.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.appName,
                  style: AppTheme.body1.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  app.blockCountText,
                  style: AppTheme.caption,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle),
            color: AppTheme.error,
            onPressed: () => _removeBlockedApp(app),
          ),
        ],
      ),
    );
  }

  Widget _buildBlockingStatsCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.lg),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.analytics,
                color: AppTheme.primary,
                size: 24,
              ),
              const SizedBox(width: AppTheme.sm),
              Text(
                'Blocking Statistics',
                style: AppTheme.h4,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.md),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Total Blocks',
                  '${_blockingStats['totalBlocks'] ?? 0}',
                  Icons.block,
                  AppTheme.error,
                ),
              ),
              Expanded(
                child: _buildStatItem(
                  'Active Blocks',
                  '${_blockingStats['activeBlocks'] ?? 0}',
                  Icons.block_flipped,
                  AppTheme.warning,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms).slideX();
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.md),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: AppTheme.xs),
          Text(
            value,
            style: AppTheme.h4.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: AppTheme.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Future<void> _toggleBlocking() async {
    if (_isBlockingActive) {
      await _blockingService.stopBlocking();
    } else {
      await _blockingService.startBlocking();
    }
    
    setState(() {
      _isBlockingActive = _blockingService.isBlockingActive;
    });
  }

  Future<void> _removeBlockedApp(BlockedApp app) async {
    await _blockingService.removeBlockedApp(app.packageName);
    setState(() {
      _blockedApps = _blockingService.blockedApps;
    });
  }
}
