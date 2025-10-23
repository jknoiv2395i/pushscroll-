import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class OneTimeOfferScreen extends StatefulWidget {
  const OneTimeOfferScreen({super.key});

  @override
  State<OneTimeOfferScreen> createState() => _OneTimeOfferScreenState();
}

class _OneTimeOfferScreenState extends State<OneTimeOfferScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _countdownController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _countdownController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.lg),
            child: Column(
              children: [
                // Header
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: AppTheme.textPrimary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    // Countdown timer
                    _buildCountdownTimer(),
                  ],
                ),

                const SizedBox(height: AppTheme.xl),

                // Main content
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Offer badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.md,
                          vertical: AppTheme.sm,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppTheme.errorGradient,
                          borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
                        ),
                        child: const Text(
                          'LIMITED TIME OFFER',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                      ).animate().fadeIn(delay: 200.ms).scale(),

                      const SizedBox(height: AppTheme.xl),

                      // Main offer
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: 1.0 + (_pulseController.value * 0.05),
                            child: Container(
                              padding: const EdgeInsets.all(AppTheme.xl),
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                                boxShadow: AppTheme.shadowLg,
                              ),
                              child: Column(
                                children: [
                                  const Text(
                                    '50% OFF',
                                    style: TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: AppTheme.sm),
                                  const Text(
                                    'Lifetime Access',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: AppTheme.md),
                                  const Text(
                                    'One-time payment • No subscriptions',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ).animate().fadeIn(delay: 400.ms).scale(),

                      const SizedBox(height: AppTheme.xl),

                      // Price comparison
                      _buildPriceComparison(),

                      const SizedBox(height: AppTheme.xl),

                      // Benefits
                      _buildBenefits(),

                      const SizedBox(height: AppTheme.xl),

                      // CTA buttons
                      _buildActionButtons(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCountdownTimer() {
    return AnimatedBuilder(
      animation: _countdownController,
      builder: (context, child) {
        final remaining = 10 - (_countdownController.value * 10).toInt();
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.md,
            vertical: AppTheme.sm,
          ),
          decoration: BoxDecoration(
            color: AppTheme.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: AppTheme.error, width: 1),
          ),
          child: Text(
            '$remaining:00',
            style: const TextStyle(
              color: AppTheme.error,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        );
      },
    );
  }

  Widget _buildPriceComparison() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.lg),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        boxShadow: AppTheme.shadowMd,
      ),
      child: Column(
        children: [
          const Text(
            'Special Launch Pricing',
            style: AppTheme.h3,
          ),
          const SizedBox(height: AppTheme.md),
          
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      'Regular Price',
                      style: AppTheme.caption,
                    ),
                    const SizedBox(height: AppTheme.xs),
                    Text(
                      '\$199.99',
                      style: AppTheme.h3.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.md),
              Container(
                width: 1,
                height: 40,
                color: AppTheme.textSecondary.withOpacity(0.3),
              ),
              const SizedBox(width: AppTheme.md),
              Expanded(
                child: Column(
                  children: [
                    const Text(
                      'Your Price',
                      style: AppTheme.caption,
                    ),
                    const SizedBox(height: AppTheme.xs),
                    Text(
                      '\$99.99',
                      style: AppTheme.h2.copyWith(
                        color: AppTheme.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY();
  }

  Widget _buildBenefits() {
    final benefits = [
      'Unlimited exercise tracking',
      'Advanced analytics and insights',
      'Priority customer support',
      'All future features included',
      'No monthly subscriptions',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'What you get:',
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
    ).animate().fadeIn(delay: 800.ms).slideY();
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Claim offer button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _claimOffer,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              padding: const EdgeInsets.symmetric(vertical: AppTheme.lg),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Claim 50% Off - \$99.99',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ).animate().fadeIn(delay: 1000.ms).slideY(),

        const SizedBox(height: AppTheme.md),

        // Skip offer button
        TextButton(
          onPressed: _skipOffer,
          child: const Text(
            'No thanks, continue with free version',
            style: TextStyle(
              color: AppTheme.textSecondary,
              decoration: TextDecoration.underline,
            ),
          ),
        ).animate().fadeIn(delay: 1200.ms).slideY(),
      ],
    );
  }

  Future<void> _claimOffer() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Implement actual purchase logic
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Offer claimed successfully!'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.of(context).pushNamed('/onboarding/next');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _skipOffer() {
    Navigator.of(context).pushNamed('/onboarding/next');
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countdownController.dispose();
    super.dispose();
  }
}
