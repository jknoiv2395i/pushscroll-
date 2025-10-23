import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/exercise_session.dart';

class ExerciseOverlayWidget extends StatelessWidget {
  final ExerciseType exerciseType;
  final int repCount;
  final double formScore;
  final String feedback;
  final bool isPaused;
  final AnimationController pulseController;
  final AnimationController repController;
  final VoidCallback onPause;
  final VoidCallback onEnd;

  const ExerciseOverlayWidget({
    super.key,
    required this.exerciseType,
    required this.repCount,
    required this.formScore,
    required this.feedback,
    required this.isPaused,
    required this.pulseController,
    required this.repController,
    required this.onPause,
    required this.onEnd,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Rep counter (center)
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Rep count
              AnimatedBuilder(
                animation: repController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + (repController.value * 0.3),
                    child: Container(
                      padding: const EdgeInsets.all(AppTheme.lg),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
                        border: Border.all(
                          color: AppTheme.primary,
                          width: 3,
                        ),
                      ),
                      child: Text(
                        repCount.toString(),
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: AppTheme.sm),
              
              // Rep label
              Text(
                'REPS',
                style: AppTheme.caption.copyWith(
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),

        // Form score (top left)
        Positioned(
          top: 100,
          left: AppTheme.md,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.md,
              vertical: AppTheme.sm,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star,
                  color: _getFormScoreColor(),
                  size: 20,
                ),
                const SizedBox(width: AppTheme.xs),
                Text(
                  '${(formScore * 100).toInt()}%',
                  style: AppTheme.body.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Feedback (top center)
        if (feedback.isNotEmpty)
          Positioned(
            top: 100,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.md,
                  vertical: AppTheme.sm,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Text(
                  feedback,
                  style: AppTheme.body.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

        // Exercise type (top right)
        Positioned(
          top: 100,
          right: AppTheme.md,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.md,
              vertical: AppTheme.sm,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Text(
              exerciseType.name.toUpperCase(),
              style: AppTheme.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),

        // Pause overlay
        if (isPaused)
          Container(
            color: Colors.black.withOpacity(0.8),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedBuilder(
                    animation: pulseController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: 1.0 + (pulseController.value * 0.2),
                        child: const Icon(
                          Icons.pause_circle_filled,
                          size: 80,
                          color: AppTheme.primary,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppTheme.md),
                  const Text(
                    'PAUSED',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: AppTheme.sm),
                  const Text(
                    'Tap to resume',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Bottom controls
        Positioned(
          bottom: 50,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Pause/Resume button
              _buildControlButton(
                icon: isPaused ? Icons.play_arrow : Icons.pause,
                onPressed: onPause,
                color: AppTheme.primary,
              ),
              
              // End button
              _buildControlButton(
                icon: Icons.stop,
                onPressed: onEnd,
                color: AppTheme.error,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }

  Color _getFormScoreColor() {
    if (formScore >= 0.8) return AppTheme.success;
    if (formScore >= 0.6) return AppTheme.warning;
    return AppTheme.error;
  }
}
