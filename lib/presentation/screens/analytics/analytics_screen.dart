import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../providers/time_bank_provider.dart';
import '../../providers/exercise_provider.dart';
import '../../providers/user_provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedPeriod = 'week';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 100,
                floating: false,
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text(
                    'Analytics',
                    style: AppTheme.h3,
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.backgroundGradient,
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.lg),
                  child: Column(
                    children: [
                      // Period selector
                      _buildPeriodSelector(),

                      const SizedBox(height: AppTheme.xl),

                      // Time balance overview
                      _buildTimeBalanceOverview(),

                      const SizedBox(height: AppTheme.lg),

                      // Exercise statistics
                      _buildExerciseStatistics(),

                      const SizedBox(height: AppTheme.lg),

                      // App usage statistics
                      _buildAppUsageStatistics(),

                      const SizedBox(height: AppTheme.lg),

                      // Progress charts
                      _buildProgressCharts(),

                      const SizedBox(height: AppTheme.lg),

                      // Achievements
                      _buildAchievements(),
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

  Widget _buildPeriodSelector() {
    final periods = [
      {'key': 'week', 'label': 'This Week'},
      {'key': 'month', 'label': 'This Month'},
      {'key': 'year', 'label': 'This Year'},
    ];

    return Container(
      padding: const EdgeInsets.all(AppTheme.sm),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Row(
        children: periods.map((period) {
          final isSelected = _selectedPeriod == period['key'];
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedPeriod = period['key']!),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: AppTheme.sm),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Text(
                  period['label']!,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY();
  }

  Widget _buildTimeBalanceOverview() {
    return Consumer<TimeBankProvider>(
      builder: (context, timeBankProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Time Balance Overview',
              style: AppTheme.h3,
            ),
            const SizedBox(height: AppTheme.md),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Current Balance',
                    value: '${timeBankProvider.currentBalance} min',
                    icon: Icons.account_balance_wallet,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: AppTheme.md),
                Expanded(
                  child: _buildStatCard(
                    title: 'Today Earned',
                    value: '${timeBankProvider.dailyEarned} min',
                    icon: Icons.trending_up,
                    color: AppTheme.success,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppTheme.md),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    title: 'Today Spent',
                    value: '${timeBankProvider.dailySpent} min',
                    icon: Icons.trending_down,
                    color: AppTheme.warning,
                  ),
                ),
                const SizedBox(width: AppTheme.md),
                Expanded(
                  child: _buildStatCard(
                    title: 'Total Reps',
                    value: '${timeBankProvider.totalRepsToday}',
                    icon: Icons.fitness_center,
                    color: AppTheme.primaryLight,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    ).animate().fadeIn(delay: 400.ms).slideY();
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.md),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowMd,
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 32,
          ),
          const SizedBox(height: AppTheme.sm),
          Text(
            value,
            style: AppTheme.h3.copyWith(color: color),
          ),
          const SizedBox(height: AppTheme.xs),
          Text(
            title,
            style: AppTheme.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseStatistics() {
    return Consumer<ExerciseProvider>(
      builder: (context, exerciseProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Exercise Statistics',
              style: AppTheme.h3,
            ),
            const SizedBox(height: AppTheme.md),
            
            Container(
              padding: const EdgeInsets.all(AppTheme.lg),
              decoration: BoxDecoration(
                color: AppTheme.cardBackground,
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                boxShadow: AppTheme.shadowMd,
              ),
              child: Column(
                children: [
                  _buildExerciseStatRow(
                    'Total Sessions',
                    '${exerciseProvider.exerciseHistory.length}',
                    Icons.play_circle,
                  ),
                  const Divider(),
                  _buildExerciseStatRow(
                    'Average Reps per Session',
                    '${exerciseProvider.getAverageReps().toStringAsFixed(1)}',
                    Icons.trending_up,
                  ),
                  const Divider(),
                  _buildExerciseStatRow(
                    'Best Session',
                    '${exerciseProvider.getBestSession()?.repsCompleted ?? 0} reps',
                    Icons.emoji_events,
                  ),
                  const Divider(),
                  _buildExerciseStatRow(
                    'Total Exercise Time',
                    '${exerciseProvider.getTotalExerciseTime().inMinutes} min',
                    Icons.timer,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ).animate().fadeIn(delay: 600.ms).slideY();
  }

  Widget _buildExerciseStatRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.sm),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppTheme.primary,
            size: 20,
          ),
          const SizedBox(width: AppTheme.md),
          Expanded(
            child: Text(
              label,
              style: AppTheme.body,
            ),
          ),
          Text(
            value,
            style: AppTheme.h4.copyWith(color: AppTheme.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildAppUsageStatistics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'App Usage Statistics',
          style: AppTheme.h3,
        ),
        const SizedBox(height: AppTheme.md),
        
        Container(
          padding: const EdgeInsets.all(AppTheme.lg),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.shadowMd,
          ),
          child: Column(
            children: [
              _buildAppUsageRow('Instagram', '1h 32m', 0.8),
              const SizedBox(height: AppTheme.md),
              _buildAppUsageRow('YouTube', '45m', 0.6),
              const SizedBox(height: AppTheme.md),
              _buildAppUsageRow('TikTok', '23m', 0.3),
              const SizedBox(height: AppTheme.md),
              _buildAppUsageRow('WhatsApp', '12m', 0.15),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 800.ms).slideY();
  }

  Widget _buildAppUsageRow(String appName, String timeUsed, double percentage) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: const Icon(
                Icons.phone_android,
                color: AppTheme.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: AppTheme.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appName,
                    style: AppTheme.body,
                  ),
                  const SizedBox(height: AppTheme.xs),
                  LinearProgressIndicator(
                    value: percentage,
                    backgroundColor: AppTheme.textSecondary.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      percentage > 0.7 ? AppTheme.error : 
                      percentage > 0.4 ? AppTheme.warning : AppTheme.success,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTheme.md),
            Text(
              timeUsed,
              style: AppTheme.h4,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressCharts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Progress Charts',
          style: AppTheme.h3,
        ),
        const SizedBox(height: AppTheme.md),
        
        Container(
          padding: const EdgeInsets.all(AppTheme.lg),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.shadowMd,
          ),
          child: Column(
            children: [
              const Text(
                'Weekly Exercise Progress',
                style: AppTheme.h4,
              ),
              const SizedBox(height: AppTheme.lg),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  color: AppTheme.background.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: const Center(
                  child: Text(
                    'Chart visualization coming soon',
                    style: AppTheme.body,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 1000.ms).slideY();
  }

  Widget _buildAchievements() {
    final achievements = [
      {
        'title': 'First Exercise',
        'description': 'Completed your first exercise session',
        'icon': Icons.fitness_center,
        'unlocked': true,
      },
      {
        'title': 'Week Warrior',
        'description': 'Exercised for 7 consecutive days',
        'icon': Icons.local_fire_department,
        'unlocked': false,
      },
      {
        'title': 'Time Saver',
        'description': 'Earned 100 minutes in a single day',
        'icon': Icons.timer,
        'unlocked': false,
      },
      {
        'title': 'Form Master',
        'description': 'Achieved 90%+ form score for 10 sessions',
        'icon': Icons.star,
        'unlocked': false,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Achievements',
          style: AppTheme.h3,
        ),
        const SizedBox(height: AppTheme.md),
        
        ...achievements.map((achievement) => Container(
          margin: const EdgeInsets.only(bottom: AppTheme.md),
          padding: const EdgeInsets.all(AppTheme.md),
          decoration: BoxDecoration(
            color: achievement['unlocked'] as bool 
                ? AppTheme.success.withOpacity(0.1) 
                : AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: Border.all(
              color: achievement['unlocked'] as bool 
                  ? AppTheme.success 
                  : AppTheme.textSecondary.withOpacity(0.3),
              width: 1,
            ),
            boxShadow: AppTheme.shadowSm,
          ),
          child: Row(
            children: [
              Icon(
                achievement['icon'] as IconData,
                color: achievement['unlocked'] as bool 
                    ? AppTheme.success 
                    : AppTheme.textSecondary,
                size: 32,
              ),
              const SizedBox(width: AppTheme.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      achievement['title'] as String,
                      style: AppTheme.h4.copyWith(
                        color: achievement['unlocked'] as bool 
                            ? AppTheme.textPrimary 
                            : AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppTheme.xs),
                    Text(
                      achievement['description'] as String,
                      style: AppTheme.caption,
                    ),
                  ],
                ),
              ),
              if (achievement['unlocked'] as bool)
                const Icon(
                  Icons.check_circle,
                  color: AppTheme.success,
                  size: 24,
                ),
            ],
          ),
        )).toList(),
      ],
    ).animate().fadeIn(delay: 1200.ms).slideY();
  }
}
