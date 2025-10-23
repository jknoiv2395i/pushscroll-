import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class QuittingPsychologyScreen extends StatefulWidget {
  const QuittingPsychologyScreen({super.key});

  @override
  State<QuittingPsychologyScreen> createState() => _QuittingPsychologyScreenState();
}

class _QuittingPsychologyScreenState extends State<QuittingPsychologyScreen> {
  int _currentSlide = 0;
  late PageController _pageController;

  final List<Map<String, dynamic>> _psychologySlides = [
    {
      'title': 'Understanding Phone Addiction',
      'subtitle': 'Why it\'s so hard to put down your phone',
      'content': [
        'Dopamine hits from notifications create addiction cycles',
        'Social media triggers fear of missing out (FOMO)',
        'Instant gratification becomes a habit',
        'Your brain craves the next notification',
      ],
      'icon': Icons.psychology,
      'color': AppTheme.primary,
    },
    {
      'title': 'The Science of Habit Formation',
      'subtitle': 'How habits are created and broken',
      'content': [
        'Habits follow a cue-routine-reward loop',
        'Breaking habits requires replacing the routine',
        'Exercise provides natural dopamine and endorphins',
        'New healthy habits can replace old ones',
      ],
      'icon': Icons.science,
      'color': AppTheme.success,
    },
    {
      'title': 'The Power of Positive Replacement',
      'subtitle': 'Why exercise works better than restriction',
      'content': [
        'Exercise gives you a sense of accomplishment',
        'Physical activity releases natural feel-good chemicals',
        'You earn your screen time through effort',
        'This creates a positive association with exercise',
      ],
      'icon': Icons.trending_up,
      'color': AppTheme.warning,
    },
    {
      'title': 'Building Sustainable Change',
      'subtitle': 'Creating lasting healthy habits',
      'content': [
        'Start small and build momentum',
        'Celebrate every small victory',
        'Focus on progress, not perfection',
        'Make exercise a reward, not a punishment',
      ],
      'icon': Icons.self_improvement,
      'color': AppTheme.primaryLight,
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
                      'The Psychology of Change',
                      style: AppTheme.h2,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            // Progress indicator
            _buildProgressIndicator(),

            const SizedBox(height: AppTheme.lg),

            // Psychology slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentSlide = index;
                  });
                },
                itemCount: _psychologySlides.length,
                itemBuilder: (context, index) {
                  return _buildPsychologySlide(_psychologySlides[index]);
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
                  if (_currentSlide > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousSlide,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          ),
                        ),
                        child: const Text('Previous'),
                      ),
                    ),
                  
                  if (_currentSlide > 0) const SizedBox(width: AppTheme.md),
                  
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextSlide,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        ),
                      ),
                      child: Text(
                        _currentSlide == _psychologySlides.length - 1 ? 'Continue' : 'Next',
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

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.lg),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Slide ${_currentSlide + 1} of ${_psychologySlides.length}',
                style: AppTheme.caption,
              ),
              Text(
                '${((_currentSlide + 1) / _psychologySlides.length * 100).toInt()}%',
                style: AppTheme.caption,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.sm),
          LinearProgressIndicator(
            value: (_currentSlide + 1) / _psychologySlides.length,
            backgroundColor: AppTheme.textSecondary.withOpacity(0.1),
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildPsychologySlide(Map<String, dynamic> slide) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        children: [
          // Slide icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  slide['color'] as Color,
                  (slide['color'] as Color).withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
              boxShadow: [
                BoxShadow(
                  color: (slide['color'] as Color).withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              slide['icon'] as IconData,
              size: 50,
              color: Colors.white,
            ),
          ).animate().fadeIn(delay: 200.ms).scale(),

          const SizedBox(height: AppTheme.xl),

          // Slide title
          Text(
            slide['title'] as String,
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: AppTheme.sm),

          // Slide subtitle
          Text(
            slide['subtitle'] as String,
            style: AppTheme.h3.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: AppTheme.xl),

          // Content points
          Expanded(
            child: ListView.builder(
              itemCount: (slide['content'] as List<String>).length,
              itemBuilder: (context, index) {
                final point = (slide['content'] as List<String>)[index];
                
                return Container(
                  margin: const EdgeInsets.only(bottom: AppTheme.md),
                  padding: const EdgeInsets.all(AppTheme.md),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBackground,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                    boxShadow: AppTheme.shadowSm,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: slide['color'] as Color,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppTheme.md),
                      Expanded(
                        child: Text(
                          point,
                          style: AppTheme.body,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: (800 + index * 100).ms).slideX();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _psychologySlides.asMap().entries.map((entry) {
        final index = entry.key;
        final isActive = index == _currentSlide;
        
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

  void _previousSlide() {
    if (_currentSlide > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _nextSlide() {
    if (_currentSlide < _psychologySlides.length - 1) {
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
