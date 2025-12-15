import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mealmate/core/services/notification_service.dart';
import 'package:mealmate/core/services/supabase_service.dart';

/// User preferences service for storing app settings
class UserPreferencesService {
  static const String _keyName = 'user_name';
  static const String _keyEmail = 'user_email';
  static const String _keyGender = 'user_gender';
  static const String _keyHeight = 'user_height';
  static const String _keyWeight = 'user_weight';
  static const String _keyBirthDate = 'user_birth_date';
  static const String _keyActivityLevel = 'user_activity_level';
  
  static const String _keyCalorieGoal = 'calorie_goal';
  static const String _keyWaterGoal = 'water_goal';
  static const String _keyTargetWeight = 'target_weight';
  static const String _keyProteinGoal = 'protein_goal';
  static const String _keyCarbsGoal = 'carbs_goal';
  static const String _keyFatGoal = 'fat_goal';
  static const String _keyWeightGoalType = 'weight_goal_type'; // 'lose', 'maintain', 'gain'
  static const String _keyMacroDistribution = 'macro_distribution'; // 'standard', 'high_protein', 'low_carb'
  
  static const String _keyNotifications = 'notifications_enabled';
  static const String _keyDarkMode = 'dark_mode_enabled';
  static const String _keyUnits = 'units_system';
  static const String _keyWaterReminderInterval = 'water_reminder_interval';
  static const String _keyMealRemindersEnabled = 'meal_reminders_enabled';
  static const String _keyMealReminderBreakfastTime = 'meal_reminder_breakfast_time';
  static const String _keyMealReminderLunchTime = 'meal_reminder_lunch_time';
  static const String _keyMealReminderDinnerTime = 'meal_reminder_dinner_time';
  
  final SharedPreferences _prefs;
  
  UserPreferencesService(this._prefs);
  
  // User Profile
  String get name => _prefs.getString(_keyName) ?? 'John Doe';
  set name(String value) => _prefs.setString(_keyName, value);
  
  String get email => _prefs.getString(_keyEmail) ?? 'john@example.com';
  set email(String value) => _prefs.setString(_keyEmail, value);
  
  String get gender => _prefs.getString(_keyGender) ?? 'Male';
  set gender(String value) => _prefs.setString(_keyGender, value);
  
  double get height => _prefs.getDouble(_keyHeight) ?? 175.0;
  set height(double value) => _prefs.setDouble(_keyHeight, value);
  
  double get weight => _prefs.getDouble(_keyWeight) ?? 72.0;
  set weight(double value) => _prefs.setDouble(_keyWeight, value);
  
  DateTime get birthDate {
    final timestamp = _prefs.getInt(_keyBirthDate);
    return timestamp != null 
        ? DateTime.fromMillisecondsSinceEpoch(timestamp)
        : DateTime(1990, 5, 15);
  }
  set birthDate(DateTime value) => 
      _prefs.setInt(_keyBirthDate, value.millisecondsSinceEpoch);
  
  String get activityLevel => _prefs.getString(_keyActivityLevel) ?? 'Moderate';
  set activityLevel(String value) => _prefs.setString(_keyActivityLevel, value);
  
  // Health Goals
  int get calorieGoal => _prefs.getInt(_keyCalorieGoal) ?? 2000;
  set calorieGoal(int value) => _prefs.setInt(_keyCalorieGoal, value);
  
  int get waterGoal => _prefs.getInt(_keyWaterGoal) ?? 2500;
  set waterGoal(int value) => _prefs.setInt(_keyWaterGoal, value);
  
  double get targetWeight => _prefs.getDouble(_keyTargetWeight) ?? 70.0;
  set targetWeight(double value) => _prefs.setDouble(_keyTargetWeight, value);
  
  int get proteinGoal => _prefs.getInt(_keyProteinGoal) ?? 50;
  set proteinGoal(int value) => _prefs.setInt(_keyProteinGoal, value);
  
