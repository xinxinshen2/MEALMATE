import 'package:mealmate/data/models/food_model.dart';
import 'package:mealmate/data/models/water_entry_model.dart';

class DashboardSummary {
  final DateTime date;
  final CalorieSummary calories;
  final MacroSummary macros;
  final WaterSummary water;
  final List<MealSummary> meals;
  final StreakInfo streak;

  const DashboardSummary({
    required this.date,
    required this.calories,
    required this.macros,
    required this.water,
    required this.meals,
    required this.streak,
  });

  factory DashboardSummary.empty(DateTime date, int calorieGoal, int waterGoal) {
    return DashboardSummary(
      date: date,
      calories: CalorieSummary(
        consumed: 0,
        goal: calorieGoal,
        remaining: calorieGoal,
        percentComplete: 0,
      ),
      macros: const MacroSummary(
        protein: MacroValue(consumed: 0, goal: 50, unit: 'g'),
        carbs: MacroValue(consumed: 0, goal: 250, unit: 'g'),
        fat: MacroValue(consumed: 0, goal: 65, unit: 'g'),
      ),
      water: WaterSummary.empty(waterGoal),
      meals: MealType.values.map((type) => MealSummary(
        mealType: type,
        totalCalories: 0,
        itemCount: 0,
        entries: [],
      )).toList(),
      streak: const StreakInfo(currentDays: 0, longestDays: 0),
    );
  }

  factory DashboardSummary.fromData({
    required DateTime date,
    required List<FoodEntry> foodEntries,
    required List<WaterEntry> waterEntries,
    required int calorieGoal,
    required int waterGoal,
    required int proteinGoal,
    required int carbsGoal,
    required int fatGoal,
    required int currentStreak,
    required int longestStreak,
  }) {
    // Calculate calorie summary
    final totalCalories = foodEntries.fold(0, (sum, e) => sum + e.calories);
    final totalProtein = foodEntries.fold(0.0, (sum, e) => sum + e.proteinG);
    final totalCarbs = foodEntries.fold(0.0, (sum, e) => sum + e.carbsG);
    final totalFat = foodEntries.fold(0.0, (sum, e) => sum + e.fatG);

    // Group entries by meal type
    final mealGroups = <MealType, List<FoodEntry>>{};
    for (final type in MealType.values) {
      mealGroups[type] = foodEntries.where((e) => e.mealType == type).toList();
    }

    return DashboardSummary(
      date: date,
      calories: CalorieSummary(
        consumed: totalCalories,
        goal: calorieGoal,
        remaining: (calorieGoal - totalCalories).clamp(0, calorieGoal),
        percentComplete: calorieGoal > 0 
            ? (totalCalories / calorieGoal * 100).clamp(0, 100) 
            : 0,
      ),
      macros: MacroSummary(
        protein: MacroValue(consumed: totalProtein, goal: proteinGoal.toDouble(), unit: 'g'),
        carbs: MacroValue(consumed: totalCarbs, goal: carbsGoal.toDouble(), unit: 'g'),
        fat: MacroValue(consumed: totalFat, goal: fatGoal.toDouble(), unit: 'g'),
      ),
      water: WaterSummary.fromEntries(waterEntries, waterGoal),
      meals: MealType.values.map((type) {
        final entries = mealGroups[type] ?? [];
        return MealSummary(
          mealType: type,
          totalCalories: entries.fold(0, (sum, e) => sum + e.calories),
          itemCount: entries.length,
          entries: entries,
          loggedAt: entries.isNotEmpty ? entries.last.loggedAt : null,
        );
      }).toList(),
      streak: StreakInfo(currentDays: currentStreak, longestDays: longestStreak),
    );
  }
}

class CalorieSummary {
  final int consumed;
  final int goal;
  final int remaining;
  final double percentComplete;

  const CalorieSummary({
    required this.consumed,
    required this.goal,
    required this.remaining,
    required this.percentComplete,
  });
}

class MacroSummary {
  final MacroValue protein;
  final MacroValue carbs;
  final MacroValue fat;

  const MacroSummary({
    required this.protein,
    required this.carbs,
    required this.fat,
  });
}

class MacroValue {
  final double consumed;
  final double goal;
  final String unit;

  const MacroValue({
    required this.consumed,
    required this.goal,
    required this.unit,
  });

  double get percentComplete => goal > 0 ? (consumed / goal * 100).clamp(0, 100) : 0;
  double get remaining => (goal - consumed).clamp(0, goal);
}

class MealSummary {
  final MealType mealType;
  final int totalCalories;
  final int itemCount;
  final List<FoodEntry> entries;
  final DateTime? loggedAt;

  const MealSummary({
    required this.mealType,
    required this.totalCalories,
    required this.itemCount,
    this.entries = const [],
    this.loggedAt,
  });

  bool get hasEntries => itemCount > 0;
}

class StreakInfo {
  final int currentDays;
  final int longestDays;

  const StreakInfo({
    required this.currentDays,
    required this.longestDays,
  });
}

