class BlockedApp {
  final String id;
  final String packageName;
  final String appName;
  final String? iconPath;
  final bool isBlocked;
  final DateTime addedAt;
  final int blockCount;
  final DateTime? lastBlockedAt;
  final Map<String, dynamic>? metadata;

  const BlockedApp({
    required this.id,
    required this.packageName,
    required this.appName,
    this.iconPath,
    required this.isBlocked,
    required this.addedAt,
    required this.blockCount,
    this.lastBlockedAt,
    this.metadata,
  });

  factory BlockedApp.fromJson(Map<String, dynamic> json) {
    return BlockedApp(
      id: json['id'] as String,
      packageName: json['packageName'] as String,
      appName: json['appName'] as String,
      iconPath: json['iconPath'] as String?,
      isBlocked: json['isBlocked'] as bool,
      addedAt: DateTime.parse(json['addedAt'] as String),
      blockCount: json['blockCount'] as int,
      lastBlockedAt: json['lastBlockedAt'] != null 
          ? DateTime.parse(json['lastBlockedAt'] as String)
          : null,
      metadata: json['metadata'] != null 
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'packageName': packageName,
      'appName': appName,
      'iconPath': iconPath,
      'isBlocked': isBlocked,
      'addedAt': addedAt.toIso8601String(),
      'blockCount': blockCount,
      'lastBlockedAt': lastBlockedAt?.toIso8601String(),
      'metadata': metadata,
    };
  }

  BlockedApp copyWith({
    String? id,
    String? packageName,
    String? appName,
    String? iconPath,
    bool? isBlocked,
    DateTime? addedAt,
    int? blockCount,
    DateTime? lastBlockedAt,
    Map<String, dynamic>? metadata,
  }) {
    return BlockedApp(
      id: id ?? this.id,
      packageName: packageName ?? this.packageName,
      appName: appName ?? this.appName,
      iconPath: iconPath ?? this.iconPath,
      isBlocked: isBlocked ?? this.isBlocked,
      addedAt: addedAt ?? this.addedAt,
      blockCount: blockCount ?? this.blockCount,
      lastBlockedAt: lastBlockedAt ?? this.lastBlockedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  // Helper methods
  String get displayName => appName;
  String get package => packageName;
  
  bool get hasIcon => iconPath != null && iconPath!.isNotEmpty;
  
  String get blockCountText {
    if (blockCount == 0) return 'Never blocked';
    if (blockCount == 1) return 'Blocked once';
    return 'Blocked $blockCount times';
  }
  
  String get addedDateText {
    final now = DateTime.now();
    final difference = now.difference(addedAt);
    
    if (difference.inDays > 0) {
      return 'Added ${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return 'Added ${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return 'Added ${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Added just now';
    }
  }
  
  bool get isRecentlyBlocked {
    if (lastBlockedAt == null) return false;
    final now = DateTime.now();
    final difference = now.difference(lastBlockedAt!);
    return difference.inMinutes < 5; // Blocked within last 5 minutes
  }
  
  bool get isFrequentlyBlocked => blockCount > 5;
  bool get isNewlyAdded {
    final now = DateTime.now();
    final difference = now.difference(addedAt);
    return difference.inHours < 24; // Added within last 24 hours
  }
}
