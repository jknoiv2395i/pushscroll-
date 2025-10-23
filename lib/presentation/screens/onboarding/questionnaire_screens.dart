import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class QuestionnaireAttemptsScreen extends StatelessWidget {
  const QuestionnaireAttemptsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Questionnaire Attempts Screen',
        style: AppTheme.h2,
      ),
    );
  }
}

class QuestionnaireFrequencyScreen extends StatelessWidget {
  const QuestionnaireFrequencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Questionnaire Frequency Screen',
        style: AppTheme.h2,
      ),
    );
  }
}
