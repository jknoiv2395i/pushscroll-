import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class RatingRequestScreen extends StatefulWidget {
  const RatingRequestScreen({super.key});

  @override
  State<RatingRequestScreen> createState() => _RatingRequestScreenState();
}

class _RatingRequestScreenState extends State<RatingRequestScreen> {
  int _selectedRating = 0;
  bool _hasRated = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // App icon
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
              boxShadow: AppTheme.shadowLg,
            ),
            child: const Icon(
              Icons.fitness_center,
              size: 50,
              color: Colors.white,
            ),
          ).animate().fadeIn(delay: 200.ms).scale(),

          const SizedBox(height: AppTheme.xl),

          // Title
          const Text(
            'How was your experience?',
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: AppTheme.md),

          // Subtitle
          const Text(
            'Your feedback helps us improve and helps others discover Pushscroll',
            style: AppTheme.body,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: AppTheme.xl),

          // Rating stars
          _buildRatingStars(),

          const SizedBox(height: AppTheme.xl),

          // Rating feedback
          if (_selectedRating > 0) _buildRatingFeedback(),

          const SizedBox(height: AppTheme.xl),

          // Action buttons
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildRatingStars() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final isSelected = index < _selectedRating;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedRating = index + 1;
            });
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: Icon(
              isSelected ? Icons.star : Icons.star_border,
              size: 48,
              color: isSelected ? AppTheme.warning : AppTheme.textSecondary,
            ),
          ),
        );
      }),
    ).animate().fadeIn(delay: 800.ms).slideY();
  }

  Widget _buildRatingFeedback() {
    String feedback = '';
    Color feedbackColor = AppTheme.primary;

    if (_selectedRating >= 4) {
      feedback = 'Thank you! We\'re glad you\'re enjoying Pushscroll!';
      feedbackColor = AppTheme.success;
    } else if (_selectedRating >= 3) {
      feedback = 'Thanks for the feedback! We\'re working to make it better.';
      feedbackColor = AppTheme.warning;
    } else {
      feedback = 'We\'re sorry to hear that. We\'d love to know how we can improve.';
      feedbackColor = AppTheme.error;
    }

    return Container(
      padding: const EdgeInsets.all(AppTheme.md),
      decoration: BoxDecoration(
        color: feedbackColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: feedbackColor.withOpacity(0.3)),
      ),
      child: Text(
        feedback,
        style: AppTheme.body.copyWith(color: feedbackColor),
        textAlign: TextAlign.center,
      ),
    ).animate().fadeIn(delay: 1000.ms).slideY();
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (_selectedRating >= 4) ...[
          // Rate on store button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _rateOnStore,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              child: const Text(
                'Rate on App Store',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ).animate().fadeIn(delay: 1200.ms).slideY(),

          const SizedBox(height: AppTheme.md),
        ],

        if (_selectedRating < 4) ...[
          // Feedback button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _sendFeedback,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              child: const Text(
                'Send Feedback',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ).animate().fadeIn(delay: 1200.ms).slideY(),

          const SizedBox(height: AppTheme.md),
        ],

        // Skip button
        TextButton(
          onPressed: _skipRating,
          child: const Text(
            'Maybe later',
            style: TextStyle(
              color: AppTheme.textSecondary,
              decoration: TextDecoration.underline,
            ),
          ),
        ).animate().fadeIn(delay: 1400.ms).slideY(),
      ],
    );
  }

  Future<void> _rateOnStore() async {
    try {
      // TODO: Implement actual store rating
      const url = 'https://play.google.com/store/apps/details?id=com.example.pushscroll_app';
      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      }
      
      setState(() {
        _hasRated = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thank you for rating us!'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.of(context).pushNamed('/onboarding/next');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening store: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    }
  }

  void _sendFeedback() {
    // TODO: Implement feedback form or email
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: const Text('This would open a feedback form or email composer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _skipRating() {
    Navigator.of(context).pushNamed('/onboarding/next');
  }
}
