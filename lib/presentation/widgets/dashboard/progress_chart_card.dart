import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/time_bank_transaction.dart';

class ProgressChartCard extends StatelessWidget {
  final List<TimeBankTransaction> transactions;

  const ProgressChartCard({
    super.key,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    // Get last 7 days of data
    final now = DateTime.now();
    final last7Days = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      return DateTime(date.year, date.month, date.day);
    });

    // Calculate daily totals
    final dailyData = <DateTime, int>{};
    for (final day in last7Days) {
      dailyData[day] = transactions
          .where((t) => _isSameDay(t.timestamp, day))
          .fold(0, (sum, t) => sum + (t.amount > 0 ? t.amount : 0));
    }

    final maxValue = dailyData.values.isEmpty ? 1 : dailyData.values.reduce((a, b) => a > b ? a : b);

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
                Icons.show_chart,
                color: AppTheme.primary,
                size: 24,
              ),
              const SizedBox(width: AppTheme.sm),
              Text(
                'Weekly Progress',
                style: AppTheme.h4,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.md),
          SizedBox(
            height: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: last7Days.map((day) {
                final value = dailyData[day] ?? 0;
                // Keep bar height within available space to avoid Column overflow
                final height = maxValue > 0 ? (value / maxValue) * 80 : 0.0;
                
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 20,
                      height: height,
                      decoration: BoxDecoration(
                        color: value > 0 ? AppTheme.success : AppTheme.textSecondary.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: AppTheme.xs),
                    Text(
                      _getDayName(day),
                      style: AppTheme.caption,
                    ),
                    Text(
                      '$value',
                      style: AppTheme.caption.copyWith(
                        fontWeight: FontWeight.bold,
                        color: value > 0 ? AppTheme.success : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: AppTheme.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                'Total Earned',
                dailyData.values.fold(0, (sum, value) => sum + value),
                AppTheme.success,
              ),
              _buildStatItem(
                'Active Days',
                dailyData.values.where((value) => value > 0).length,
                AppTheme.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }

  String _getDayName(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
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
