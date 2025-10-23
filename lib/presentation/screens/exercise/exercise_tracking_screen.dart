import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/exercise_provider.dart';
import '../../providers/time_bank_provider.dart';

class ExerciseTrackingScreen extends StatefulWidget {
  final String exerciseType;
  
  const ExerciseTrackingScreen({
    super.key,
    required this.exerciseType,
  });

  @override
  State<ExerciseTrackingScreen> createState() => _ExerciseTrackingScreenState();
}

class _ExerciseTrackingScreenState extends State<ExerciseTrackingScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _timerController;
  late Animation<double> _pulseAnimation;
  
  bool _isTracking = false;
  int _currentReps = 0;
  Duration _sessionDuration = Duration.zero;
  DateTime? _sessionStartTime;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _timerController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _timerController.addListener(() {
      if (_isTracking && _sessionStartTime != null) {
        setState(() {
          _sessionDuration = DateTime.now().difference(_sessionStartTime!);
        });
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  String get _exerciseDisplayName {
    switch (widget.exerciseType) {
      case 'pushups':
        return 'Push-ups';
      case 'squats':
        return 'Squats';
      case 'planks':
        return 'Planks';
      case 'burpees':
        return 'Burpees';
      case 'jumping_jacks':
        return 'Jumping Jacks';
      default:
        return 'Exercise';
    }
  }

  IconData get _exerciseIcon {
    switch (widget.exerciseType) {
      case 'pushups':
        return Icons.directions_run;
      case 'squats':
        return Icons.accessibility_new;
      case 'planks':
        return Icons.sports_gymnastics;
      case 'burpees':
        return Icons.sports_handball;
      case 'jumping_jacks':
        return Icons.sports_motorsports;
      default:
        return Icons.fitness_center;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_exerciseDisplayName),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.stop),
            onPressed: _stopSession,
          ),
        ],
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
              // Timer and Stats
              Container(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Exercise Icon
                    AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _isTracking ? _pulseAnimation.value : 1.0,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _exerciseIcon,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    
                    // Timer
                    Text(
                      _formatDuration(_sessionDuration),
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Reps Counter
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: Text(
                        'Reps: $_currentReps',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Control Panel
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
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Start/Stop Button
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: _isTracking ? _pauseSession : _startSession,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _isTracking ? Colors.red : Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              elevation: 8,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isTracking ? Icons.pause : Icons.play_arrow,
                                  size: 28,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _isTracking ? 'PAUSE' : 'START',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // Rep Counter Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _incrementRep,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: const Text(
                              '+1 Rep',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Finish Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: OutlinedButton(
                            onPressed: _finishSession,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Theme.of(context).colorScheme.primary,
                              side: BorderSide(
                                color: Theme.of(context).colorScheme.primary,
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: const Text(
                              'FINISH SESSION',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  void _startSession() {
    setState(() {
      _isTracking = true;
      _sessionStartTime = DateTime.now();
    });
    _pulseController.repeat(reverse: true);
    _timerController.repeat();
  }

  void _pauseSession() {
    setState(() {
      _isTracking = false;
    });
    _pulseController.stop();
    _timerController.stop();
  }

  void _incrementRep() {
    setState(() {
      _currentReps++;
    });
  }

  void _stopSession() {
    _pauseSession();
    _finishSession();
  }

  void _finishSession() {
    if (_currentReps > 0 || _sessionDuration.inSeconds > 0) {
      // Save exercise session
      context.read<ExerciseProvider>().completeSession(
        _currentReps,
        _sessionDuration,
      );
      
      // Calculate time earned (1 minute per rep, minimum 1 minute)
      int timeEarned = (_currentReps * 60).clamp(60, 300); // 1-5 minutes max
      
      // Add time to bank
      context.read<TimeBankProvider>().addTime(timeEarned);
      
      // Show completion dialog
      _showCompletionDialog(timeEarned);
    } else {
      Navigator.pop(context);
    }
  }

  void _showCompletionDialog(int timeEarned) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Great Work!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.celebration,
              size: 64,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),
            Text('You completed $_currentReps reps!'),
            const SizedBox(height: 8),
            Text('Time earned: ${timeEarned ~/ 60} minutes'),
            const SizedBox(height: 8),
            Text('Session duration: ${_formatDuration(_sessionDuration)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close dialog
              Navigator.of(context).pop(); // Go back to selection
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}