  int get carbsGoal => _prefs.getInt(_keyCarbsGoal) ?? 250;
  set carbsGoal(int value) => _prefs.setInt(_keyCarbsGoal, value);
  
  int get fatGoal => _prefs.getInt(_keyFatGoal) ?? 65;
  set fatGoal(int value) => _prefs.setInt(_keyFatGoal, value);
  
  String get weightGoalType => _prefs.getString(_keyWeightGoalType) ?? 'maintain';
  set weightGoalType(String value) => _prefs.setString(_keyWeightGoalType, value);
  
  String get macroDistribution => _prefs.getString(_keyMacroDistribution) ?? 'standard';
  set macroDistribution(String value) => _prefs.setString(_keyMacroDistribution, value);
  
  // App Settings
  bool get notificationsEnabled => _prefs.getBool(_keyNotifications) ?? true;
  set notificationsEnabled(bool value) => _prefs.setBool(_keyNotifications, value);
  
  bool get darkModeEnabled => _prefs.getBool(_keyDarkMode) ?? false;
  set darkModeEnabled(bool value) => _prefs.setBool(_keyDarkMode, value);
  
  String get units => _prefs.getString(_keyUnits) ?? 'Metric';
  set units(String value) => _prefs.setString(_keyUnits, value);
  
  int get waterReminderInterval => _prefs.getInt(_keyWaterReminderInterval) ?? 2;
  set waterReminderInterval(int value) => 
      _prefs.setInt(_keyWaterReminderInterval, value);
  
  bool get mealRemindersEnabled => _prefs.getBool(_keyMealRemindersEnabled) ?? true;
  set mealRemindersEnabled(bool value) => 
      _prefs.setBool(_keyMealRemindersEnabled, value);
  
  // Meal reminder times (stored as "HH:mm" strings)
  String get mealReminderBreakfastTime => _prefs.getString(_keyMealReminderBreakfastTime) ?? '08:00';
  set mealReminderBreakfastTime(String value) => _prefs.setString(_keyMealReminderBreakfastTime, value);
  
  String get mealReminderLunchTime => _prefs.getString(_keyMealReminderLunchTime) ?? '12:30';
  set mealReminderLunchTime(String value) => _prefs.setString(_keyMealReminderLunchTime, value);
  
  String get mealReminderDinnerTime => _prefs.getString(_keyMealReminderDinnerTime) ?? '19:00';
  set mealReminderDinnerTime(String value) => _prefs.setString(_keyMealReminderDinnerTime, value);
  
  /// Clear all user-specific data (called on sign out)
  Future<void> clearUserData() async {
    await _prefs.remove(_keyName);
    await _prefs.remove(_keyEmail);
    await _prefs.remove(_keyGender);
    await _prefs.remove(_keyHeight);
    await _prefs.remove(_keyWeight);
    await _prefs.remove(_keyBirthDate);
    await _prefs.remove(_keyActivityLevel);
    // Note: We keep app settings (dark mode, units, etc.) as they are device-specific
  }
  
  // Calculate BMI
  double get bmi {
    if (height <= 0) return 0;
    return weight / ((height / 100) * (height / 100));
  }
  
