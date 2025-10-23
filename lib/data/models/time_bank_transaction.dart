enum TransactionType {
  earned,
  spent,
}

class TimeBankTransaction {
  final String id;
  final String userId;
  final TransactionType type;
  final int amount; // in minutes
  final String source; // e.g., 'pushups', 'instagram', 'youtube'
  final String description;
  final DateTime timestamp;

  const TimeBankTransaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.source,
    required this.description,
    required this.timestamp,
  });

  // JSON serialization methods removed for preview

  TimeBankTransaction copyWith({
    String? id,
    String? userId,
    TransactionType? type,
    int? amount,
    String? source,
    String? description,
    DateTime? timestamp,
  }) {
    return TimeBankTransaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      source: source ?? this.source,
      description: description ?? this.description,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  bool get isEarned => type == TransactionType.earned;
  bool get isSpent => type == TransactionType.spent;
}
