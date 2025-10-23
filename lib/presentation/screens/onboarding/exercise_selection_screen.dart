import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ExerciseSelectionScreen extends StatelessWidget {
  const ExerciseSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Exercise Selection Screen',
        style: AppTheme.h2,
      ),
    );
  }
}
