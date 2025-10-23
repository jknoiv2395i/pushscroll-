import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../../data/models/time_bank_transaction.dart';
import '../../data/models/exercise_session.dart';
import '../../core/constants/app_constants.dart';

class TimeBankProvider extends ChangeNotifier {
  int _currentBalance = 0;
  List<TimeBankTransaction> _transactions = [];
  bool _isLoading = false;
  
  // Exercise tracking
  int _totalRepsToday = 0;
  int _totalExerciseMinutes = 0;
  int _dailyEarned = 0;
  int _dailySpent = 0;

  int get currentBalance => _currentBalance;
  int get timeBalance => _currentBalance;
  List<TimeBankTransaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  int get totalRepsToday => _totalRepsToday;
  int get totalExerciseMinutes => _totalExerciseMinutes;
  int get dailyEarned => _dailyEarned;
  int get dailySpent => _dailySpent;
  int get totalEarned => getTotalEarned();
  int get totalSpent => getTotalSpent();

  TimeBankProvider() {
    _loadTimeBankData();
  }

  Future<void> _loadTimeBankData() async {
    try {
      _isLoading = true;
      notifyListeners();

      final prefs = await SharedPreferences.getInstance();
      _currentBalance = prefs.getInt(AppConstants.timeBalanceKey) ?? AppConstants.initialTimeBalance;
      
      // Load transactions from local storage
      final transactionsJson =
          prefs.getStringList('time_bank_transactions') ?? <String>[];
      _transactions = transactionsJson
          .map((jsonStr) => _transactionFromMap(jsonDecode(jsonStr)))
          .toList();
    } catch (e) {
      debugPrint('Error loading time bank data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> earnTime({
    required int minutes,
    required String source,
    required String description,
  }) async {
    try {
      final transaction = TimeBankTransaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'current_user', // TODO: Get from user provider
        type: TransactionType.earned,
        amount: minutes,
        source: source,
        description: description,
        timestamp: DateTime.now(),
      );

      _transactions.insert(0, transaction);
      _currentBalance += minutes;
      _dailyEarned += minutes;

      await _saveTimeBankData();
      notifyListeners();
    } catch (e) {
      debugPrint('Error earning time: $e');
    }
  }

  Future<void> earnTimeFromExercise({
    required ExerciseSession session,
    required int repsCompleted,
  }) async {
    final minutesEarned = repsCompleted * AppConstants.repToMinuteRatio;
    
    await earnTime(
      minutes: minutesEarned,
      source: session.exerciseType.name,
      description: 'Completed $repsCompleted ${session.exerciseType.name} reps',
    );

    // Update exercise tracking
    _totalRepsToday += repsCompleted;
    _totalExerciseMinutes += session.duration.inMinutes;
    
    await _saveTimeBankData();
    notifyListeners();
  }

  Future<void> spendTime({
    required int minutes,
    required String source,
    required String description,
  }) async {
    try {
      if (_currentBalance < minutes) {
        throw Exception('Insufficient time balance');
      }

      final transaction = TimeBankTransaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'current_user', // TODO: Get from user provider
        type: TransactionType.spent,
        amount: minutes,
        source: source,
        description: description,
        timestamp: DateTime.now(),
      );

      _transactions.insert(0, transaction);
      _currentBalance -= minutes;
      _dailySpent += minutes;

      await _saveTimeBankData();
      notifyListeners();
    } catch (e) {
      debugPrint('Error spending time: $e');
    }
  }

  Future<void> spendTimeOnApp({
    required String appName,
    required int minutes,
  }) async {
    await spendTime(
      minutes: minutes,
      source: appName,
      description: 'Used $appName for $minutes minutes',
    );
  }

  Future<void> addTime(int minutes) async {
    await earnTime(
      minutes: minutes,
      source: 'exercise',
      description: 'Exercise reward',
    );
  }

  Future<void> _saveTimeBankData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(AppConstants.timeBalanceKey, _currentBalance);
      
      // Save transactions to local storage
      final transactionsJson = _transactions
          .map((transaction) => jsonEncode(_transactionToMap(transaction)))
          .toList();
      await prefs.setStringList('time_bank_transactions', transactionsJson);
    } catch (e) {
      debugPrint('Error saving time bank data: $e');
    }
  }

  bool canSpendTime(int minutes) {
    return _currentBalance >= minutes;
  }

  bool isLowBalance() {
    return _currentBalance <= AppConstants.lowBalanceThreshold;
  }

  List<TimeBankTransaction> getTransactionsByType(TransactionType type) {
    return _transactions.where((transaction) => transaction.type == type).toList();
  }

  List<TimeBankTransaction> getTransactionsBySource(String source) {
    return _transactions.where((transaction) => transaction.source == source).toList();
  }

  int getTotalEarned() {
    return _transactions
        .where((transaction) => transaction.type == TransactionType.earned)
        .fold(0, (sum, transaction) => sum + transaction.amount);
  }

  int getTotalSpent() {
    return _transactions
        .where((transaction) => transaction.type == TransactionType.spent)
        .fold(0, (sum, transaction) => sum + transaction.amount);
  }

  int getTodayEarned() {
    final today = DateTime.now();
    return _transactions
        .where((transaction) => 
            transaction.type == TransactionType.earned &&
            transaction.timestamp.year == today.year &&
            transaction.timestamp.month == today.month &&
            transaction.timestamp.day == today.day)
        .fold(0, (sum, transaction) => sum + transaction.amount);
  }

  int getTodaySpent() {
    final today = DateTime.now();
    return _transactions
        .where((transaction) => 
            transaction.type == TransactionType.spent &&
            transaction.timestamp.year == today.year &&
            transaction.timestamp.month == today.month &&
            transaction.timestamp.day == today.day)
        .fold(0, (sum, transaction) => sum + transaction.amount);
  }
}

// Local lightweight serialization to avoid build_runner
Map<String, dynamic> _transactionToMap(TimeBankTransaction t) {
  return {
    'id': t.id,
    'userId': t.userId,
    'type': t.type.name,
    'amount': t.amount,
    'source': t.source,
    'description': t.description,
    'timestamp': t.timestamp.toIso8601String(),
  };
}

TimeBankTransaction _transactionFromMap(Map<String, dynamic> map) {
  return TimeBankTransaction(
    id: map['id'] as String,
    userId: map['userId'] as String,
    type: (map['type'] as String) == 'earned'
        ? TransactionType.earned
        : TransactionType.spent,
    amount: map['amount'] as int,
    source: map['source'] as String,
    description: map['description'] as String,
    timestamp: DateTime.parse(map['timestamp'] as String),
  );
}
