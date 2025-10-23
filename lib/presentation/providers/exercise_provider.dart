import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../../data/models/exercise_session.dart';
import '../../core/constants/app_constants.dart';

class ExerciseProvider extends ChangeNotifier {
  List<ExerciseSession> _exerciseHistory = [];
  ExerciseSession? _currentSession;
  bool _isLoading = false;
  bool _isExerciseActive = false;

  List<ExerciseSession> get exerciseHistory => _exerciseHistory;
  ExerciseSession? get currentSession => _currentSession;
  bool get isLoading => _isLoading;
  bool get isExerciseActive => _isExerciseActive;

  ExerciseProvider() {
    _loadExerciseHistory();
  }

  Future<void> _loadExerciseHistory() async {
    try {
      _isLoading = true;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getStringList('exercise_history') ?? <String>[];
      _exerciseHistory = historyJson
          .map((jsonStr) => _sessionFromMap(jsonDecode(jsonStr)))
          .toList();
    } catch (e) {
      debugPrint('Error loading exercise history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startNewSession(String exerciseType) async {
    // Convert string to ExerciseType enum
    ExerciseType type;
    switch (exerciseType.toLowerCase()) {
      case 'pushups':
        type = ExerciseType.pushups;
        break;
      case 'squats':
        type = ExerciseType.squats;
        break;
      case 'planks':
        type = ExerciseType.planks;
        break;
      case 'burpees':
        type = ExerciseType.burpees;
        break;
      case 'jumping_jacks':
        type = ExerciseType.jumpingJacks;
        break;
      default:
        type = ExerciseType.pushups;
    }
    await startExercise(type);
  }

  Future<void> startExercise(ExerciseType exerciseType) async {
    try {
      _currentSession = ExerciseSession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'current_user', // TODO: Get from user provider
        exerciseType: exerciseType,
        startTime: DateTime.now(),
        endTime: DateTime.now(), // Will be updated when exercise ends
        repsCompleted: 0,
        minutesEarned: 0,
        averageFormScore: 0.0,
        repsData: [],
        createdAt: DateTime.now(),
      );

      _isExerciseActive = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error starting exercise: $e');
    }
  }

  Future<void> addRep({
    required double formScore,
    required Map<String, double> keyAngles,
    required String feedback,
  }) async {
    if (_currentSession == null) return;

    try {
      final repData = RepData(
        repNumber: _currentSession!.repsData.length + 1,
        timestamp: DateTime.now(),
        formScore: formScore,
        keyAngles: keyAngles,
        feedback: feedback,
      );

      final updatedRepsData = [..._currentSession!.repsData, repData];
      final totalFormScore = updatedRepsData.fold(0.0, (sum, rep) => sum + rep.formScore);
      final averageFormScore = totalFormScore / updatedRepsData.length;

      _currentSession = _currentSession!.copyWith(
        repsCompleted: updatedRepsData.length,
        minutesEarned: updatedRepsData.length * AppConstants.repToMinuteRatio,
        averageFormScore: averageFormScore,
        repsData: updatedRepsData,
      );

      notifyListeners();
    } catch (e) {
      debugPrint('Error adding rep: $e');
    }
  }

  Future<void> completeSession(int reps, Duration duration) async {
    if (_currentSession == null) return;

    try {
      _currentSession = _currentSession!.copyWith(
        endTime: DateTime.now(),
        repsCompleted: reps,
        minutesEarned: reps * AppConstants.repToMinuteRatio,
      );

      _exerciseHistory.insert(0, _currentSession!);
      await _saveExerciseHistory();

      _isExerciseActive = false;
      _currentSession = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error completing session: $e');
    }
  }

  Future<void> endExercise() async {
    if (_currentSession == null) return;

    try {
      _currentSession = _currentSession!.copyWith(
        endTime: DateTime.now(),
      );

      _exerciseHistory.insert(0, _currentSession!);
      await _saveExerciseHistory();

      _isExerciseActive = false;
      _currentSession = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error ending exercise: $e');
    }
  }

  Future<void> pauseExercise() async {
    _isExerciseActive = false;
    notifyListeners();
  }

  Future<void> resumeExercise() async {
    _isExerciseActive = true;
    notifyListeners();
  }

  Future<void> _saveExerciseHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = _exerciseHistory
          .map((session) => jsonEncode(_sessionToMap(session)))
          .toList();
      await prefs.setStringList('exercise_history', historyJson);
    } catch (e) {
      debugPrint('Error saving exercise history: $e');
    }
  }

  List<ExerciseSession> getTodaySessions() {
    final today = DateTime.now();
    return _exerciseHistory.where((session) =>
        session.startTime.year == today.year &&
        session.startTime.month == today.month &&
        session.startTime.day == today.day).toList();
  }

  List<ExerciseSession> getSessionsByType(ExerciseType type) {
    return _exerciseHistory.where((session) => session.exerciseType == type).toList();
  }

  int getTotalRepsToday() {
    return getTodaySessions().fold(0, (sum, session) => sum + session.repsCompleted);
  }

  int getTotalMinutesEarnedToday() {
    return getTodaySessions().fold(0, (sum, session) => sum + session.minutesEarned);
  }

  int getTotalRepsByType(ExerciseType type) {
    return getSessionsByType(type).fold(0, (sum, session) => sum + session.repsCompleted);
  }

  double getAverageFormScore() {
    if (_exerciseHistory.isEmpty) return 0.0;
    
    final totalScore = _exerciseHistory.fold(0.0, (sum, session) => sum + session.averageFormScore);
    return totalScore / _exerciseHistory.length;
  }

  int getCurrentStreak() {
    if (_exerciseHistory.isEmpty) return 0;

    final sortedSessions = List<ExerciseSession>.from(_exerciseHistory)
      ..sort((a, b) => b.startTime.compareTo(a.startTime));

    int streak = 0;
    DateTime currentDate = DateTime.now();
    
    for (final session in sortedSessions) {
      final sessionDate = DateTime(session.startTime.year, session.startTime.month, session.startTime.day);
      final checkDate = DateTime(currentDate.year, currentDate.month, currentDate.day);
      
      if (sessionDate.isAtSameMomentAs(checkDate)) {
        streak++;
        currentDate = currentDate.subtract(const Duration(days: 1));
      } else if (sessionDate.isBefore(checkDate)) {
        break;
      }
    }

    return streak;
  }
}

