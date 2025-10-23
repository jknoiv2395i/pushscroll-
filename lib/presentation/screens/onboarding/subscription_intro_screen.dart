import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class SubscriptionIntroScreen extends StatelessWidget {
  const SubscriptionIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 7-day free trial banner
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.md,
              vertical: AppTheme.sm,
            ),
            decoration: BoxDecoration(
              gradient: AppTheme.successGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
            ),
            child: const Text(
              '7-DAY FREE TRIAL',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ).animate().fadeIn(delay: 200.ms).scale(),

          const SizedBox(height: AppTheme.xl),

          // Timeline
          _buildTimeline(),

          const SizedBox(height: AppTheme.xl),

          // Pricing plans
          _buildPricingPlans(),

          const SizedBox(height: AppTheme.xl),

          // Feature list
          _buildFeatureList(),

          const SizedBox(height: AppTheme.xl),

          // Start trial button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Navigate to next screen
                // This will be handled by the parent OnboardingFlow
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              child: const Text(
                'START FREE TRIAL',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ).animate().fadeIn(delay: 800.ms).slideY(),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Column(
      children: [
        const Text(
          'Timeline',
          style: AppTheme.h3,
        ).animate().fadeIn(delay: 300.ms),
        
        const SizedBox(height: AppTheme.md),
        
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildTimelineItem('Today', 'Start trial', Icons.play_circle),
            _buildTimelineItem('In 6 Days', 'Trial ends', Icons.schedule),
            _buildTimelineItem('In 7 Days', 'Auto-renewal', Icons.autorenew),
          ],
        ),
      ],
    );
  }

  Widget _buildTimelineItem(String title, String subtitle, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppTheme.md),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: Icon(
            icon,
            color: AppTheme.primary,
            size: 32,
          ),
        ),
        const SizedBox(height: AppTheme.sm),
        Text(
          title,
          style: AppTheme.h4,
        ),
        Text(
          subtitle,
          style: AppTheme.caption,
        ),
      ],
    ).animate().fadeIn(delay: 400.ms).scale();
  }

  Widget _buildPricingPlans() {
    return Column(
      children: [
        const Text(
          'Choose Your Plan',
          style: AppTheme.h3,
        ).animate().fadeIn(delay: 500.ms),
        
        const SizedBox(height: AppTheme.md),
        
        Row(
          children: [
            Expanded(
              child: _buildPlanCard(
                'Monthly',
                '₹${AppConstants.monthlyPrice}',
                '/mo',
                false,
              ),
            ),
            const SizedBox(width: AppTheme.md),
            Expanded(
              child: _buildPlanCard(
                'Yearly',
                '₹${AppConstants.yearlyMonthlyEquivalent.toInt()}',
                '/mo',
                true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPlanCard(String title, String price, String period, bool isPopular) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.md),
      decoration: BoxDecoration(
        gradient: isPopular ? AppTheme.primaryGradient : null,
        color: isPopular ? null : AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: isPopular ? null : Border.all(color: AppTheme.primary),
      ),
      child: Column(
        children: [
          if (isPopular)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.sm,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: AppTheme.success,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
              ),
              child: const Text(
                'POPULAR',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          
          const SizedBox(height: AppTheme.sm),
          
          Text(
            title,
            style: AppTheme.h4,
          ),
          
          const SizedBox(height: AppTheme.sm),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                price,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                period,
                style: AppTheme.caption,
              ),
            ],
          ),
          
          if (isPopular)
            const Text(
              '₹${AppConstants.yearlyPrice}/year',
              style: AppTheme.caption,
            ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).scale();
  }

  Widget _buildFeatureList() {
    final features = [
      'Unlimited app blocking',
      'AI exercise detection',
      'Advanced analytics',
      'Custom exercise routines',
      'No advertisements',
      'Priority support',
    ];

    return Column(
      children: [
        const Text(
          'What\'s Included',
          style: AppTheme.h3,
        ).animate().fadeIn(delay: 700.ms),
        
        const SizedBox(height: AppTheme.md),
        
        ...features.asMap().entries.map((entry) {
          final index = entry.key;
          final feature = entry.value;
          
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTheme.xs),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: AppTheme.success,
                  size: 20,
                ),
                const SizedBox(width: AppTheme.sm),
                Expanded(
                  child: Text(
                    feature,
                    style: AppTheme.body,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: (800 + index * 100).ms).slideX();
        }).toList(),
      ],
    );
  }
}
