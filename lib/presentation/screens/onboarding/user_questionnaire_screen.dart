import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';

class UserQuestionnaireScreen extends StatefulWidget {
  const UserQuestionnaireScreen({super.key});

  @override
  State<UserQuestionnaireScreen> createState() => _UserQuestionnaireScreenState();
}

class _UserQuestionnaireScreenState extends State<UserQuestionnaireScreen> {
  int _currentQuestion = 0;
  final Map<int, dynamic> _answers = {};

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'How many hours do you spend on your phone daily?',
      'type': 'single_choice',
      'options': [
        {'text': 'Less than 2 hours', 'value': 'low'},
        {'text': '2-4 hours', 'value': 'medium'},
        {'text': '4-6 hours', 'value': 'high'},
        {'text': 'More than 6 hours', 'value': 'very_high'},
      ],
    },
    {
      'question': 'Which apps do you find most distracting?',
      'type': 'multiple_choice',
      'options': [
        {'text': 'Social Media (Instagram, TikTok)', 'value': 'social'},
        {'text': 'Games', 'value': 'games'},
        {'text': 'Video Streaming (YouTube, Netflix)', 'value': 'video'},
        {'text': 'News & Browsing', 'value': 'news'},
        {'text': 'Messaging Apps', 'value': 'messaging'},
      ],
    },
    {
      'question': 'How often do you exercise?',
      'type': 'single_choice',
      'options': [
        {'text': 'Daily', 'value': 'daily'},
        {'text': '3-4 times a week', 'value': 'regular'},
        {'text': '1-2 times a week', 'value': 'occasional'},
        {'text': 'Rarely or never', 'value': 'rarely'},
      ],
    },
    {
      'question': 'What motivates you to exercise?',
      'type': 'multiple_choice',
      'options': [
        {'text': 'Health and fitness', 'value': 'health'},
        {'text': 'Weight management', 'value': 'weight'},
        {'text': 'Stress relief', 'value': 'stress'},
        {'text': 'Social activities', 'value': 'social'},
        {'text': 'Personal achievement', 'value': 'achievement'},
      ],
    },
    {
      'question': 'How would you rate your current fitness level?',
      'type': 'single_choice',
      'options': [
        {'text': 'Beginner', 'value': 'beginner'},
        {'text': 'Intermediate', 'value': 'intermediate'},
        {'text': 'Advanced', 'value': 'advanced'},
        {'text': 'Athlete', 'value': 'athlete'},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    final currentQuestionData = _questions[_currentQuestion];
    final isLastQuestion = _currentQuestion == _questions.length - 1;

    return Padding(
      padding: const EdgeInsets.all(AppTheme.lg),
      child: Column(
        children: [
          // Progress indicator
          _buildProgressIndicator(),

          const SizedBox(height: AppTheme.xl),

          // Question
          Text(
            currentQuestionData['question'] as String,
            style: AppTheme.h2,
            textAlign: TextAlign.center,
          ).animate().fadeIn(delay: 200.ms),

          const SizedBox(height: AppTheme.xl),

          // Options
          Expanded(
            child: _buildQuestionOptions(currentQuestionData),
          ),

          const SizedBox(height: AppTheme.lg),

          // Navigation buttons
          Row(
            children: [
              if (_currentQuestion > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: _previousQuestion,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      ),
                    ),
                    child: const Text('Previous'),
                  ),
                ),
              
              if (_currentQuestion > 0) const SizedBox(width: AppTheme.md),
              
              Expanded(
                child: ElevatedButton(
                  onPressed: _canProceed ? _nextQuestion : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: AppTheme.md),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                  ),
                  child: Text(
                    isLastQuestion ? 'Complete' : 'Next',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 400.ms).slideY(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question ${_currentQuestion + 1} of ${_questions.length}',
              style: AppTheme.caption,
            ),
            Text(
              '${((_currentQuestion + 1) / _questions.length * 100).toInt()}%',
              style: AppTheme.caption,
            ),
          ],
        ),
        const SizedBox(height: AppTheme.sm),
        LinearProgressIndicator(
          value: (_currentQuestion + 1) / _questions.length,
          backgroundColor: AppTheme.textSecondary.withOpacity(0.1),
          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
        ),
      ],
    ).animate().fadeIn(delay: 100.ms).slideY();
  }

  Widget _buildQuestionOptions(Map<String, dynamic> questionData) {
    final type = questionData['type'] as String;
    final options = questionData['options'] as List<Map<String, dynamic>>;

    if (type == 'single_choice') {
      return _buildSingleChoiceOptions(options);
    } else {
      return _buildMultipleChoiceOptions(options);
    }
  }

  Widget _buildSingleChoiceOptions(List<Map<String, dynamic>> options) {
    return Column(
      children: options.map((option) {
        final value = option['value'] as String;
        final isSelected = _answers[_currentQuestion] == value;
        
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: AppTheme.md),
          child: ElevatedButton(
            onPressed: () => _selectSingleChoice(value),
            style: ElevatedButton.styleFrom(
              backgroundColor: isSelected 
                  ? AppTheme.primary 
                  : AppTheme.cardBackground,
              foregroundColor: isSelected 
                  ? Colors.white 
                  : AppTheme.textPrimary,
              padding: const EdgeInsets.all(AppTheme.md),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                side: BorderSide(
                  color: isSelected 
                      ? AppTheme.primary 
                      : AppTheme.textSecondary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              elevation: isSelected ? 4 : 0,
            ),
            child: Text(
              option['text'] as String,
              style: AppTheme.body,
              textAlign: TextAlign.center,
            ),
          ),
        ).animate().fadeIn(delay: (200 + options.indexOf(option) * 100).ms).slideX();
      }).toList(),
    );
  }

  Widget _buildMultipleChoiceOptions(List<Map<String, dynamic>> options) {
    return Column(
      children: options.map((option) {
        final value = option['value'] as String;
        final isSelected = (_answers[_currentQuestion] as List<dynamic>?)?.contains(value) ?? false;
        
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: AppTheme.md),
          child: ElevatedButton(
            onPressed: () => _selectMultipleChoice(value),
            style: ElevatedButton.styleFrom(
              backgroundColor: isSelected 
                  ? AppTheme.primary 
                  : AppTheme.cardBackground,
              foregroundColor: isSelected 
                  ? Colors.white 
                  : AppTheme.textPrimary,
              padding: const EdgeInsets.all(AppTheme.md),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                side: BorderSide(
                  color: isSelected 
                      ? AppTheme.primary 
                      : AppTheme.textSecondary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              elevation: isSelected ? 4 : 0,
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                ),
                const SizedBox(width: AppTheme.md),
                Expanded(
                  child: Text(
                    option['text'] as String,
                    style: AppTheme.body,
                  ),
                ),
              ],
            ),
          ),
        ).animate().fadeIn(delay: (200 + options.indexOf(option) * 100).ms).slideX();
      }).toList(),
    );
  }

  void _selectSingleChoice(String value) {
    setState(() {
      _answers[_currentQuestion] = value;
    });
  }

  void _selectMultipleChoice(String value) {
    setState(() {
      final currentAnswers = (_answers[_currentQuestion] as List<dynamic>?) ?? [];
      if (currentAnswers.contains(value)) {
        currentAnswers.remove(value);
      } else {
        currentAnswers.add(value);
      }
      _answers[_currentQuestion] = currentAnswers;
    });
  }

  bool get _canProceed {
    final answer = _answers[_currentQuestion];
    if (answer == null) return false;
    
    if (answer is List) {
      return answer.isNotEmpty;
    }
    
    return answer.toString().isNotEmpty;
  }

  void _previousQuestion() {
    if (_currentQuestion > 0) {
      setState(() {
        _currentQuestion--;
      });
    }
  }

  void _nextQuestion() {
    if (_currentQuestion < _questions.length - 1) {
      setState(() {
        _currentQuestion++;
      });
    } else {
      _completeQuestionnaire();
    }
  }

  void _completeQuestionnaire() {
    // TODO: Save questionnaire results
    // TODO: Navigate to next screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Questionnaire completed!'),
        backgroundColor: AppTheme.success,
      ),
    );
  }
}
