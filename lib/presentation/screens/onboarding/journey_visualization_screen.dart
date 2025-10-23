import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';

class JourneyVisualizationScreen extends StatelessWidget {
  const JourneyVisualizationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 5-star rating badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.md,
              vertical: AppTheme.sm,
            ),
            decoration: BoxDecoration(
              gradient: AppTheme.successGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: AppTheme.xs),
                const Text(
                  '4.7',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms).scale(),

          const SizedBox(height: AppTheme.xl),

          // Main title
          const Text(
            'Your Journey to Better Habits',
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: AppTheme.lg),

          // Progress comparison
          _buildProgressComparison(),

          const SizedBox(height: AppTheme.xl),

          // Benefits list
          _buildBenefitsList(),

          const SizedBox(height: AppTheme.xl),

          // Join button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                // Navigate to next screen
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              child: const Text(
                'Join Pushscroll',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ).animate().fadeIn(delay: 1000.ms).slideY(),
        ],
      ),
    );
  }

  Widget _buildProgressComparison() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.lg),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowMd,
      ),
      child: Column(
        children: [
          const Text(
            'Conventional vs Pushscroll',
            style: AppTheme.h3,
          ),
          
          const SizedBox(height: AppTheme.lg),
          
          Row(
            children: [
              Expanded(
                child: _buildComparisonColumn(
                  title: 'Conventional',
                  items: [
                    '❌ Restrictive limits',
                    '❌ Guilt and shame',
                    '❌ Easy to bypass',
                    '❌ No positive replacement',
                  ],
                  color: AppTheme.error,
                ),
              ),
              
              const SizedBox(width: AppTheme.md),
              
              Expanded(
                child: _buildComparisonColumn(
                  title: 'Pushscroll',
                  items: [
                    '✅ Earning through exercise',
                    '✅ Positive reinforcement',
                    '✅ Built-in motivation',
                    '✅ Healthy habit formation',
                  ],
                  color: AppTheme.success,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY();
  }

  Widget _buildComparisonColumn({
    required String title,
    required List<String> items,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.h4.copyWith(color: color),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: AppTheme.md),
        
        ...items.map((item) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppTheme.xs),
          child: Text(
            item,
            style: AppTheme.caption,
          ),
        )).toList(),
      ],
    );
  }

  Widget _buildBenefitsList() {
    final benefits = [
      {
        'icon': Icons.fitness_center,
        'title': 'Exercise multiple times per day',
        'color': AppTheme.primary,
      },
      {
        'icon': Icons.work,
        'title': 'Do work, not mindless scrolling',
        'color': AppTheme.success,
      },
      {
        'icon': Icons.sentiment_very_satisfied,
        'title': 'Feel 30% more fulfilled',
        'color': AppTheme.warning,
      },
      {
        'icon': Icons.schedule,
        'title': 'Develop habits to save 30d this year',
        'color': AppTheme.primaryLight,
      },
    ];

    return Column(
      children: [
        const Text(
          'What you\'ll achieve:',
          style: AppTheme.h3,
        ),
        
        const SizedBox(height: AppTheme.md),
        
        ...benefits.asMap().entries.map((entry) {
          final index = entry.key;
          final benefit = entry.value;
          
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTheme.sm),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: benefit['color'] as Color,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  child: Icon(
                    benefit['icon'] as IconData,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                
                const SizedBox(width: AppTheme.md),
                
                Expanded(
                  child: Text(
                    benefit['title'] as String,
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
