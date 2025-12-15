class WeeklyReport {
  final String id;
  final String userId;
  final DateTime weekStartDate;
  final DateTime weekEndDate;
  final int totalCalories;
  final int avgDailyCalories;
  final int totalWaterMl;
  final int avgDailyWaterMl;
  final double avgProteinG;
  final double avgCarbsG;
  final double avgFatG;
  final int activeDays;
  final List<DailyBreakdown> dailyBreakdown;
  final AIAnalysis? aiAnalysis;
  final DateTime generatedAt;

  const WeeklyReport({
    required this.id,
    required this.userId,
    required this.weekStartDate,
    required this.weekEndDate,
    this.totalCalories = 0,
    this.avgDailyCalories = 0,
    this.totalWaterMl = 0,
    this.avgDailyWaterMl = 0,
    this.avgProteinG = 0,
    this.avgCarbsG = 0,
    this.avgFatG = 0,
    this.activeDays = 0,
    this.dailyBreakdown = const [],
    this.aiAnalysis,
    required this.generatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'week_start_date': weekStartDate.toIso8601String(),
      'week_end_date': weekEndDate.toIso8601String(),
      'total_calories': totalCalories,
      'avg_daily_calories': avgDailyCalories,
      'total_water_ml': totalWaterMl,
      'avg_daily_water_ml': avgDailyWaterMl,
      'avg_protein_g': avgProteinG,
      'avg_carbs_g': avgCarbsG,
      'avg_fat_g': avgFatG,
      'active_days': activeDays,
      'daily_breakdown': dailyBreakdown.map((e) => e.toJson()).toList(),
      'ai_analysis': aiAnalysis?.toJson(),
      'generated_at': generatedAt.toIso8601String(),
    };
  }

  factory WeeklyReport.fromJson(Map<String, dynamic> json) {
    return WeeklyReport(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      weekStartDate: DateTime.parse(json['week_start_date'] as String),
      weekEndDate: DateTime.parse(json['week_end_date'] as String),
      totalCalories: json['total_calories'] as int? ?? 0,
      avgDailyCalories: json['avg_daily_calories'] as int? ?? 0,
      totalWaterMl: json['total_water_ml'] as int? ?? 0,
      avgDailyWaterMl: json['avg_daily_water_ml'] as int? ?? 0,
      avgProteinG: (json['avg_protein_g'] as num?)?.toDouble() ?? 0,
      avgCarbsG: (json['avg_carbs_g'] as num?)?.toDouble() ?? 0,
      avgFatG: (json['avg_fat_g'] as num?)?.toDouble() ?? 0,
      activeDays: json['active_days'] as int? ?? 0,
      dailyBreakdown: (json['daily_breakdown'] as List<dynamic>?)
              ?.map((e) => DailyBreakdown.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      aiAnalysis: json['ai_analysis'] != null
          ? AIAnalysis.fromJson(json['ai_analysis'] as Map<String, dynamic>)
          : null,
      generatedAt: DateTime.parse(json['generated_at'] as String),
    );
  }
}

class DailyBreakdown {
  final DateTime date;
  final int calories;
  final int waterMl;
  final int mealsLogged;
  final double proteinG;
  final double carbsG;
  final double fatG;

  const DailyBreakdown({
    required this.date,
    this.calories = 0,
    this.waterMl = 0,
    this.mealsLogged = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'calories': calories,
      'water_ml': waterMl,
      'meals_logged': mealsLogged,
      'protein_g': proteinG,
      'carbs_g': carbsG,
      'fat_g': fatG,
    };
  }

  factory DailyBreakdown.fromJson(Map<String, dynamic> json) {
    return DailyBreakdown(
      date: DateTime.parse(json['date'] as String),
      calories: json['calories'] as int? ?? 0,
      waterMl: json['water_ml'] as int? ?? 0,
      mealsLogged: json['meals_logged'] as int? ?? 0,
      proteinG: (json['protein_g'] as num?)?.toDouble() ?? 0,
      carbsG: (json['carbs_g'] as num?)?.toDouble() ?? 0,
      fatG: (json['fat_g'] as num?)?.toDouble() ?? 0,
    );
  }
}

class AIAnalysis {
  final String id;
  final String reportId;
  final List<String> insights;
  final List<String> recommendations;
  final List<String> warnings;
  final Map<String, int> nutrientGaps;
  final int? healthScore;
  final DateTime generatedAt;

  const AIAnalysis({
    required this.id,
    required this.reportId,
    this.insights = const [],
    this.recommendations = const [],
    this.warnings = const [],
    this.nutrientGaps = const {},
    this.healthScore,
    required this.generatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'report_id': reportId,
      'insights': insights,
      'recommendations': recommendations,
      'warnings': warnings,
      'nutrient_gaps': nutrientGaps,
      'health_score': healthScore,
      'generated_at': generatedAt.toIso8601String(),
    };
  }

  factory AIAnalysis.fromJson(Map<String, dynamic> json) {
    return AIAnalysis(
      id: json['id'] as String,
      reportId: json['report_id'] as String,
      insights: (json['insights'] as List<dynamic>?)?.cast<String>() ?? [],
      recommendations:
          (json['recommendations'] as List<dynamic>?)?.cast<String>() ?? [],
      warnings: (json['warnings'] as List<dynamic>?)?.cast<String>() ?? [],
      nutrientGaps: (json['nutrient_gaps'] as Map<String, dynamic>?)
              ?.map((k, v) => MapEntry(k, v as int)) ??
          {},
      healthScore: json['health_score'] as int?,
      generatedAt: DateTime.parse(json['generated_at'] as String),
    );
  }
}

class GoalsComparison {
  final int calorieGoalMetDays;
  final int waterGoalMetDays;
  final int proteinGoalMetDays;
  final int totalDays;

  const GoalsComparison({
    required this.calorieGoalMetDays,
    required this.waterGoalMetDays,
    required this.proteinGoalMetDays,
    required this.totalDays,
  });

  double get calorieCompliancePercent =>
      totalDays > 0 ? calorieGoalMetDays / totalDays * 100 : 0;
  double get waterCompliancePercent =>
      totalDays > 0 ? waterGoalMetDays / totalDays * 100 : 0;
  double get proteinCompliancePercent =>
      totalDays > 0 ? proteinGoalMetDays / totalDays * 100 : 0;
}

