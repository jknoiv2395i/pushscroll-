import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class ExerciseIntroductionScrollScreen extends StatelessWidget {
  const ExerciseIntroductionScrollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Exercise Introduction Scroll Screen',
        style: AppTheme.h2,
      ),
    );
  }
}

class ExerciseIntroductionPushScreen extends StatelessWidget {
  const ExerciseIntroductionPushScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Exercise Introduction Push Screen',
        style: AppTheme.h2,
      ),
    );
  }
}
