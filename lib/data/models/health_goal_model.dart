enum DietType {
  none,
  vegetarian,
  vegan,
  keto,
  paleo,
  lowCarb,
  mediterranean,
}

class HealthGoal {
  final String id;
  final String userId;
  final double? targetWeightKg;
  final int dailyCalorieGoal;
  final int dailyWaterGoalMl;
  final int? proteinGoalG;
  final int? carbsGoalG;
  final int? fatGoalG;
  final DietType dietType;
  final List<String> allergies;
  final DateTime createdAt;
  final DateTime updatedAt;

  const HealthGoal({
    required this.id,
    required this.userId,
    this.targetWeightKg,
    this.dailyCalorieGoal = 2000,
    this.dailyWaterGoalMl = 2500,
    this.proteinGoalG,
    this.carbsGoalG,
    this.fatGoalG,
    this.dietType = DietType.none,
    this.allergies = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  HealthGoal copyWith({
    String? id,
    String? userId,
    double? targetWeightKg,
    int? dailyCalorieGoal,
    int? dailyWaterGoalMl,
    int? proteinGoalG,
    int? carbsGoalG,
    int? fatGoalG,
    DietType? dietType,
    List<String>? allergies,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HealthGoal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      dailyWaterGoalMl: dailyWaterGoalMl ?? this.dailyWaterGoalMl,
      proteinGoalG: proteinGoalG ?? this.proteinGoalG,
      carbsGoalG: carbsGoalG ?? this.carbsGoalG,
      fatGoalG: fatGoalG ?? this.fatGoalG,
      dietType: dietType ?? this.dietType,
      allergies: allergies ?? this.allergies,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'target_weight_kg': targetWeightKg,
      'daily_calorie_goal': dailyCalorieGoal,
      'daily_water_goal_ml': dailyWaterGoalMl,
      'protein_goal_g': proteinGoalG,
      'carbs_goal_g': carbsGoalG,
      'fat_goal_g': fatGoalG,
      'diet_type': dietType.name,
      'allergies': allergies,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory HealthGoal.fromJson(Map<String, dynamic> json) {
    return HealthGoal(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      targetWeightKg: (json['target_weight_kg'] as num?)?.toDouble(),
      dailyCalorieGoal: json['daily_calorie_goal'] as int? ?? 2000,
      dailyWaterGoalMl: json['daily_water_goal_ml'] as int? ?? 2500,
      proteinGoalG: json['protein_goal_g'] as int?,
      carbsGoalG: json['carbs_goal_g'] as int?,
      fatGoalG: json['fat_goal_g'] as int?,
      dietType: DietType.values.firstWhere(
        (e) => e.name == json['diet_type'],
        orElse: () => DietType.none,
      ),
      allergies: (json['allergies'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  // Factory for creating default goals
  factory HealthGoal.defaultGoals(String userId) {
    final now = DateTime.now();
    return HealthGoal(
      id: '',
      userId: userId,
      dailyCalorieGoal: 2000,
      dailyWaterGoalMl: 2500,
      proteinGoalG: 50,
      carbsGoalG: 250,
      fatGoalG: 65,
      createdAt: now,
      updatedAt: now,
    );
  }
}

