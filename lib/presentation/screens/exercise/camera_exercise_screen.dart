import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math' as math;

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/services/pose_detection_service.dart';
import '../../../data/models/exercise_session.dart';
import '../../providers/exercise_provider.dart';
import '../../providers/time_bank_provider.dart';

class CameraExerciseScreen extends StatefulWidget {
  final ExerciseType exerciseType;

  const CameraExerciseScreen({
    super.key,
    required this.exerciseType,
  });

  @override
  State<CameraExerciseScreen> createState() => _CameraExerciseScreenState();
}

class _CameraExerciseScreenState extends State<CameraExerciseScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _repController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _repAnimation;

  int _repCount = 0;
  bool _isDetecting = false;
  Map<String, math.Point<double>>? _previousPose;
  String _formFeedback = 'Get ready to start!';
  double _formScore = 0.0;
  DateTime? _sessionStartTime;
  bool _isSessionActive = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _repController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _repAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _repController, curve: Curves.elasticOut),
    );

    _startSession();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _repController.dispose();
    super.dispose();
  }

  void _startSession() {
    setState(() {
      _sessionStartTime = DateTime.now();
      _isSessionActive = true;
      _isDetecting = true;
    });
    
    Provider.of<ExerciseProvider>(context, listen: false)
        .startExercise(widget.exerciseType);
    
    _startPoseDetection();
  }

  void _startPoseDetection() {
    // Simulate camera feed and pose detection
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted || !_isDetecting) return;
      
      _detectPose();
      _startPoseDetection(); // Continue detection loop
    });
  }

  void _detectPose() {
    final currentPose = PoseDetectionService.generateSimulatedPose();
    
    // Analyze form
    final formScore = PoseDetectionService.analyzeForm(
      widget.exerciseType.name,
      currentPose,
    );
    
    setState(() {
      _formScore = formScore.score;
      _formFeedback = formScore.feedback;
    });

    // Detect rep
    if (_previousPose != null) {
      final repDetected = PoseDetectionService.detectRep(
        widget.exerciseType.name,
        currentPose,
        _previousPose,
      );
      
      if (repDetected) {
        _addRep(formScore);
      }
    }
    
    _previousPose = currentPose;
  }

  void _addRep(ExerciseFormScore formScore) {
    setState(() {
      _repCount++;
    });
    
    _repController.forward().then((_) {
      _repController.reset();
    });

    // Add rep to exercise provider
    Provider.of<ExerciseProvider>(context, listen: false).addRep(
      formScore: formScore.score,
      keyAngles: formScore.keyAngles,
      feedback: formScore.feedback,
    );

    // Add time to time bank
    Provider.of<TimeBankProvider>(context, listen: false).addTime(1);
  }

  void _pauseSession() {
    setState(() {
      _isDetecting = false;
    });
    Provider.of<ExerciseProvider>(context, listen: false).pauseExercise();
  }

  void _resumeSession() {
    setState(() {
      _isDetecting = true;
    });
    Provider.of<ExerciseProvider>(context, listen: false).resumeExercise();
    _startPoseDetection();
  }

  void _endSession() {
    setState(() {
      _isDetecting = false;
      _isSessionActive = false;
    });

    final duration = _sessionStartTime != null 
        ? DateTime.now().difference(_sessionStartTime!)
        : const Duration(seconds: 0);

    Provider.of<ExerciseProvider>(context, listen: false).completeSession(
      _repCount,
      duration,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.cardBackground,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(AppTheme.md),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: _endSession,
                    ),
                    Expanded(
                      child: Text(
                        '${widget.exerciseType.name.toUpperCase()} Session',
                        style: AppTheme.h3,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      icon: Icon(_isDetecting ? Icons.pause : Icons.play_arrow),
                      onPressed: _isDetecting ? _pauseSession : _resumeSession,
                    ),
                  ],
                ),
              ),

              // Camera View (Simulated)
              Expanded(
                flex: 3,
                child: Container(
                  margin: const EdgeInsets.all(AppTheme.md),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBackground,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    border: Border.all(color: AppTheme.primary, width: 2),
                  ),
                  child: Stack(
                    children: [
                      // Simulated camera feed
                      Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppTheme.primary.withOpacity(0.1),
                              AppTheme.secondary.withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.videocam,
                                size: 64,
                                color: AppTheme.primary,
                              ),
                              SizedBox(height: AppTheme.sm),
                              Text(
                                'Camera View',
                                style: TextStyle(
                                  color: AppTheme.primary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Pose detection active',
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Form feedback overlay
                      Positioned(
                        top: 16,
                        left: 16,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.all(AppTheme.sm),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBackground.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            border: Border.all(
                              color: _getFormScoreColor(_formScore),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    _getFormScoreIcon(_formScore),
                                    color: _getFormScoreColor(_formScore),
                                    size: 20,
                                  ),
                                  const SizedBox(width: AppTheme.xs),
                                  Text(
                                    'Form Score: ${(_formScore * 100).toInt()}%',
                                    style: AppTheme.caption.copyWith(
                                      color: _getFormScoreColor(_formScore),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppTheme.xs),
                              Text(
                                _formFeedback,
                                style: AppTheme.caption,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Stats Section
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.md),
                  child: Column(
                    children: [
                      // Rep Counter
                      Container(
                        padding: const EdgeInsets.all(AppTheme.lg),
                        decoration: BoxDecoration(
                          color: AppTheme.cardBackground,
                          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                          boxShadow: AppTheme.shadowLg,
                        ),
                        child: Column(
                          children: [
                            Text(
                              'REPS',
                              style: AppTheme.caption.copyWith(
                                color: AppTheme.textSecondary,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: AppTheme.sm),
                            AnimatedBuilder(
                              animation: _repAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: 1.0 + (_repAnimation.value * 0.3),
                                  child: Text(
                                    '$_repCount',
                                    style: AppTheme.h1.copyWith(
                                      color: AppTheme.primary,
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: AppTheme.sm),
                            Text(
                              'Minutes Earned: ${_repCount}',
                              style: AppTheme.body.copyWith(
                                color: AppTheme.success,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ).animate().fadeIn(delay: 200.ms).slideY(),

                      const SizedBox(height: AppTheme.md),

                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _isDetecting ? _pauseSession : _resumeSession,
                              icon: Icon(_isDetecting ? Icons.pause : Icons.play_arrow),
                              label: Text(_isDetecting ? 'Pause' : 'Resume'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _isDetecting 
                                    ? AppTheme.warning 
                                    : AppTheme.success,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppTheme.md,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppTheme.md),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _endSession,
                              icon: const Icon(Icons.stop),
                              label: const Text('End'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.error,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppTheme.md,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                ),
                              ),
                            ),
                          ),
                        ],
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

  Color _getFormScoreColor(double score) {
    if (score >= 0.8) return AppTheme.success;
    if (score >= 0.6) return AppTheme.warning;
    return AppTheme.error;
  }

  IconData _getFormScoreIcon(double score) {
    if (score >= 0.8) return Icons.check_circle;
    if (score >= 0.6) return Icons.warning;
    return Icons.error;
  }
}
