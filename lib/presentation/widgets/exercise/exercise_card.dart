import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/exercise_session.dart';

class ExerciseCard extends StatelessWidget {
  final ExerciseType exerciseType;
  final VoidCallback onTap;
  final bool isSelected;

  const ExerciseCard({
    super.key,
    required this.exerciseType,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppTheme.sm),
        padding: const EdgeInsets.all(AppTheme.md),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withOpacity(0.1) : AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          border: Border.all(
            color: isSelected ? AppTheme.primary : AppTheme.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? AppTheme.shadowLg : AppTheme.shadowSm,
        ),
        child: Row(
          children: [
            // Exercise Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: _getExerciseColor(exerciseType).withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Icon(
                _getExerciseIcon(exerciseType),
                color: _getExerciseColor(exerciseType),
                size: 32,
              ),
            ),
            
            const SizedBox(width: AppTheme.md),
            
            // Exercise Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getExerciseName(exerciseType),
                    style: AppTheme.h4.copyWith(
                      color: isSelected ? AppTheme.primary : AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppTheme.xs),
                  Text(
                    _getExerciseDescription(exerciseType),
                    style: AppTheme.caption.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppTheme.xs),
                  Row(
                    children: [
                      Icon(
                        Icons.timer,
                        size: 16,
                        color: AppTheme.textSecondary,
                      ),
                      const SizedBox(width: AppTheme.xs),
                      Text(
                        '1 rep = 1 minute',
                        style: AppTheme.caption.copyWith(
                          color: AppTheme.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Selection Indicator
            if (isSelected)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 16,
                ),
              )
            else
              Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.textSecondary,
                size: 20,
              ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX();
  }

  Color _getExerciseColor(ExerciseType type) {
    switch (type) {
      case ExerciseType.pushups:
        return Colors.orange;
      case ExerciseType.squats:
        return Colors.green;
      case ExerciseType.planks:
        return Colors.blue;
      case ExerciseType.burpees:
        return Colors.red;
      case ExerciseType.jumpingJacks:
        return Colors.purple;
    }
  }

  IconData _getExerciseIcon(ExerciseType type) {
    switch (type) {
      case ExerciseType.pushups:
        return Icons.directions_run;
      case ExerciseType.squats:
        return Icons.accessibility_new;
      case ExerciseType.planks:
        return Icons.sports_gymnastics;
      case ExerciseType.burpees:
        return Icons.sports_handball;
      case ExerciseType.jumpingJacks:
        return Icons.sports_motorsports;
    }
  }

  String _getExerciseName(ExerciseType type) {
    switch (type) {
      case ExerciseType.pushups:
        return 'Push-ups';
      case ExerciseType.squats:
        return 'Squats';
      case ExerciseType.planks:
        return 'Planks';
      case ExerciseType.burpees:
        return 'Burpees';
      case ExerciseType.jumpingJacks:
        return 'Jumping Jacks';
    }
  }

  String _getExerciseDescription(ExerciseType type) {
    switch (type) {
      case ExerciseType.pushups:
        return 'Upper body strength exercise';
      case ExerciseType.squats:
        return 'Lower body strength exercise';
      case ExerciseType.planks:
        return 'Core stability exercise';
      case ExerciseType.burpees:
        return 'Full body cardio exercise';
      case ExerciseType.jumpingJacks:
        return 'Cardio and coordination exercise';
    }
  }
}
