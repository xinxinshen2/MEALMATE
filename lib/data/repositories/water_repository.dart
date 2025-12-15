import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/data/models/water_entry_model.dart';
import 'package:uuid/uuid.dart';

class WaterRepository {
  final _uuid = const Uuid();

  // Check if Supabase is available
  bool get _useSupabase => SupabaseService.isConfigured;

  // Get water entries for a specific date
  Future<List<WaterEntry>> getWaterEntriesForDate(String userId, DateTime date) async {
    // Return empty list if no user is logged in
    if (userId.isEmpty) {
      return [];
    }

    if (!_useSupabase) {
      return [];
    }

    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final response = await SupabaseService.client
          .from('water_entries')
          .select()
          .eq('user_id', userId)
          .gte('logged_at', startOfDay.toIso8601String())
          .lt('logged_at', endOfDay.toIso8601String())
          .order('logged_at', ascending: true);

      return (response as List)
          .map((map) => WaterEntry.fromJson(Map<String, dynamic>.from(map)))
          .toList();
    } catch (e) {
      print('Error fetching water entries: $e');
      return [];
    }
  }

  // Get all water entries for a date range (optimized for weekly reports)
  Future<List<WaterEntry>> getWaterEntriesForDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    if (userId.isEmpty || !_useSupabase) {
      return [];
    }

    try {
      final startOfRange = DateTime(startDate.year, startDate.month, startDate.day);
      final endOfRange = DateTime(endDate.year, endDate.month, endDate.day).add(const Duration(days: 1));

      final response = await SupabaseService.client
          .from('water_entries')
          .select()
          .eq('user_id', userId)
          .gte('logged_at', startOfRange.toIso8601String())
          .lt('logged_at', endOfRange.toIso8601String())
          .order('logged_at', ascending: true);

      return (response as List)
          .map((map) => WaterEntry.fromJson(Map<String, dynamic>.from(map)))
          .toList();
    } catch (e) {
      print('Error fetching water entries for date range: $e');
      return [];
    }
  }

  // Get water summary for a date
  Future<WaterSummary> getWaterSummaryForDate(String userId, DateTime date, int goalMl) async {
    final entries = await getWaterEntriesForDate(userId, date);
    return WaterSummary.fromEntries(entries, goalMl);
  }

  // Add a water entry
  Future<WaterEntry?> addWaterEntry(String userId, int amountMl) async {
    // Return null if no user is logged in
    if (userId.isEmpty) {
      print('Error adding water entry: No user logged in');
      return null;
    }

    final now = DateTime.now();
    
    final entry = WaterEntry(
      id: _uuid.v4(),
      userId: userId,
      amountMl: amountMl,
      loggedAt: now,
      createdAt: now,
    );

    if (!_useSupabase) {
      return entry;
    }

    try {
      await SupabaseService.client
          .from('water_entries')
          .insert(entry.toJson());
      return entry;
    } catch (e) {
      print('Error adding water entry: $e');
      return null;
    }
  }

  // Delete a water entry
  Future<void> deleteWaterEntry(String id) async {
    if (!_useSupabase) return;

    try {
      await SupabaseService.client
          .from('water_entries')
          .delete()
          .eq('id', id);
    } catch (e) {
      print('Error deleting water entry: $e');
    }
  }

  // Get total water for a date range
  Future<int> getTotalWaterForDateRange(
    String userId, 
    DateTime startDate, 
    DateTime endDate,
  ) async {
    final entries = await getWaterEntriesForDate(userId, startDate);
    int total = 0;
    for (final entry in entries) {
      total += entry.amountMl;
    }
    return total;
  }

  // Get daily water totals for a week
  Future<Map<DateTime, int>> getWeeklyWaterTotals(String userId, DateTime weekStart) async {
    final Map<DateTime, int> totals = {};
    
    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final entries = await getWaterEntriesForDate(userId, date);
      final total = entries.fold(0, (sum, entry) => sum + entry.amountMl);
      totals[DateTime(date.year, date.month, date.day)] = total;
    }
    
    return totals;
  }

}