  // Calculate recommended calories based on profile
  int calculateRecommendedCalories() {
    // Mifflin-St Jeor Equation
    double bmr;
    final age = DateTime.now().year - birthDate.year;
    
    if (gender == 'Male') {
      bmr = (10 * weight) + (6.25 * height) - (5 * age) + 5;
    } else {
      bmr = (10 * weight) + (6.25 * height) - (5 * age) - 161;
    }
    
    // Activity multiplier
    double multiplier;
    switch (activityLevel) {
      case 'Sedentary':
        multiplier = 1.2;
        break;
      case 'Light':
        multiplier = 1.375;
        break;
      case 'Moderate':
        multiplier = 1.55;
        break;
      case 'Active':
        multiplier = 1.725;
        break;
      case 'Very Active':
        multiplier = 1.9;
        break;
      default:
        multiplier = 1.55;
    }
    
    // Calculate TDEE (Total Daily Energy Expenditure)
    final tdee = (bmr * multiplier).round();
    
    // Adjust based on weight goal
    final goalType = weightGoalType;
    switch (goalType) {
      case 'lose':
        // Deficit: 500 kcal/day = ~0.5 kg/week weight loss
        return (tdee - 500).clamp(1200, 10000);
      case 'gain':
        // Surplus: 500 kcal/day = ~0.5 kg/week weight gain
        return (tdee + 500).clamp(1200, 10000);
      case 'maintain':
      default:
        return tdee;
    }
  }
  
  // Calculate macro distribution based on calorie goal and distribution type
  Map<String, int> calculateMacros(int calorieGoal) {
    final distribution = macroDistribution;
    
    switch (distribution) {
      case 'high_protein':
        // High Protein: 35% protein, 35% carbs, 30% fat
        return {
          'protein': ((calorieGoal * 0.35) / 4).round(),
          'carbs': ((calorieGoal * 0.35) / 4).round(),
          'fat': ((calorieGoal * 0.30) / 9).round(),
        };
      case 'low_carb':
        // Low Carb: 30% protein, 20% carbs, 50% fat
        return {
          'protein': ((calorieGoal * 0.30) / 4).round(),
          'carbs': ((calorieGoal * 0.20) / 4).round(),
          'fat': ((calorieGoal * 0.50) / 9).round(),
        };
      case 'standard':
      default:
        // Standard: 25% protein, 50% carbs, 25% fat
        return {
          'protein': ((calorieGoal * 0.25) / 4).round(),
          'carbs': ((calorieGoal * 0.50) / 4).round(),
          'fat': ((calorieGoal * 0.25) / 9).round(),
        };
    }
  }
}

// Providers
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences not initialized');
});

final userPreferencesProvider = Provider<UserPreferencesService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return UserPreferencesService(prefs);
});

// State notifiers for reactive updates
class UserProfileNotifier extends StateNotifier<UserProfile> {
  final UserPreferencesService _prefs;
  bool _isLoading = false;
  
  UserProfileNotifier(this._prefs) : super(UserProfile.fromPrefs(_prefs)) {
    _loadFromSupabase();
  }

  /// Load profile from Supabase and sync to local storage
  Future<void> _loadFromSupabase() async {
    final user = SupabaseService.currentUser;
    if (user == null || user.id.isEmpty) return;

    try {
      // Load email from Supabase Auth (not from profile table)
      if (user.email != null && user.email!.isNotEmpty) {
        _prefs.email = user.email!;
      }

      final profileData = await SupabaseService.getUserProfile(user.id);
      if (profileData != null) {
        // Update local storage from Supabase
        if (profileData['name'] != null && (profileData['name'] as String).isNotEmpty) {
          _prefs.name = profileData['name'] as String;
        }
        if (profileData['gender'] != null && (profileData['gender'] as String).isNotEmpty) {
          final gender = profileData['gender'] as String;
          _prefs.gender = gender.substring(0, 1).toUpperCase() + gender.substring(1);
        }
        if (profileData['height_cm'] != null) {
          _prefs.height = (profileData['height_cm'] as num).toDouble();
        }
        if (profileData['current_weight_kg'] != null) {
          _prefs.weight = (profileData['current_weight_kg'] as num).toDouble();
        }
        if (profileData['date_of_birth'] != null && (profileData['date_of_birth'] as String).isNotEmpty) {
          try {
            _prefs.birthDate = DateTime.parse(profileData['date_of_birth'] as String);
          } catch (e) {
            print('Error parsing date_of_birth: $e');
          }
        }
        if (profileData['activity_level'] != null && (profileData['activity_level'] as String).isNotEmpty) {
          final activity = profileData['activity_level'] as String;
          _prefs.activityLevel = activity.split('_').map((e) => e.substring(0, 1).toUpperCase() + e.substring(1)).join(' ');
        }
        
        // Update state with avatar URL from Supabase
        final avatarUrl = profileData['avatar_url'] as String?;
        state = UserProfile.fromPrefs(_prefs).copyWith(avatarUrl: avatarUrl);
      } else {
        // Profile doesn't exist in database yet, but we still have email from Auth
        if (user.email != null && user.email!.isNotEmpty) {
          _prefs.email = user.email!;
          state = UserProfile.fromPrefs(_prefs);
        }
      }
    } catch (e) {
      print('Error loading profile from Supabase: $e');
      // Fallback to local storage, but still try to get email from Auth
      if (user.email != null && user.email!.isNotEmpty) {
        _prefs.email = user.email!;
        state = UserProfile.fromPrefs(_prefs);
      }
    }
  }