// Local lightweight serialization
Map<String, dynamic> _sessionToMap(ExerciseSession s) {
  return {
    'id': s.id,
    'userId': s.userId,
    'exerciseType': s.exerciseType.name,
    'startTime': s.startTime.toIso8601String(),
    'endTime': s.endTime.toIso8601String(),
    'repsCompleted': s.repsCompleted,
    'minutesEarned': s.minutesEarned,
    'averageFormScore': s.averageFormScore,
    'repsData': s.repsData.map((r) => _repToMap(r)).toList(),
    'videoPath': s.videoPath,
    'createdAt': s.createdAt.toIso8601String(),
  };
}

ExerciseSession _sessionFromMap(Map<String, dynamic> map) {
  ExerciseType type;
  switch (map['exerciseType'] as String) {
    case 'pushups':
      type = ExerciseType.pushups;
      break;
    case 'squats':
      type = ExerciseType.squats;
      break;
    case 'planks':
      type = ExerciseType.planks;
      break;
    case 'burpees':
      type = ExerciseType.burpees;
      break;
    case 'jumpingJacks':
      type = ExerciseType.jumpingJacks;
      break;
    default:
      type = ExerciseType.pushups;
  }

  return ExerciseSession(
    id: map['id'] as String,
    userId: map['userId'] as String,
    exerciseType: type,
    startTime: DateTime.parse(map['startTime'] as String),
    endTime: DateTime.parse(map['endTime'] as String),
    repsCompleted: map['repsCompleted'] as int,
    minutesEarned: map['minutesEarned'] as int,
    averageFormScore: (map['averageFormScore'] as num).toDouble(),
    repsData: (map['repsData'] as List<dynamic>)
        .map((r) => _repFromMap(r as Map<String, dynamic>))
        .toList(),
    videoPath: map['videoPath'] as String?,
    createdAt: DateTime.parse(map['createdAt'] as String),
  );
}

Map<String, dynamic> _repToMap(RepData r) {
  return {
    'repNumber': r.repNumber,
    'timestamp': r.timestamp.toIso8601String(),
    'formScore': r.formScore,
    'keyAngles': r.keyAngles,
    'feedback': r.feedback,
  };
}

RepData _repFromMap(Map<String, dynamic> map) {
  return RepData(
    repNumber: map['repNumber'] as int,
    timestamp: DateTime.parse(map['timestamp'] as String),
    formScore: (map['formScore'] as num).toDouble(),
    keyAngles: Map<String, double>.from(
      (map['keyAngles'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
    ),
    feedback: map['feedback'] as String,
  );
}
