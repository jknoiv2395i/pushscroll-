import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/exercise_provider.dart';
import 'exercise_tracking_screen.dart';
import 'camera_exercise_screen.dart';
import '../../../data/models/exercise_session.dart';

class ExerciseSelectionScreen extends StatefulWidget {
  const ExerciseSelectionScreen({super.key});

  @override
  State<ExerciseSelectionScreen> createState() => _ExerciseSelectionScreenState();
}

class _ExerciseSelectionScreenState extends State<ExerciseSelectionScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Start Exercise'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.surface,
            ],
            stops: const [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.fitness_center,
                      size: 64,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Choose Your Exercise',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select an exercise to start tracking and earn time credits',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              
              // Exercise Options
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildExerciseCard(
                        context,
                        icon: Icons.directions_run,
                        title: 'Push-ups',
                        description: 'Track push-up repetitions with camera',
                        color: Colors.orange,
                        onTap: () => _startExercise(context, 'pushups'),
                      ),
                      const SizedBox(height: 16),
                      _buildExerciseCard(
                        context,
                        icon: Icons.accessibility_new,
                        title: 'Squats',
                        description: 'Track squat repetitions with camera',
                        color: Colors.green,
                        onTap: () => _startExercise(context, 'squats'),
                      ),
                      const SizedBox(height: 16),
                      _buildExerciseCard(
                        context,
                        icon: Icons.sports_gymnastics,
                        title: 'Planks',
                        description: 'Track plank duration with camera',
                        color: Colors.blue,
                        onTap: () => _startExercise(context, 'planks'),
                      ),
                      const SizedBox(height: 16),
                      _buildExerciseCard(
                        context,
                        icon: Icons.sports_handball,
                        title: 'Burpees',
                        description: 'Track burpee repetitions with camera',
                        color: Colors.red,
                        onTap: () => _startExercise(context, 'burpees'),
                      ),
                      const SizedBox(height: 16),
                      _buildExerciseCard(
                        context,
                        icon: Icons.sports_motorsports,
                        title: 'Jumping Jacks',
                        description: 'Track jumping jack repetitions',
                        color: Colors.purple,
                        onTap: () => _startExercise(context, 'jumping_jacks'),
                      ),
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

  Widget _buildExerciseCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startExercise(BuildContext context, String exerciseType) {
    // Convert string to ExerciseType enum
    ExerciseType type;
    switch (exerciseType.toLowerCase()) {
      case 'pushups':
        type = ExerciseType.pushups;
        break;
      case 'squats':
        type = ExerciseType.squats;
        break;
      case 'planks':
        type = ExerciseType.planks;
        break;
      case 'burpees':
        type = ExerciseType.burpees;
        break;
      case 'jumping_jacks':
        type = ExerciseType.jumpingJacks;
        break;
      default:
        type = ExerciseType.pushups;
    }
    
    // Navigate to camera-based exercise screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraExerciseScreen(exerciseType: type),
      ),
    );
  }
}