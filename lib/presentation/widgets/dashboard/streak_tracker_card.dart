import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class StreakTrackerCard extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;

  const StreakTrackerCard({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.warning.withOpacity(0.1),
            AppTheme.primary.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: AppTheme.warning.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_fire_department,
                color: AppTheme.warning,
                size: 24,
              ),
              const SizedBox(width: AppTheme.sm),
              Text(
                'Exercise Streak',
                style: AppTheme.h4.copyWith(
                  color: AppTheme.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.md),
          Row(
            children: [
              Expanded(
                child: _buildStreakItem(
                  'Current',
                  currentStreak,
                  Icons.local_fire_department,
                  AppTheme.warning,
                  'days',
                ),
              ),
              Container(
                width: 1,
                height: 60,
                color: AppTheme.warning.withOpacity(0.3),
              ),
              Expanded(
                child: _buildStreakItem(
                  'Longest',
                  longestStreak,
                  Icons.emoji_events,
                  AppTheme.primary,
                  'days',
                ),
              ),
            ],
          ),
          if (currentStreak > 0) ...[
            const SizedBox(height: AppTheme.md),
            Container(
              padding: const EdgeInsets.all(AppTheme.sm),
              decoration: BoxDecoration(
                color: AppTheme.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.celebration,
                    color: AppTheme.warning,
                    size: 16,
                  ),
                  const SizedBox(width: AppTheme.sm),
                  Expanded(
                    child: Text(
                      'Keep it up! You\'re on fire! 🔥',
                      style: AppTheme.caption.copyWith(
                        color: AppTheme.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStreakItem(String label, int value, IconData icon, Color color, String unit) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: AppTheme.sm),
        Text(
          '$value',
          style: AppTheme.h3.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          '$label $unit',
          style: AppTheme.caption.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
