import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class CalculatingPlanScreen extends StatefulWidget {
  const CalculatingPlanScreen({super.key});

  @override
  State<CalculatingPlanScreen> createState() => _CalculatingPlanScreenState();
}

class _CalculatingPlanScreenState extends State<CalculatingPlanScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _progressController;
  int _currentStep = 0;
  bool _isComplete = false;

  final List<Map<String, dynamic>> _calculationSteps = [
    {
      'title': 'Analyzing your usage patterns',
      'description': 'Understanding how you use your phone',
      'icon': Icons.analytics,
      'duration': 2000,
    },
    {
      'title': 'Calculating optimal exercise frequency',
      'description': 'Determining the best workout schedule for you',
      'icon': Icons.fitness_center,
      'duration': 2500,
    },
    {
      'title': 'Setting up your time bank',
      'description': 'Configuring your screen time earning system',
      'icon': Icons.account_balance_wallet,
      'duration': 2000,
    },
    {
      'title': 'Personalizing your experience',
      'description': 'Creating your custom fitness journey',
      'icon': Icons.person,
      'duration': 3000,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _progressController = AnimationController(
      duration: const Duration(milliseconds: 10000),
      vsync: this,
    );

    _startCalculation();
  }

  Future<void> _startCalculation() async {
    for (int i = 0; i < _calculationSteps.length; i++) {
      setState(() {
        _currentStep = i;
      });

      await Future.delayed(Duration(milliseconds: _calculationSteps[i]['duration']));
    }

    setState(() {
      _isComplete = true;
    });

    // Wait a bit then navigate to next screen
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      Navigator.of(context).pushNamed('/onboarding/next');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Main icon with pulse animation
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: 1.0 + (_pulseController.value * 0.1),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.auto_awesome,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              );
            },
          ).animate().fadeIn(delay: 200.ms).scale(),

          const SizedBox(height: AppTheme.xl),

          // Title
          const Text(
            'Calculating Your Plan',
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: AppTheme.md),

          const Text(
            'We\'re analyzing your data to create the perfect fitness plan for you.',
            style: AppTheme.body,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: AppTheme.xl),

          // Progress indicator
          _buildProgressIndicator(),

          const SizedBox(height: AppTheme.xl),

          // Current step
          if (!_isComplete) _buildCurrentStep(),

          const SizedBox(height: AppTheme.lg),

          // Completion message
          if (_isComplete) _buildCompletionMessage(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        // Progress bar
        Container(
          width: double.infinity,
          height: 8,
          decoration: BoxDecoration(
            color: AppTheme.textSecondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: AnimatedBuilder(
            animation: _progressController,
            builder: (context, child) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _progressController.value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: AppTheme.md),

        // Progress text
        Text(
          '${(_progressController.value * 100).toInt()}% Complete',
          style: AppTheme.caption,
        ),
      ],
    ).animate().fadeIn(delay: 800.ms).slideY();
  }

  Widget _buildCurrentStep() {
    final step = _calculationSteps[_currentStep];
    
    return Container(
      padding: const EdgeInsets.all(AppTheme.lg),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowMd,
      ),
      child: Row(
        children: [
          // Step icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Icon(
              step['icon'] as IconData,
              color: AppTheme.primary,
              size: 24,
            ),
          ),

          const SizedBox(width: AppTheme.md),

          // Step content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step['title'] as String,
                  style: AppTheme.h4,
                ),
                const SizedBox(height: AppTheme.xs),
                Text(
                  step['description'] as String,
                  style: AppTheme.caption,
                ),
              ],
            ),
          ),

          // Loading indicator
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 1000.ms).slideX();
  }

  Widget _buildCompletionMessage() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.lg),
      decoration: BoxDecoration(
        gradient: AppTheme.successGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowLg,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.check_circle,
            color: Colors.white,
            size: 48,
          ),
          const SizedBox(height: AppTheme.md),
          const Text(
            'Plan Ready!',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppTheme.sm),
          const Text(
            'Your personalized fitness plan has been created.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).scale();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }
}