  /// Save profile to Supabase and local storage
  Future<bool> _saveToSupabase({
    String? name,
    String? avatarUrl,
    DateTime? dateOfBirth,
    String? gender,
    double? height,
    double? weight,
    String? activityLevel,
  }) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null || userId.isEmpty) return false;

    try {
      // Convert gender format (Male -> male, Female -> female, Other -> other)
      String? supabaseGender;
      if (gender != null) {
        supabaseGender = gender.toLowerCase();
      }

      // Convert activity level format (Moderate -> moderate, Very Active -> very_active)
      String? supabaseActivityLevel;
      if (activityLevel != null) {
        supabaseActivityLevel = activityLevel.toLowerCase().replaceAll(' ', '_');
      }

      final success = await SupabaseService.updateUserProfile(
        userId: userId,
        name: name,
        avatarUrl: avatarUrl,
        dateOfBirth: dateOfBirth,
        gender: supabaseGender,
        heightCm: height,
        currentWeightKg: weight,
        activityLevel: supabaseActivityLevel,
      );

      return success;
    } catch (e) {
      print('Error saving profile to Supabase: $e');
      return false;
    }
  }
  
  Future<void> updateName(String name) async {
    if (_isLoading) return;
    _isLoading = true;
    
    _prefs.name = name;
    state = state.copyWith(name: name);
    await _saveToSupabase(name: name);
    
    _isLoading = false;
  }
  
  Future<void> updateEmail(String email) async {
    if (_isLoading) return;
    _isLoading = true;
    
    try {
      // Update email in Supabase Auth
      final user = SupabaseService.currentUser;
      if (user != null) {
        final result = await SupabaseService.updateUserEmail(email);
        if (result.success) {
          _prefs.email = email;
          state = state.copyWith(email: email);
        } else {
          print('Failed to update email: ${result.errorMessage}');
          // Still update local storage for optimistic UI
          _prefs.email = email;
          state = state.copyWith(email: email);
        }
      } else {
        // User not logged in, just update local storage
        _prefs.email = email;
        state = state.copyWith(email: email);
      }
    } catch (e) {
      print('Error updating email: $e');
      // Fallback: update local storage
      _prefs.email = email;
      state = state.copyWith(email: email);
    } finally {
      _isLoading = false;
    }
  }
  
  Future<void> updateGender(String gender) async {
    if (_isLoading) return;
    _isLoading = true;
    
    _prefs.gender = gender;
    state = state.copyWith(gender: gender);
    await _saveToSupabase(gender: gender);
    
    _isLoading = false;
  }
  
  Future<void> updateHeight(double height) async {
    if (_isLoading) return;
    _isLoading = true;
    
    _prefs.height = height;
    state = state.copyWith(height: height);
    await _saveToSupabase(height: height);
    
    _isLoading = false;
  }
  
  Future<void> updateWeight(double weight) async {
    if (_isLoading) return;
    _isLoading = true;
    
    _prefs.weight = weight;
    state = state.copyWith(weight: weight);
    await _saveToSupabase(weight: weight);
    
    _isLoading = false;
  }
  
  Future<void> updateBirthDate(DateTime date) async {
    if (_isLoading) return;
    _isLoading = true;
    
    _prefs.birthDate = date;
    state = state.copyWith(birthDate: date);
    await _saveToSupabase(dateOfBirth: date);
    
    _isLoading = false;
  }
  
  Future<void> updateActivityLevel(String level) async {
    if (_isLoading) return;
    _isLoading = true;
    
    _prefs.activityLevel = level;
    state = state.copyWith(activityLevel: level);
    await _saveToSupabase(activityLevel: level);
    
    _isLoading = false;
  }

  Future<void> updateAvatarUrl(String? avatarUrl) async {
    if (_isLoading) return;
    _isLoading = true;
    
    // Update state immediately for UI feedback
    state = state.copyWith(avatarUrl: avatarUrl);
    
    // Save to Supabase
    await _saveToSupabase(avatarUrl: avatarUrl);
    
    // Reload from Supabase to ensure consistency
    await _loadFromSupabase();
    
    _isLoading = false;
  }

  // Batch update profile - optimized for saving multiple fields at once
  Future<void> updateProfileBatch({
    String? name,
    String? email,
    String? gender,
    double? height,
    double? weight,
    DateTime? birthDate,
    String? activityLevel,
    String? avatarUrl,
  }) async {
    if (_isLoading) return;
    _isLoading = true;

    try {
      // Update local storage
      if (name != null) {
        _prefs.name = name;
      }
      if (email != null) {
        _prefs.email = email;
      }
      if (gender != null) {
        _prefs.gender = gender;
      }
      if (height != null) {
        _prefs.height = height;
      }
      if (weight != null) {
        _prefs.weight = weight;
      }
      if (birthDate != null) {
        _prefs.birthDate = birthDate;
      }
      if (activityLevel != null) {
        _prefs.activityLevel = activityLevel;
      }

      // Update state
      state = state.copyWith(
        name: name ?? state.name,
        email: email ?? state.email,
        gender: gender ?? state.gender,
        height: height ?? state.height,
        weight: weight ?? state.weight,
        birthDate: birthDate ?? state.birthDate,
        activityLevel: activityLevel ?? state.activityLevel,
        avatarUrl: avatarUrl ?? state.avatarUrl,
      );

      // Handle email update separately (requires Auth API)
      if (email != null) {
        final user = SupabaseService.currentUser;
        if (user != null) {
          final result = await SupabaseService.updateUserEmail(email);
          if (!result.success) {
            print('Failed to update email: ${result.errorMessage}');
          }
        }
      }

      // Batch save all other fields to Supabase in one call
      await _saveToSupabase(
        name: name,
        avatarUrl: avatarUrl,
        dateOfBirth: birthDate,
        gender: gender,
        height: height,
        weight: weight,
        activityLevel: activityLevel,
      );
    } finally {
      _isLoading = false;
    }
  }
}

