import 'package:mealmate/data/models/weekly_report_model.dart';
import 'package:mealmate/data/models/food_model.dart';
import 'package:mealmate/data/models/water_entry_model.dart';
import 'package:mealmate/data/repositories/food_repository.dart';
import 'package:mealmate/data/repositories/water_repository.dart';

class WeeklyReportRepository {
  final FoodRepository _foodRepo = FoodRepository();
  final WaterRepository _waterRepo = WaterRepository();

  // Get weekly report data for a specific week
  // Optimized: Uses single queries for date range instead of 14 separate queries
  Future<WeeklyReport> getWeeklyReport(String userId, DateTime weekStart) async {
    if (userId.isEmpty) {
      return _createEmptyReport(weekStart);
    }

    final weekEnd = weekStart.add(const Duration(days: 6));
    
    // Fetch all data for the week in 2 queries instead of 14
    final allFoodEntries = await _foodRepo.getFoodEntriesForDateRange(userId, weekStart, weekEnd);
    final allWaterEntries = await _waterRepo.getWaterEntriesForDateRange(userId, weekStart, weekEnd);

    // Group entries by date
    final Map<DateTime, List<FoodEntry>> foodByDate = {};
    final Map<DateTime, List<WaterEntry>> waterByDate = {};

    for (final entry in allFoodEntries) {
      final date = DateTime(
        entry.loggedAt.year,
        entry.loggedAt.month,
        entry.loggedAt.day,
      );
      foodByDate.putIfAbsent(date, () => []).add(entry);
    }

    for (final entry in allWaterEntries) {
      final date = DateTime(
        entry.loggedAt.year,
        entry.loggedAt.month,
        entry.loggedAt.day,
      );
      waterByDate.putIfAbsent(date, () => []).add(entry);
    }

    final dailyBreakdown = <DailyBreakdown>[];
    
    int totalCalories = 0;
    int totalWaterMl = 0;
    double totalProteinG = 0;
    double totalCarbsG = 0;
    double totalFatG = 0;
    int activeDays = 0;

    // Process each day in the week
    for (int i = 0; i < 7; i++) {
      final date = DateTime(
        weekStart.year,
        weekStart.month,
        weekStart.day,
      ).add(Duration(days: i));

      final foodEntries = foodByDate[date] ?? [];
      final waterEntries = waterByDate[date] ?? [];

      // Calculate daily totals
      final dayCalories = foodEntries.fold<int>(0, (sum, e) => sum + e.calories);
      final dayWater = waterEntries.fold<int>(0, (sum, e) => sum + e.amountMl);
      final dayProtein = foodEntries.fold<double>(0.0, (sum, e) => sum + e.proteinG);
      final dayCarbs = foodEntries.fold<double>(0.0, (sum, e) => sum + e.carbsG);
      final dayFat = foodEntries.fold<double>(0.0, (sum, e) => sum + e.fatG);

      totalCalories += dayCalories;
      totalWaterMl += dayWater;
      totalProteinG += dayProtein;
      totalCarbsG += dayCarbs;
      totalFatG += dayFat;

      if (foodEntries.isNotEmpty || waterEntries.isNotEmpty) {
        activeDays++;
      }

      dailyBreakdown.add(DailyBreakdown(
        date: date,
        calories: dayCalories,
        waterMl: dayWater,
        mealsLogged: foodEntries.length,
        proteinG: dayProtein,
        carbsG: dayCarbs,
        fatG: dayFat,
      ));
    }

    // Calculate averages - divide by 7 to get true daily average
    // This represents average intake per day of the week, including days with no data
    final avgDailyCalories = (totalCalories / 7).round();
    final avgDailyWaterMl = (totalWaterMl / 7).round();
    final avgProteinG = totalProteinG / 7;
    final avgCarbsG = totalCarbsG / 7;
    final avgFatG = totalFatG / 7;

    return WeeklyReport(
      id: '', // Not stored in DB, generated on-the-fly
      userId: userId,
      weekStartDate: weekStart,
      weekEndDate: weekEnd,
      totalCalories: totalCalories,
      avgDailyCalories: avgDailyCalories,
      totalWaterMl: totalWaterMl,
      avgDailyWaterMl: avgDailyWaterMl,
      avgProteinG: avgProteinG,
      avgCarbsG: avgCarbsG,
      avgFatG: avgFatG,
      activeDays: activeDays,
      dailyBreakdown: dailyBreakdown,
      generatedAt: DateTime.now(),
    );
  }

  WeeklyReport _createEmptyReport(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    return WeeklyReport(
      id: '',
      userId: '',
      weekStartDate: weekStart,
      weekEndDate: weekEnd,
      generatedAt: DateTime.now(),
    );
  }
}

