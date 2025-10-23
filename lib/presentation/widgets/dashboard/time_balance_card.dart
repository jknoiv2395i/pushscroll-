import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class TimeBalanceCard extends StatelessWidget {
  final int balance;
  final bool isLowBalance;

  const TimeBalanceCard({
    super.key,
    required this.balance,
    required this.isLowBalance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.lg),
      decoration: BoxDecoration(
        gradient: isLowBalance ? AppTheme.warningGradient : AppTheme.successGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowLg,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Time Balance',
                style: AppTheme.h4.copyWith(color: AppTheme.textPrimary),
              ),
              Icon(
                isLowBalance ? Icons.warning : Icons.account_balance_wallet,
                color: AppTheme.textPrimary,
                size: 28,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.sm),
          Text(
            '${balance > 0 ? '+' : ''}$balance min',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: AppTheme.sm),
          Text(
            isLowBalance ? 'Time running low! Exercise to earn more.' : 'Keep exercising to earn more time!',
            style: AppTheme.caption.copyWith(color: AppTheme.textPrimary),
            textAlign: TextAlign.center,
          ),
          if (isLowBalance) ...[
            const SizedBox(height: AppTheme.md),
            ElevatedButton.icon(
              onPressed: () {
                // This will be handled by the parent widget
              },
              icon: const Icon(Icons.fitness_center),
              label: const Text('Start Exercise'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.textPrimary,
                foregroundColor: AppTheme.warning,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
