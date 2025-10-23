import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/user_provider.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Widget> _onboardingScreens = [
    const _WelcomeScreen(),
    const _SubscriptionIntroScreen(),
    const _ExerciseIntroScreen(),
    const _PermissionsScreen(),
    const _CompleteScreen(),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _onboardingScreens.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _completeOnboarding() {
    context.read<UserProvider>().completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Progress indicator
              if (_currentPage > 0 && _currentPage < _onboardingScreens.length - 1)
                Padding(
                  padding: const EdgeInsets.all(AppTheme.md),
                  child: SmoothPageIndicator(
                    controller: _pageController,
                    count: _onboardingScreens.length,
                    effect: const WormEffect(
                      dotColor: AppTheme.textSecondary,
                      activeDotColor: AppTheme.primary,
                      dotHeight: 8,
                      dotWidth: 8,
                      spacing: 8,
                    ),
                  ),
                ),
              
              // Page content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: _onboardingScreens.length,
                  itemBuilder: (context, index) {
                    return _onboardingScreens[index];
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Simple onboarding screens for preview
class _WelcomeScreen extends StatelessWidget {
  const _WelcomeScreen();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.fitness_center,
            size: 80,
            color: AppTheme.primary,
          ),
          const SizedBox(height: AppTheme.xl),
          Text(
            'Welcome to Pushscroll',
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.md),
          Text(
            'Transform your phone addiction into healthy exercise habits',
            style: AppTheme.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.xxl),
          ElevatedButton(
            onPressed: () {
              // Navigate to next screen
            },
            child: const Text('Get Started'),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionIntroScreen extends StatelessWidget {
  const _SubscriptionIntroScreen();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.star,
            size: 80,
            color: AppTheme.warning,
          ),
          const SizedBox(height: AppTheme.xl),
          Text(
            'Premium Features',
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.md),
          Text(
            'Unlock advanced exercise tracking, analytics, and personalized coaching',
            style: AppTheme.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.xxl),
          ElevatedButton(
            onPressed: () {
              // Navigate to next screen
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}

class _ExerciseIntroScreen extends StatelessWidget {
  const _ExerciseIntroScreen();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.sports_gymnastics,
            size: 80,
            color: AppTheme.success,
          ),
          const SizedBox(height: AppTheme.xl),
          Text(
            'Exercise Tracking',
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.md),
          Text(
            'Use your camera to track push-ups and squats with AI-powered form analysis',
            style: AppTheme.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.xxl),
          ElevatedButton(
            onPressed: () {
              // Navigate to next screen
            },
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }
}

class _PermissionsScreen extends StatelessWidget {
  const _PermissionsScreen();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.security,
            size: 80,
            color: AppTheme.primary,
          ),
          const SizedBox(height: AppTheme.xl),
          Text(
            'Permissions',
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.md),
          Text(
            'We need camera access for exercise tracking and app usage monitoring',
            style: AppTheme.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.xxl),
          ElevatedButton(
            onPressed: () {
              // Navigate to next screen
            },
            child: const Text('Grant Permissions'),
          ),
        ],
      ),
    );
  }
}

class _CompleteScreen extends StatelessWidget {
  const _CompleteScreen();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.check_circle,
            size: 80,
            color: AppTheme.success,
          ),
          const SizedBox(height: AppTheme.xl),
          Text(
            'Setup Complete!',
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.md),
          Text(
            'You\'re ready to start your fitness journey with Pushscroll',
            style: AppTheme.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.xxl),
          ElevatedButton(
            onPressed: () {
              context.read<UserProvider>().completeOnboarding();
            },
            child: const Text('Start App'),
          ),
        ],
      ),
    );
  }
}
