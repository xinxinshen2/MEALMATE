class WaterEntry {
  final String id;
  final String userId;
  final int amountMl;
  final DateTime loggedAt;
  final DateTime createdAt;

  const WaterEntry({
    required this.id,
    required this.userId,
    required this.amountMl,
    required this.loggedAt,
    required this.createdAt,
  });

  WaterEntry copyWith({
    String? id,
    String? userId,
    int? amountMl,
    DateTime? loggedAt,
    DateTime? createdAt,
  }) {
    return WaterEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      amountMl: amountMl ?? this.amountMl,
      loggedAt: loggedAt ?? this.loggedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'amount_ml': amountMl,
      'logged_at': loggedAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory WaterEntry.fromJson(Map<String, dynamic> json) {
    return WaterEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      amountMl: json['amount_ml'] as int,
      loggedAt: DateTime.parse(json['logged_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class WaterSummary {
  final int consumed;
  final int goal;
  final double percentComplete;
  final List<WaterEntry> entries;

  const WaterSummary({
    required this.consumed,
    required this.goal,
    required this.percentComplete,
    this.entries = const [],
  });

  int get remaining => (goal - consumed).clamp(0, goal);

  factory WaterSummary.empty(int goal) {
    return WaterSummary(
      consumed: 0,
      goal: goal,
      percentComplete: 0,
      entries: [],
    );
  }

  factory WaterSummary.fromEntries(List<WaterEntry> entries, int goal) {
    final consumed = entries.fold(0, (sum, entry) => sum + entry.amountMl);
    return WaterSummary(
      consumed: consumed,
      goal: goal,
      percentComplete: goal > 0 ? (consumed / goal * 100).clamp(0, 100) : 0,
      entries: entries,
    );
  }
}