class UserProfile {
  final String name;
  final String email;
  final String gender;
  final double height;
  final double weight;
  final DateTime birthDate;
  final String activityLevel;
  final String? avatarUrl;
  
  UserProfile({
    required this.name,
    required this.email,
    required this.gender,
    required this.height,
    required this.weight,
    required this.birthDate,
    required this.activityLevel,
    this.avatarUrl,
  });
  
  factory UserProfile.fromPrefs(UserPreferencesService prefs) {
    return UserProfile(
      name: prefs.name,
      email: prefs.email,
      gender: prefs.gender,
      height: prefs.height,
      weight: prefs.weight,
      birthDate: prefs.birthDate,
      activityLevel: prefs.activityLevel,
      avatarUrl: null, // Will be loaded from Supabase
    );
  }
  
  UserProfile copyWith({
    String? name,
    String? email,
    String? gender,
    double? height,
    double? weight,
    DateTime? birthDate,
    String? activityLevel,
    String? avatarUrl,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      birthDate: birthDate ?? this.birthDate,
      activityLevel: activityLevel ?? this.activityLevel,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
  
  double get bmi {
    if (height <= 0) return 0;
    return weight / ((height / 100) * (height / 100));
  }
}

final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
  final prefs = ref.watch(userPreferencesProvider);
  return UserProfileNotifier(prefs);
});

