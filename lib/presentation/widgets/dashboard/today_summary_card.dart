import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class TodaySummaryCard extends StatelessWidget {
  final int minutesEarned;
  final int minutesUsed;
  final int exercisesDone;

  const TodaySummaryCard({
    super.key,
    required this.minutesEarned,
    required this.minutesUsed,
    required this.exercisesDone,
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
                Icons.today,
                color: AppTheme.primary,
                size: 24,
              ),
              const SizedBox(width: AppTheme.sm),
              Text(
                'Today\'s Summary',
                style: AppTheme.h4,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                'Earned',
                minutesEarned,
                Icons.trending_up,
                AppTheme.success,
                'min',
              ),
              _buildStatItem(
                'Used',
                minutesUsed,
                Icons.trending_down,
                AppTheme.warning,
                'min',
              ),
              _buildStatItem(
                'Exercises',
                exercisesDone,
                Icons.fitness_center,
                AppTheme.primary,
                '',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.md),
          Container(
            padding: const EdgeInsets.all(AppTheme.sm),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppTheme.primary,
                  size: 16,
                ),
                const SizedBox(width: AppTheme.sm),
                Expanded(
                  child: Text(
                    'Net time: ${minutesEarned - minutesUsed} minutes',
                    style: AppTheme.caption.copyWith(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, int value, IconData icon, Color color, String unit) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppTheme.sm),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: AppTheme.sm),
        Text(
          '$value$unit',
          style: AppTheme.h4.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: AppTheme.caption.copyWith(
            color: color,
          ),
        ),
      ],
    );
  }
}
