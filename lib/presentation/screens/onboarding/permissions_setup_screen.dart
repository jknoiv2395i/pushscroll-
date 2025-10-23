import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class PermissionsSetupScreen extends StatefulWidget {
  const PermissionsSetupScreen({super.key});

  @override
  State<PermissionsSetupScreen> createState() => _PermissionsSetupScreenState();
}

class _PermissionsSetupScreenState extends State<PermissionsSetupScreen> {
  final Map<Permission, PermissionStatus> _permissions = {};
  bool _isLoading = false;

  final List<Map<String, dynamic>> _requiredPermissions = [
    {
      'permission': Permission.camera,
      'title': 'Camera Access',
      'description': 'Required for exercise detection and form analysis',
      'icon': Icons.camera_alt,
      'isRequired': true,
    },
    {
      'permission': Permission.notification,
      'title': 'Notifications',
      'description': 'Send reminders and achievement notifications',
      'icon': Icons.notifications,
      'isRequired': true,
    },
    {
      'permission': Permission.systemAlertWindow,
      'title': 'Display Over Other Apps',
      'description': 'Show app blocking overlays when needed',
      'icon': Icons.picture_in_picture,
      'isRequired': true,
    },
    {
      'permission': Permission.accessibilityService,
      'title': 'Accessibility Service',
      'description': 'Monitor and block distracting apps',
      'icon': Icons.accessibility,
      'isRequired': true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    setState(() {
      _isLoading = true;
    });

    for (final permData in _requiredPermissions) {
      final permission = permData['permission'] as Permission;
      final status = await permission.status;
      _permissions[permission] = status;
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _requestPermission(Permission permission) async {
    final status = await permission.request();
    setState(() {
      _permissions[permission] = status;
    });
  }

  bool get _allPermissionsGranted {
    return _permissions.values.every((status) => status.isGranted);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        children: [
          // Header
          const Text(
            'Permissions Setup',
            style: AppTheme.h1,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: AppTheme.sm),

          const Text(
            'Pushscroll needs these permissions to help you manage your screen time effectively.',
            style: AppTheme.body,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 400.ms),

          const SizedBox(height: AppTheme.xl),

          // Permissions list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _requiredPermissions.length,
                    itemBuilder: (context, index) {
                      final permData = _requiredPermissions[index];
                      final permission = permData['permission'] as Permission;
                      final status = _permissions[permission] ?? PermissionStatus.denied;
                      
                      return _buildPermissionCard(
                        title: permData['title'] as String,
                        description: permData['description'] as String,
                        icon: permData['icon'] as IconData,
                        isRequired: permData['isRequired'] as bool,
                        status: status,
                        onTap: () => _requestPermission(permission),
                      );
                    },
                  ),
          ),

          const SizedBox(height: AppTheme.lg),

          // Continue button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _allPermissionsGranted ? _continue : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
              ),
              child: Text(
                _allPermissionsGranted ? 'Continue' : 'Grant Permissions First',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ).animate().fadeIn(delay: 600.ms).slideY(),
        ],
      ),
    );
  }

  Widget _buildPermissionCard({
    required String title,
    required String description,
    required IconData icon,
    required bool isRequired,
    required PermissionStatus status,
    required VoidCallback onTap,
  }) {
    final isGranted = status.isGranted;
    final isDenied = status.isDenied;
    final isPermanentlyDenied = status.isPermanentlyDenied;

    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.md),
      padding: const EdgeInsets.all(AppTheme.md),
      decoration: BoxDecoration(
        color: isGranted 
            ? AppTheme.success.withOpacity(0.1)
            : isPermanentlyDenied
                ? AppTheme.error.withOpacity(0.1)
                : AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: isGranted 
              ? AppTheme.success
              : isPermanentlyDenied
                  ? AppTheme.error
                  : AppTheme.textSecondary.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: AppTheme.shadowSm,
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: isGranted 
                  ? AppTheme.success.withOpacity(0.2)
                  : AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            ),
            child: Icon(
              icon,
              color: isGranted ? AppTheme.success : AppTheme.primary,
              size: 24,
            ),
          ),

          const SizedBox(width: AppTheme.md),

          // Content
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
                    if (isRequired) ...[
                      const SizedBox(width: AppTheme.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.sm,
                          vertical: AppTheme.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        ),
                        child: const Text(
                          'Required',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppTheme.xs),
                Text(
                  description,
                  style: AppTheme.caption,
                ),
                const SizedBox(height: AppTheme.sm),
                Text(
                  _getStatusText(status),
                  style: AppTheme.caption.copyWith(
                    color: isGranted 
                        ? AppTheme.success
                        : isPermanentlyDenied
                            ? AppTheme.error
                            : AppTheme.warning,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Action button
          if (!isGranted)
            ElevatedButton(
              onPressed: isPermanentlyDenied ? _openSettings : onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: isPermanentlyDenied ? AppTheme.error : AppTheme.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTheme.md,
                  vertical: AppTheme.sm,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
              ),
              child: Text(
                isPermanentlyDenied ? 'Settings' : 'Grant',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          else
            const Icon(
              Icons.check_circle,
              color: AppTheme.success,
              size: 24,
            ),
        ],
      ),
    ).animate().fadeIn(delay: (200 + index * 100).ms).slideX();
  }

  String _getStatusText(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return 'Granted';
      case PermissionStatus.denied:
        return 'Not granted';
      case PermissionStatus.permanentlyDenied:
        return 'Permanently denied';
      case PermissionStatus.restricted:
        return 'Restricted';
      case PermissionStatus.limited:
        return 'Limited access';
      case PermissionStatus.provisional:
        return 'Provisional';
    }
  }

  void _openSettings() {
    openAppSettings();
  }

  void _continue() {
    // Navigate to next screen
    Navigator.of(context).pushNamed('/onboarding/next');
  }
}