// Health Goals Notifier
class HealthGoalsNotifier extends StateNotifier<HealthGoals> {
  final UserPreferencesService _prefs;
  
  HealthGoalsNotifier(this._prefs) : super(HealthGoals.fromPrefs(_prefs));
  
  void updateCalorieGoal(int value) {
    _prefs.calorieGoal = value;
    state = state.copyWith(calorieGoal: value);
  }
  
  void updateWaterGoal(int value) {
    _prefs.waterGoal = value;
    state = state.copyWith(waterGoal: value);
  }
  
  void updateTargetWeight(double value) {
    _prefs.targetWeight = value;
    state = state.copyWith(targetWeight: value);
  }
  
  void updateProteinGoal(int value) {
    _prefs.proteinGoal = value;
    state = state.copyWith(proteinGoal: value);
  }
  
  void updateCarbsGoal(int value) {
    _prefs.carbsGoal = value;
    state = state.copyWith(carbsGoal: value);
  }
  
  void updateFatGoal(int value) {
    _prefs.fatGoal = value;
    state = state.copyWith(fatGoal: value);
  }
  
  void updateWeightGoalType(String value) {
    _prefs.weightGoalType = value;
    state = state.copyWith(weightGoalType: value);
  }
  
  void updateMacroDistribution(String value) {
    _prefs.macroDistribution = value;
    state = state.copyWith(macroDistribution: value);
  }
  
  void calculateRecommended() {
    final recommended = _prefs.calculateRecommendedCalories();
    updateCalorieGoal(recommended);
    
    // Calculate macros based on distribution type
    final macros = _prefs.calculateMacros(recommended);
    updateProteinGoal(macros['protein']!);
    updateCarbsGoal(macros['carbs']!);
    updateFatGoal(macros['fat']!);
  }
}

class HealthGoals {
  final int calorieGoal;
  final int waterGoal;
  final double targetWeight;
  final int proteinGoal;
  final int carbsGoal;
  final int fatGoal;
  final String weightGoalType; // 'lose', 'maintain', 'gain'
  final String macroDistribution; // 'standard', 'high_protein', 'low_carb'
  
  HealthGoals({
    required this.calorieGoal,
    required this.waterGoal,
    required this.targetWeight,
    required this.proteinGoal,
    required this.carbsGoal,
    required this.fatGoal,
    this.weightGoalType = 'maintain',
    this.macroDistribution = 'standard',
  });
  
  factory HealthGoals.fromPrefs(UserPreferencesService prefs) {
    return HealthGoals(
      calorieGoal: prefs.calorieGoal,
      waterGoal: prefs.waterGoal,
      targetWeight: prefs.targetWeight,
      proteinGoal: prefs.proteinGoal,
      carbsGoal: prefs.carbsGoal,
      fatGoal: prefs.fatGoal,
      weightGoalType: prefs.weightGoalType,
      macroDistribution: prefs.macroDistribution,
    );
  }
  
  HealthGoals copyWith({
    int? calorieGoal,
    int? waterGoal,
    double? targetWeight,
    int? proteinGoal,
    int? carbsGoal,
    int? fatGoal,
    String? weightGoalType,
    String? macroDistribution,
  }) {
    return HealthGoals(
      calorieGoal: calorieGoal ?? this.calorieGoal,
      waterGoal: waterGoal ?? this.waterGoal,
      targetWeight: targetWeight ?? this.targetWeight,
      proteinGoal: proteinGoal ?? this.proteinGoal,
      carbsGoal: carbsGoal ?? this.carbsGoal,
      fatGoal: fatGoal ?? this.fatGoal,
      weightGoalType: weightGoalType ?? this.weightGoalType,
      macroDistribution: macroDistribution ?? this.macroDistribution,
    );
  }
}

