import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/user_provider.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  String _selectedPlan = 'monthly';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 100,
                floating: false,
                pinned: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                flexibleSpace: FlexibleSpaceBar(
                  title: const Text(
                    'Subscription',
                    style: AppTheme.h3,
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.backgroundGradient,
                    ),
                  ),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.lg),
                  child: Column(
                    children: [
                      // Current subscription status
                      _buildCurrentStatus(),

                      const SizedBox(height: AppTheme.xl),

                      // Subscription plans
                      _buildSubscriptionPlans(),

                      const SizedBox(height: AppTheme.xl),

                      // Features comparison
                      _buildFeaturesComparison(),

                      const SizedBox(height: AppTheme.xl),

                      // Subscribe button
                      _buildSubscribeButton(),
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

  Widget _buildCurrentStatus() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final user = userProvider.user;
        final isSubscribed = user?.subscriptionStatus == SubscriptionStatus.active;
        
        return Container(
          padding: const EdgeInsets.all(AppTheme.lg),
          decoration: BoxDecoration(
            color: isSubscribed ? AppTheme.success.withOpacity(0.1) : AppTheme.warning.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            border: Border.all(
              color: isSubscribed ? AppTheme.success : AppTheme.warning,
              width: 2,
            ),
          ),
          child: Column(
            children: [
              Icon(
                isSubscribed ? Icons.check_circle : Icons.info,
                color: isSubscribed ? AppTheme.success : AppTheme.warning,
                size: 48,
              ),
              const SizedBox(height: AppTheme.md),
              Text(
                isSubscribed ? 'Premium Active' : 'Free Trial',
                style: AppTheme.h3.copyWith(
                  color: isSubscribed ? AppTheme.success : AppTheme.warning,
                ),
              ),
              const SizedBox(height: AppTheme.sm),
              Text(
                isSubscribed 
                  ? 'You have full access to all features'
                  : 'You have 7 days left in your free trial',
                style: AppTheme.body,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms).slideY();
      },
    );
  }

  Widget _buildSubscriptionPlans() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose Your Plan',
          style: AppTheme.h3,
        ),
        const SizedBox(height: AppTheme.md),
        
        // Monthly plan
        _buildPlanCard(
          title: 'Monthly',
          price: '\$9.99',
          period: 'per month',
          isSelected: _selectedPlan == 'monthly',
          onTap: () => setState(() => _selectedPlan = 'monthly'),
        ),

        const SizedBox(height: AppTheme.md),

        // Yearly plan
        _buildPlanCard(
          title: 'Yearly',
          price: '\$79.99',
          period: 'per year',
          savings: 'Save 33%',
          isSelected: _selectedPlan == 'yearly',
          onTap: () => setState(() => _selectedPlan = 'yearly'),
        ),

        const SizedBox(height: AppTheme.md),

        // Lifetime plan
        _buildPlanCard(
          title: 'Lifetime',
          price: '\$199.99',
          period: 'one-time',
          savings: 'Best Value',
          isSelected: _selectedPlan == 'lifetime',
          onTap: () => setState(() => _selectedPlan = 'lifetime'),
        ),
      ],
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String price,
    required String period,
    String? savings,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppTheme.lg),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primary.withOpacity(0.1) : AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.transparent,
            width: 2,
          ),
          boxShadow: isSelected ? AppTheme.shadowLg : AppTheme.shadowSm,
        ),
        child: Row(
          children: [
            // Selection indicator
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    )
                  : null,
            ),

            const SizedBox(width: AppTheme.md),

            // Plan details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: AppTheme.h4,
                      ),
                      if (savings != null) ...[
                        const SizedBox(width: AppTheme.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.sm,
                            vertical: AppTheme.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.success,
                            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                          ),
                          child: Text(
                            savings,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppTheme.xs),
                  Text(
                    period,
                    style: AppTheme.caption,
                  ),
                ],
              ),
            ),

            // Price
            Text(
              price,
              style: AppTheme.h3.copyWith(
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 400.ms).slideX();
  }

  Widget _buildFeaturesComparison() {
    final features = [
      {
        'name': 'Unlimited Exercise Tracking',
        'free': true,
        'premium': true,
      },
      {
        'name': 'Time Bank System',
        'free': true,
        'premium': true,
      },
      {
        'name': 'App Blocking',
        'free': false,
        'premium': true,
      },
      {
        'name': 'Advanced Analytics',
        'free': false,
        'premium': true,
      },
      {
        'name': 'Custom Reminders',
        'free': false,
        'premium': true,
      },
      {
        'name': 'Priority Support',
        'free': false,
        'premium': true,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Features Comparison',
          style: AppTheme.h3,
        ),
        const SizedBox(height: AppTheme.md),
        
        Container(
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            boxShadow: AppTheme.shadowMd,
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(AppTheme.md),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppTheme.radiusLg),
                    topRight: Radius.circular(AppTheme.radiusLg),
                  ),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Feature',
                        style: AppTheme.h4,
                      ),
                    ),
                    const SizedBox(width: AppTheme.md),
                    const Text(
                      'Free',
                      style: AppTheme.body,
                    ),
                    const SizedBox(width: AppTheme.lg),
                    const Text(
                      'Premium',
                      style: AppTheme.body,
                    ),
                  ],
                ),
              ),
              
              // Features list
              ...features.map((feature) => Container(
                padding: const EdgeInsets.all(AppTheme.md),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: AppTheme.textSecondary.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        feature['name'] as String,
                        style: AppTheme.body,
                      ),
                    ),
                    const SizedBox(width: AppTheme.md),
                    Icon(
                      feature['free'] as bool ? Icons.check : Icons.close,
                      color: feature['free'] as bool ? AppTheme.success : AppTheme.error,
                      size: 20,
                    ),
                    const SizedBox(width: AppTheme.lg),
                    Icon(
                      feature['premium'] as bool ? Icons.check : Icons.close,
                      color: feature['premium'] as bool ? AppTheme.success : AppTheme.error,
                      size: 20,
                    ),
                  ],
                ),
              )).toList(),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(delay: 600.ms).slideY();
  }

  Widget _buildSubscribeButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleSubscription,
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
            : Text(
                _selectedPlan == 'lifetime' ? 'Purchase Lifetime' : 'Subscribe',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    ).animate().fadeIn(delay: 800.ms).slideY();
  }

  Future<void> _handleSubscription() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Implement actual subscription logic
      await Future.delayed(const Duration(seconds: 2)); // Simulate API call
      
      // Update user subscription status
      final userProvider = context.read<UserProvider>();
      await userProvider.updateSubscriptionStatus(
        SubscriptionStatus.active,
        _selectedPlan,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Subscription activated successfully!'),
            backgroundColor: AppTheme.success,
          ),
        );
        Navigator.of(context).pop();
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
}
