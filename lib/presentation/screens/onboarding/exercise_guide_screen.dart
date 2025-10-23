import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/exercise_session.dart';

class ExerciseGuideScreen extends StatefulWidget {
  const ExerciseGuideScreen({super.key});

  @override
  State<ExerciseGuideScreen> createState() => _ExerciseGuideScreenState();
}

class _ExerciseGuideScreenState extends State<ExerciseGuideScreen> {
  int _currentExercise = 0;
  late PageController _pageController;

  final List<Map<String, dynamic>> _exercises = [
    {
      'type': ExerciseType.pushups,
      'name': 'Push-ups',
      'description': 'Build upper body strength and core stability',
      'instructions': [
        'Start in a plank position with hands shoulder-width apart',
        'Lower your body until your chest nearly touches the floor',
        'Push back up to the starting position',
        'Keep your body straight throughout the movement',
      ],
      'benefits': [
        'Strengthens chest, shoulders, and triceps',
        'Improves core stability',
        'Builds functional strength',
        'No equipment needed',
      ],
      'icon': Icons.fitness_center,
      'color': AppTheme.primary,
    },
    {
      'type': ExerciseType.squats,
      'name': 'Squats',
      'description': 'Strengthen your legs and glutes',
      'instructions': [
        'Stand with feet shoulder-width apart',
        'Lower your body as if sitting back into a chair',
        'Keep your chest up and knees behind your toes',
        'Return to standing position',
      ],
      'benefits': [
        'Strengthens legs and glutes',
        'Improves balance and coordination',
        'Burns calories effectively',
        'Functional movement pattern',
      ],
      'icon': Icons.directions_run,
      'color': AppTheme.success,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(AppTheme.lg),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Exercise Guide',
                      style: AppTheme.h2,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Exercise pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentExercise = index;
                  });
                },
                itemCount: _exercises.length,
                itemBuilder: (context, index) {
                  return _buildExercisePage(_exercises[index]);
                },
              ),
            ),

            // Page indicator
            _buildPageIndicator(),

            const SizedBox(height: AppTheme.lg),

            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(AppTheme.lg),
              child: Row(
                children: [
                  if (_currentExercise > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousExercise,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                        ),
                        child: const Text('Previous'),
                      ),
                    ),
                  
                  if (_currentExercise > 0) const SizedBox(width: AppTheme.md),
                  
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextExercise,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        ),
                      ),
                      child: Text(
                        _currentExercise == _exercises.length - 1 ? 'Get Started' : 'Next',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExercisePage(Map<String, dynamic> exercise) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        children: [
          // Exercise icon
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  exercise['color'] as Color,
                  (exercise['color'] as Color).withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
              boxShadow: [
                BoxShadow(
                  color: (exercise['color'] as Color).withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              exercise['icon'] as IconData,
              size: 60,
              color: Colors.white,
            ),
          ).animate().fadeIn(delay: 200.ms).scale(),

          const SizedBox(height: AppTheme.xl),

          // Exercise name
          Text(
            exercise['name'] as String,
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: AppTheme.sm),

          // Description
          Text(
            exercise['description'] as String,
            style: AppTheme.body,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: AppTheme.xl),

          // Instructions
          _buildInstructions(exercise['instructions'] as List<String>),

          const SizedBox(height: AppTheme.lg),

          // Benefits
          _buildBenefits(exercise['benefits'] as List<String>),
        ],
      ),
    );
  }

  Widget _buildInstructions(List<String> instructions) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'How to do it:',
          style: AppTheme.h3,
        ),
        const SizedBox(height: AppTheme.md),
        
        ...instructions.asMap().entries.map((entry) {
          final index = entry.key;
          final instruction = entry.value;
          
          return Padding(
            padding: const EdgeInsets.only(bottom: AppTheme.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTheme.md),
                Expanded(
                  child: Text(
                    instruction,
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

  Widget _buildBenefits(List<String> benefits) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Benefits:',
          style: AppTheme.h3,
        ),
        const SizedBox(height: AppTheme.md),
        
        ...benefits.map((benefit) => Padding(
          padding: const EdgeInsets.only(bottom: AppTheme.sm),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle,
                color: AppTheme.success,
                size: 20,
              ),
              const SizedBox(width: AppTheme.md),
              Expanded(
                child: Text(
                  benefit,
                  style: AppTheme.body,
                ),
              ),
            ],
          ),
        )).toList(),
      ],
    ).animate().fadeIn(delay: 1000.ms).slideY();
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _exercises.asMap().entries.map((entry) {
        final index = entry.key;
        final isActive = index == _currentExercise;
        
        return Container(
          width: isActive ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isActive ? AppTheme.primary : AppTheme.textSecondary.withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }).toList(),
    );
  }

  void _previousExercise() {
    if (_currentExercise > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextExercise() {
    if (_currentExercise < _exercises.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Navigate to next screen
      Navigator.of(context).pushNamed('/onboarding/next');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