final healthGoalsProvider = StateNotifierProvider<HealthGoalsNotifier, HealthGoals>((ref) {
  final prefs = ref.watch(userPreferencesProvider);
  return HealthGoalsNotifier(prefs);
});

// App Settings Notifier with Notification Integration
class AppSettingsNotifier extends StateNotifier<AppSettings> {
  final UserPreferencesService _prefs;
  final NotificationService _notifications = NotificationService();
  
  AppSettingsNotifier(this._prefs) : super(AppSettings.fromPrefs(_prefs)) {
    // Setup notifications based on saved preferences
    _setupNotifications();
  }
  
  Future<void> _setupNotifications() async {
    if (state.notificationsEnabled) {
      // Request permissions first
      await _notifications.requestPermissions();
      
      // Setup water reminders
      await _notifications.scheduleWaterReminder(
        intervalHours: state.waterReminderInterval,
        startHour: 8,
        endHour: 22,
      );
      
      // Setup meal reminders if enabled
      if (state.mealRemindersEnabled) {
        await _notifications.scheduleMealReminders(
          breakfast: true,
          lunch: true,
          dinner: true,
          breakfastTime: _parseTimeString(state.mealReminderBreakfastTime),
          lunchTime: _parseTimeString(state.mealReminderLunchTime),
          dinnerTime: _parseTimeString(state.mealReminderDinnerTime),
        );
      }
    }
  }
  
  Future<void> toggleNotifications(bool value) async {
    // Update state immediately for responsive UI
    _prefs.notificationsEnabled = value;
    state = state.copyWith(notificationsEnabled: value);
    
    // Run async operations in background without blocking UI
    if (value) {
      _notifications.requestPermissions().then((_) => _setupNotifications());
    } else {
      _notifications.cancelAllNotifications();
    }
  }
  
  void toggleDarkMode(bool value) {
    // Update state immediately for instant UI response
    _prefs.darkModeEnabled = value;
    state = state.copyWith(darkModeEnabled: value);
    // State update triggers MaterialApp rebuild, which is fast with cached themes
  }
  
  void updateUnits(String value) {
    _prefs.units = value;
    state = state.copyWith(units: value);
  }
  
  Future<void> updateWaterReminderInterval(int hours) async {
    // Update state immediately for responsive UI
    _prefs.waterReminderInterval = hours;
    state = state.copyWith(waterReminderInterval: hours);
    
    // Reschedule water reminders with new interval in background
    if (state.notificationsEnabled) {
      _notifications.cancelWaterReminders().then((_) {
        _notifications.scheduleWaterReminder(
          intervalHours: hours,
          startHour: 8,
          endHour: 22,
        );
      });
    }
  }
  
  Future<void> toggleMealReminders(bool value) async {
    // Update state immediately for responsive UI
    _prefs.mealRemindersEnabled = value;
    state = state.copyWith(mealRemindersEnabled: value);
    
    // Run async operations in background without blocking UI
    if (state.notificationsEnabled) {
      if (value) {
        _notifications.scheduleMealReminders(
          breakfast: true,
          lunch: true,
          dinner: true,
          breakfastTime: _parseTimeString(state.mealReminderBreakfastTime),
          lunchTime: _parseTimeString(state.mealReminderLunchTime),
          dinnerTime: _parseTimeString(state.mealReminderDinnerTime),
        );
      } else {
        _notifications.cancelMealReminders();
      }
    }
  }
  
