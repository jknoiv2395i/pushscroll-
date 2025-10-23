import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class AppSelectionScreen extends StatefulWidget {
  const AppSelectionScreen({super.key});

  @override
  State<AppSelectionScreen> createState() => _AppSelectionScreenState();
}

class _AppSelectionScreenState extends State<AppSelectionScreen> {
  final Set<String> _selectedApps = {};

  final List<Map<String, dynamic>> _apps = [
    {
      'name': 'Free Fire MAX',
      'package': 'com.dts.freefiremax',
      'daily_average': '1h 32 min',
      'icon': Icons.games,
      'selected': false,
    },
    {
      'name': 'Instagram',
      'package': 'com.instagram.android',
      'daily_average': '1h 19 min',
      'icon': Icons.camera_alt,
      'selected': true,
    },
    {
      'name': 'YouTube',
      'package': 'com.google.android.youtube',
      'daily_average': '50 min',
      'icon': Icons.play_circle,
      'selected': false,
    },
    {
      'name': 'WhatsApp',
      'package': 'com.whatsapp',
      'daily_average': '9 min',
      'icon': Icons.chat,
      'selected': false,
    },
    {
      'name': 'Camera',
      'package': 'com.android.camera',
      'daily_average': '4 min',
      'icon': Icons.camera,
      'selected': false,
    },
    {
      'name': 'Browser',
      'package': 'com.android.browser',
      'daily_average': '4 min',
      'icon': Icons.web,
      'selected': false,
    },
    {
      'name': 'Sheets',
      'package': 'com.google.android.apps.docs.editors.sheets',
      'daily_average': '4 min',
      'icon': Icons.table_chart,
      'selected': false,
    },
    {
      'name': 'Google',
      'package': 'com.google.android.googlequicksearchbox',
      'daily_average': '3 min',
      'icon': Icons.search,
      'selected': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    // Initialize with pre-selected apps
    for (final app in _apps) {
      if (app['selected'] == true) {
        _selectedApps.add(app['package']);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        children: [
          // Header
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
                onPressed: () => Navigator.of(context).pop(),
              ),
              const Expanded(
                child: Text(
                  'Select Apps to Block',
                  style: AppTheme.h2,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),

          const SizedBox(height: AppTheme.lg),

          // Header badge
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.md,
              vertical: AppTheme.sm,
            ),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusCircle),
            ),
            child: Text(
              'Pushscroll is restricting ${_selectedApps.length} app${_selectedApps.length != 1 ? 's' : ''}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ).animate().fadeIn(delay: 200.ms).scale(),

          const SizedBox(height: AppTheme.lg),

          // Subtitle
          const Text(
            'Select your most distracting apps',
            style: AppTheme.h3,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: AppTheme.sm),

          const Text(
            'You can always change this later in the App\'s settings.',
            style: AppTheme.caption,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 600.ms),

          const SizedBox(height: AppTheme.xl),

          // Apps list
          Expanded(
            child: ListView.builder(
              itemCount: _apps.length,
              itemBuilder: (context, index) {
                final app = _apps[index];
                final isSelected = _selectedApps.contains(app['package']);
                
                return _buildAppCard(app, isSelected, index);
              },
            ),
          ),

          const SizedBox(height: AppTheme.lg),

          // Select apps button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedApps.isNotEmpty ? _selectApps : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              child: Text(
                'Select ${_selectedApps.length} App${_selectedApps.length != 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ).animate().fadeIn(delay: 800.ms).slideY(),
        ],
      ),
    );
  }

  Widget _buildAppCard(Map<String, dynamic> app, bool isSelected, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.md),
      padding: const EdgeInsets.all(AppTheme.md),
      decoration: BoxDecoration(
        color: isSelected ? AppTheme.primary.withOpacity(0.1) : AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isSelected ? AppTheme.primary : Colors.transparent,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          // App icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Icon(
              app['icon'] as IconData,
              color: AppTheme.primary,
              size: 24,
            ),
          ),

          const SizedBox(width: AppTheme.md),

          // App info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app['name'] as String,
                  style: AppTheme.h4,
                ),
                const SizedBox(height: AppTheme.xs),
                Text(
                  'Daily average: ${app['daily_average']}',
                  style: AppTheme.caption,
                ),
              ],
            ),
          ),

          // Selection checkbox
          GestureDetector(
            onTap: () => _toggleAppSelection(app['package']),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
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
          ),
        ],
      ),
    ).animate().fadeIn(delay: (200 + index * 100).ms).slideX();
  }

  void _toggleAppSelection(String package) {
    setState(() {
      if (_selectedApps.contains(package)) {
        _selectedApps.remove(package);
      } else {
        _selectedApps.add(package);
      }
    });
  }

  void _selectApps() {
    // TODO: Save selected apps to user profile
    // Navigate to next screen
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selected ${_selectedApps.length} apps to block'),
        backgroundColor: AppTheme.success,
      ),
    );
  }
}
