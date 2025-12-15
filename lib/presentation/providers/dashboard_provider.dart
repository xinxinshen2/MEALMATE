import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/data/models/dashboard_model.dart';
import 'package:mealmate/data/models/food_model.dart';
import 'package:mealmate/data/models/water_entry_model.dart';
import 'package:mealmate/data/models/weekly_report_model.dart';
import 'package:mealmate/data/repositories/food_repository.dart';
import 'package:mealmate/data/repositories/water_repository.dart';
import 'package:mealmate/data/repositories/weekly_report_repository.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';
import 'package:mealmate/presentation/screens/meals/meal_detail_screen.dart';

// Repository providers
final foodRepositoryProvider = Provider((ref) => FoodRepository());
final waterRepositoryProvider = Provider((ref) => WaterRepository());
final weeklyReportRepositoryProvider = Provider((ref) => WeeklyReportRepository());

// Current user ID - gets real user ID from Supabase auth
final currentUserIdProvider = Provider<String>((ref) {
  final user = SupabaseService.currentUser;
  return user?.id ?? '';
});

// Selected date for dashboard
final selectedDateProvider = StateProvider((ref) => DateTime.now());

// Dashboard summary provider - uses user's actual goals
// Using keepAlive to cache data and avoid unnecessary reloads
final dashboardSummaryProvider = FutureProvider.autoDispose<DashboardSummary>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final date = ref.watch(selectedDateProvider);
  final foodRepo = ref.watch(foodRepositoryProvider);
  final waterRepo = ref.watch(waterRepositoryProvider);
  final goals = ref.watch(healthGoalsProvider);

  // Keep provider alive to cache data
  ref.keepAlive();

  // Fetch food entries for the selected date
  final foodEntries = await foodRepo.getFoodEntriesForDate(userId, date);
  
  // Fetch water entries for the selected date
  final waterEntries = await waterRepo.getWaterEntriesForDate(userId, date);

  // Build the dashboard summary using user's goals
  return DashboardSummary.fromData(
    date: date,
    foodEntries: foodEntries,
    waterEntries: waterEntries,
    calorieGoal: goals.calorieGoal,
    waterGoal: goals.waterGoal,
    proteinGoal: goals.proteinGoal,
    carbsGoal: goals.carbsGoal,
    fatGoal: goals.fatGoal,
    currentStreak: 7, // Demo value
    longestStreak: 14, // Demo value
  );
});

// Food entries for today provider
final todayFoodEntriesProvider = FutureProvider.autoDispose<List<FoodEntry>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final date = ref.watch(selectedDateProvider);
  final foodRepo = ref.watch(foodRepositoryProvider);
  
  return foodRepo.getFoodEntriesForDate(userId, date);
});

// Water summary for today provider - uses user's actual goal
final todayWaterSummaryProvider = FutureProvider.autoDispose<WaterSummary>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final date = ref.watch(selectedDateProvider);
  final waterRepo = ref.watch(waterRepositoryProvider);
  final goals = ref.watch(healthGoalsProvider);
  
  return waterRepo.getWaterSummaryForDate(userId, date, goals.waterGoal);
});

// Add food entry
final addFoodEntryProvider = Provider((ref) {
  final foodRepo = ref.watch(foodRepositoryProvider);
  
  return (FoodEntry entry) async {
    await foodRepo.addFoodEntry(entry);
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(todayFoodEntriesProvider);
    // Invalidate meal entries provider to refresh meal detail screens
    ref.invalidate(mealEntriesProvider(entry.mealType));
  };
});

// Add water entry
final addWaterEntryProvider = Provider((ref) {
  final userId = ref.watch(currentUserIdProvider);
  final waterRepo = ref.watch(waterRepositoryProvider);
  
  return (int amountMl) async {
    await waterRepo.addWaterEntry(userId, amountMl);
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(todayWaterSummaryProvider);
  };
});

// Delete food entry
final deleteFoodEntryProvider = Provider((ref) {
  final foodRepo = ref.watch(foodRepositoryProvider);
  
  return (String entryId, MealType? mealType) async {
    await foodRepo.deleteFoodEntry(entryId);
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(todayFoodEntriesProvider);
    // Invalidate meal entries provider if meal type is provided
    if (mealType != null) {
      ref.invalidate(mealEntriesProvider(mealType));
    }
  };
});

// Delete water entry
final deleteWaterEntryProvider = Provider((ref) {
  final waterRepo = ref.watch(waterRepositoryProvider);
  
  return (String entryId) async {
    await waterRepo.deleteWaterEntry(entryId);
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(todayWaterSummaryProvider);
  };
});

// Weekly report provider
// Using keepAlive to cache reports and improve performance
final weeklyReportProvider = FutureProvider.autoDispose.family<WeeklyReport, DateTime>((ref, weekStart) async {
  final userId = ref.watch(currentUserIdProvider);
  final reportRepo = ref.watch(weeklyReportRepositoryProvider);
  
  // Keep provider alive to cache data
  ref.keepAlive();
  
  return reportRepo.getWeeklyReport(userId, weekStart);
});
