import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/services/notification_service.dart';

class ReminderSetupScreen extends StatefulWidget {
  const ReminderSetupScreen({super.key});

  @override
  State<ReminderSetupScreen> createState() => _ReminderSetupScreenState();
}

class _ReminderSetupScreenState extends State<ReminderSetupScreen> {
  final List<Map<String, dynamic>> _reminderTimes = [];
  final NotificationService _notificationService = NotificationService();
  bool _isLoading = false;

  final List<Map<String, dynamic>> _suggestedTimes = [
    {
      'label': 'Morning',
      'time': '08:00',
      'description': 'Start your day with exercise',
      'icon': Icons.wb_sunny,
    },
    {
      'label': 'Lunch Break',
      'time': '12:00',
      'description': 'Quick workout during lunch',
      'icon': Icons.restaurant,
    },
    {
      'label': 'Afternoon',
      'time': '15:00',
      'description': 'Midday energy boost',
      'icon': Icons.wb_sunny_outlined,
    },
    {
      'label': 'Evening',
      'time': '18:00',
      'description': 'Wind down with exercise',
      'icon': Icons.nights_stay,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    await _notificationService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        children: [
          // Header
          const Text(
            'Set Your Reminders',
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: AppTheme.sm),

          const Text(
            'Choose when you\'d like to be reminded to exercise and earn screen time.',
            style: AppTheme.body,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: AppTheme.xl),

          // Suggested times
          const Text(
            'Suggested Times',
            style: AppTheme.h3,
          ).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: AppTheme.md),

          // Reminder options
          Expanded(
            child: ListView.builder(
              itemCount: _suggestedTimes.length,
              itemBuilder: (context, index) {
                final timeData = _suggestedTimes[index];
                final isSelected = _reminderTimes.any((reminder) => 
                    reminder['time'] == timeData['time']);
                
                return _buildReminderCard(
                  timeData: timeData,
                  isSelected: isSelected,
                  onTap: () => _toggleReminder(timeData),
                );
              },
            ),
          ),

          const SizedBox(height: AppTheme.lg),

          // Custom time button
          OutlinedButton.icon(
            onPressed: _addCustomTime,
            icon: const Icon(Icons.add),
            label: const Text('Add Custom Time'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.lg,
                vertical: AppTheme.md,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
            ),
          ).animate().fadeIn(delay: 800.ms).slideY(),

          const SizedBox(height: AppTheme.lg),

          // Continue button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _reminderTimes.isNotEmpty ? _saveReminders : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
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
                      'Save ${_reminderTimes.length} Reminder${_reminderTimes.length != 1 ? 's' : ''}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ).animate().fadeIn(delay: 1000.ms).slideY(),
        ],
      ),
    );
  }

  Widget _buildReminderCard({
    required Map<String, dynamic> timeData,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.md),
      child: Material(
        color: isSelected 
            ? AppTheme.primary.withOpacity(0.1)
            : AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              border: Border.all(
                color: isSelected 
                    ? AppTheme.primary 
                    : AppTheme.textSecondary.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? AppTheme.primary.withOpacity(0.2)
                        : AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  child: Icon(
                    timeData['icon'] as IconData,
                    color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                    size: 24,
                  ),
                ),

                const SizedBox(width: AppTheme.md),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timeData['label'] as String,
                        style: AppTheme.h4,
                      ),
                      const SizedBox(height: AppTheme.xs),
                      Text(
                        timeData['description'] as String,
                        style: AppTheme.caption,
                      ),
                    ],
                  ),
                ),

                // Time
                Text(
                  timeData['time'] as String,
                  style: AppTheme.h3.copyWith(
                    color: isSelected ? AppTheme.primary : AppTheme.textPrimary,
                  ),
                ),

                const SizedBox(width: AppTheme.md),

                // Selection indicator
                Icon(
                  isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (200 + _suggestedTimes.indexOf(timeData) * 100).ms).slideX();
  }

  void _toggleReminder(Map<String, dynamic> timeData) {
    setState(() {
      if (_reminderTimes.any((reminder) => reminder['time'] == timeData['time'])) {
        _reminderTimes.removeWhere((reminder) => reminder['time'] == timeData['time']);
      } else {
        _reminderTimes.add(timeData);
      }
    });
  }

  void _addCustomTime() {
    // TODO: Show time picker dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Custom Time'),
        content: const Text('Custom time picker coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveReminders() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Schedule notifications for each reminder time
      for (final reminder in _reminderTimes) {
        final time = reminder['time'] as String;
        final timeParts = time.split(':');
        final hour = int.parse(timeParts[0]);
        final minute = int.parse(timeParts[1]);
        
        final scheduledTime = DateTime.now().copyWith(
          hour: hour,
          minute: minute,
          second: 0,
          millisecond: 0,
        );
        
        // If the time has already passed today, schedule for tomorrow
        if (scheduledTime.isBefore(DateTime.now())) {
          scheduledTime.add(const Duration(days: 1));
        }
        
        await _notificationService.scheduleExerciseReminder(
          scheduledTime: scheduledTime,
          message: 'Time to exercise and earn screen time!',
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_reminderTimes.length} reminders saved!'),
            backgroundColor: AppTheme.success,
          ),
        );
        
        // Navigate to next screen
        Navigator.of(context).pushNamed('/onboarding/next');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving reminders: $e'),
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
}
