import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/exercise_session.dart';
import '../../../data/services/exercise_detection_service.dart';
import '../../providers/exercise_provider.dart';
import '../../providers/time_bank_provider.dart';
import '../../widgets/common/camera_preview_widget.dart';
import '../../widgets/common/exercise_overlay_widget.dart';

class ExerciseSessionScreen extends StatefulWidget {
  final ExerciseType exerciseType;

  const ExerciseSessionScreen({
    super.key,
    required this.exerciseType,
  });

  @override
  State<ExerciseSessionScreen> createState() => _ExerciseSessionScreenState();
}

class _ExerciseSessionScreenState extends State<ExerciseSessionScreen>
    with TickerProviderStateMixin {
  late ExerciseDetectionService _detectionService;
  late AnimationController _pulseController;
  late AnimationController _repController;
  
  bool _isSessionActive = false;
  bool _isPaused = false;
  String _currentFeedback = '';
  int _sessionStartTime = 0;

  @override
  void initState() {
    super.initState();
    _detectionService = ExerciseDetectionService();
    _setupAnimations();
    _setupDetectionService();
  }

  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);

    _repController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  void _setupDetectionService() {
    _detectionService.onRepDetected = (repCount, formScore, feedback) {
      setState(() {
        _currentFeedback = feedback;
      });
      
      // Animate rep counter
      _repController.forward().then((_) {
        _repController.reverse();
      });
      
      // Haptic feedback
      // HapticFeedback.mediumImpact();
    };

    _detectionService.onError = (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppTheme.error,
        ),
      );
    };
  }

  Future<void> _startSession() async {
    try {
      await _detectionService.initializeCamera();
      await _detectionService.startExerciseDetection(widget.exerciseType);
      
      setState(() {
        _isSessionActive = true;
        _sessionStartTime = DateTime.now().millisecondsSinceEpoch;
      });

      // Start exercise session in provider
      context.read<ExerciseProvider>().startExercise(widget.exerciseType);
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to start exercise: $e'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  Future<void> _pauseSession() async {
    if (_isPaused) {
      await _detectionService.startExerciseDetection(widget.exerciseType);
      context.read<ExerciseProvider>().resumeExercise();
    } else {
      await _detectionService.stopExerciseDetection();
      context.read<ExerciseProvider>().pauseExercise();
    }
    
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  Future<void> _endSession() async {
    await _detectionService.stopExerciseDetection();
    
    final exerciseProvider = context.read<ExerciseProvider>();
    final timeBankProvider = context.read<TimeBankProvider>();
    
    // Get the completed exercise session
    final session = exerciseProvider.currentSession;
    final repsCompleted = _detectionService.currentRepCount;
    
    if (session != null && repsCompleted > 0) {
      // Update the session with final data
      final completedSession = ExerciseSession(
        id: session.id,
        userId: session.userId,
        exerciseType: session.exerciseType,
        startTime: session.startTime,
        endTime: DateTime.now(),
        duration: DateTime.now().difference(session.startTime),
        repsCompleted: repsCompleted,
        averageFormScore: _detectionService.currentFormScore,
        caloriesBurned: repsCompleted * 5, // Rough estimate
        keyAngles: _detectionService.currentReps.map((rep) => rep.keyAngles).toList(),
        feedback: _detectionService.currentReps.map((rep) => rep.feedback).toList(),
      );
      
      // End the exercise session
      await exerciseProvider.endExercise();
      
      // Earn time based on reps completed
      await timeBankProvider.earnTimeFromExercise(
        session: completedSession,
        repsCompleted: repsCompleted,
      );
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Great job! You earned ${repsCompleted * AppConstants.repToMinuteRatio} minutes!',
            ),
            backgroundColor: AppTheme.success,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } else {
      // End session without earning time
      await exerciseProvider.endExercise();
    }
    
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          if (_isSessionActive)
            CameraPreviewWidget(
              cameraController: _detectionService.cameraController,
            )
          else
            _buildStartScreen(),

          // Exercise overlay
          if (_isSessionActive)
            ExerciseOverlayWidget(
              exerciseType: widget.exerciseType,
              repCount: _detectionService.currentRepCount,
              formScore: _detectionService.currentFormScore,
              feedback: _currentFeedback,
              isPaused: _isPaused,
              pulseController: _pulseController,
              repController: _repController,
              onPause: _pauseSession,
              onEnd: _endSession,
            ),

          // Top controls
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: _endSession,
                  ),
                  if (_isSessionActive)
                    IconButton(
                      icon: Icon(
                        _isPaused ? Icons.play_arrow : Icons.pause,
                        color: Colors.white,
                      ),
                      onPressed: _pauseSession,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartScreen() {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.backgroundGradient,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Exercise icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
                ),
                child: Icon(
                  widget.exerciseType == ExerciseType.pushups
                      ? Icons.fitness_center
                      : Icons.directions_run,
                  size: 60,
                  color: Colors.white,
                ),
              ).animate().fadeIn(delay: 200.ms).scale(),

              const SizedBox(height: AppTheme.xl),

              // Exercise name
              Text(
                widget.exerciseType.name.toUpperCase(),
                style: AppTheme.h1,
              ).animate().fadeIn(delay: 400.ms),

              const SizedBox(height: AppTheme.md),

              // Instructions
              Text(
                'Position yourself in front of the camera and get ready to start!',
                style: AppTheme.body,
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 600.ms),

              const SizedBox(height: AppTheme.xl),

              // Start button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _startSession,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: AppTheme.lg),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                  ),
                  child: const Text(
                    'START EXERCISE',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: 800.ms).slideY(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _repController.dispose();
    _detectionService.dispose();
    super.dispose();
  }
}