  Future<void> updateMealReminderTimes({
    required String breakfastTime,
    required String lunchTime,
    required String dinnerTime,
  }) async {
    _prefs.mealReminderBreakfastTime = breakfastTime;
    _prefs.mealReminderLunchTime = lunchTime;
    _prefs.mealReminderDinnerTime = dinnerTime;
    state = state.copyWith(
      mealReminderBreakfastTime: breakfastTime,
      mealReminderLunchTime: lunchTime,
      mealReminderDinnerTime: dinnerTime,
    );
    
    // Reschedule meal reminders with new times if enabled
    if (state.notificationsEnabled && state.mealRemindersEnabled) {
      _notifications.cancelMealReminders().then((_) {
        _notifications.scheduleMealReminders(
          breakfast: true,
          lunch: true,
          dinner: true,
          breakfastTime: _parseTimeString(breakfastTime),
          lunchTime: _parseTimeString(lunchTime),
          dinnerTime: _parseTimeString(dinnerTime),
        );
      });
    }
  }
  
  /// Parse time string "HH:mm" to TimeOfDay
  TimeOfDay _parseTimeString(String timeString) {
    final parts = timeString.split(':');
    if (parts.length == 2) {
      final hour = int.tryParse(parts[0]) ?? 8;
      final minute = int.tryParse(parts[1]) ?? 0;
      return TimeOfDay(hour: hour, minute: minute);
    }
    return const TimeOfDay(hour: 8, minute: 0);
  }
  
  /// Show a test notification
  Future<void> showTestNotification() async {
    await _notifications.showNotification(
      id: 0,
      title: '🎉 Notifications Working!',
      body: 'You will now receive meal and water reminders.',
    );
  }
}

class AppSettings {
  final bool notificationsEnabled;
  final bool darkModeEnabled;
  final String units;
  final int waterReminderInterval;
  final bool mealRemindersEnabled;
  final String mealReminderBreakfastTime;
  final String mealReminderLunchTime;
  final String mealReminderDinnerTime;
  
  AppSettings({
    required this.notificationsEnabled,
    required this.darkModeEnabled,
    required this.units,
    required this.waterReminderInterval,
    required this.mealRemindersEnabled,
    required this.mealReminderBreakfastTime,
    required this.mealReminderLunchTime,
    required this.mealReminderDinnerTime,
  });
  
  factory AppSettings.fromPrefs(UserPreferencesService prefs) {
    return AppSettings(
      notificationsEnabled: prefs.notificationsEnabled,
      darkModeEnabled: prefs.darkModeEnabled,
      units: prefs.units,
      waterReminderInterval: prefs.waterReminderInterval,
      mealRemindersEnabled: prefs.mealRemindersEnabled,
      mealReminderBreakfastTime: prefs.mealReminderBreakfastTime,
      mealReminderLunchTime: prefs.mealReminderLunchTime,
      mealReminderDinnerTime: prefs.mealReminderDinnerTime,
    );
  }
  
  AppSettings copyWith({
    bool? notificationsEnabled,
    bool? darkModeEnabled,
    String? units,
    int? waterReminderInterval,
    bool? mealRemindersEnabled,
    String? mealReminderBreakfastTime,
    String? mealReminderLunchTime,
    String? mealReminderDinnerTime,
  }) {
    return AppSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      units: units ?? this.units,
      waterReminderInterval: waterReminderInterval ?? this.waterReminderInterval,
      mealRemindersEnabled: mealRemindersEnabled ?? this.mealRemindersEnabled,
      mealReminderBreakfastTime: mealReminderBreakfastTime ?? this.mealReminderBreakfastTime,
      mealReminderLunchTime: mealReminderLunchTime ?? this.mealReminderLunchTime,
      mealReminderDinnerTime: mealReminderDinnerTime ?? this.mealReminderDinnerTime,
    );
  }
}

final appSettingsProvider = StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  final prefs = ref.watch(userPreferencesProvider);
  return AppSettingsNotifier(prefs);
});
