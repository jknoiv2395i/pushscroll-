import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/user_provider.dart';
import '../../providers/time_bank_provider.dart';
import '../../providers/exercise_provider.dart';
import '../exercise/exercise_selection_screen.dart';
import '../settings/settings_screen.dart';
import '../../widgets/dashboard/time_balance_card.dart';
import '../../widgets/dashboard/today_summary_card.dart';
import '../../widgets/dashboard/streak_tracker_card.dart';
import '../../widgets/dashboard/progress_chart_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.all(AppTheme.md),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: AppTheme.h2,
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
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
                      // Time Balance Card
                      Consumer<TimeBankProvider>(
                        builder: (context, timeBankProvider, child) {
                          return TimeBalanceCard(
                            balance: timeBankProvider.timeBalance,
                            isLowBalance: timeBankProvider.timeBalance < 30,
                          );
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.md),
                      
                      // Today's Summary
                      Consumer2<TimeBankProvider, ExerciseProvider>(
                        builder: (context, timeBankProvider, exerciseProvider, child) {
                          return TodaySummaryCard(
                            minutesEarned: timeBankProvider.totalEarned,
                            minutesUsed: timeBankProvider.totalSpent,
                            exercisesDone: exerciseProvider.exerciseHistory.length,
                          );
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.md),
                      
                      // Blocked Apps
                      Consumer<UserProvider>(
                        builder: (context, userProvider, child) {
                          return BlockedAppsCard(
                            blockedApps: userProvider.userProfile?.blockedApps ?? [],
                          );
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.md),
                      
                      // Streak Tracker
                      Consumer2<UserProvider, ExerciseProvider>(
                        builder: (context, userProvider, exerciseProvider, child) {
                          return StreakTrackerCard(
                            currentStreak: userProvider.userProfile?.currentStreak ?? 0,
                            longestStreak: userProvider.userProfile?.longestStreak ?? 0,
                          );
                        },
                      ),
                      
                      const SizedBox(height: AppTheme.md),
                      
                      // Progress Chart
                      Consumer<TimeBankProvider>(
                        builder: (context, timeBankProvider, child) {
                          return ProgressChartCard(
                            transactions: timeBankProvider.transactions,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: const ExerciseFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

}

// Blocked Apps Card - keeping this as a simple placeholder for now
class BlockedAppsCard extends StatelessWidget {
  final List<String> blockedApps;

  const BlockedAppsCard({
    super.key,
    required this.blockedApps,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.md),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        boxShadow: AppTheme.shadowMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.block,
                color: AppTheme.warning,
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
          Text(
            '${blockedApps.length} apps are currently blocked',
            style: AppTheme.caption,
          ),
          if (blockedApps.isNotEmpty) ...[
            const SizedBox(height: AppTheme.sm),
            Wrap(
              spacing: AppTheme.xs,
              runSpacing: AppTheme.xs,
              children: blockedApps.take(3).map((app) => Chip(
                label: Text(app),
                backgroundColor: AppTheme.warning.withOpacity(0.1),
                labelStyle: AppTheme.caption.copyWith(
                  color: AppTheme.warning,
                ),
              )).toList(),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideX();
  }
}

class ExerciseFab extends StatelessWidget {
  const ExerciseFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const ExerciseSelectionScreen(),
          ),
        );
      },
      backgroundColor: AppTheme.primary,
      icon: const Icon(Icons.add),
      label: const Text('Start Exercise'),
    ).animate().fadeIn(delay: 1000.ms).scale();
  }
}
