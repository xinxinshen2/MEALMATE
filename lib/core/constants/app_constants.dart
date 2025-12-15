class AppConstants {
  AppConstants._();
  
  // App Info
  static const String appName = 'MealMate';
  static const String appVersion = '1.0.0';
  
  // API
  static const String baseUrl = 'https://api.mealmate.app/v1';
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
  
  // Database
  static const String databaseName = 'mealmate.db';
  static const int databaseVersion = 1;
  
  // Default Goals
  static const int defaultCalorieGoal = 2000;
  static const int defaultWaterGoalMl = 2500;
  static const int defaultProteinGoal = 50;
  static const int defaultCarbsGoal = 250;
  static const int defaultFatGoal = 65;
  
  // Water Quick Add Options (ml)
  static const int waterGlassMl = 250;
  static const int waterBottleMl = 500;
  static const int waterLargeBottleMl = 750;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);
  
  // Pagination
  static const int defaultPageSize = 20;
  
  // Image
  static const int maxImageSizeKb = 10240; // 10MB
  static const double imageCompressionQuality = 0.8;
  
  // Shared Preferences Keys
  static const String keyFirstLaunch = 'first_launch';
  static const String keyUserId = 'user_id';
  static const String keyAuthToken = 'auth_token';
  static const String keyThemeMode = 'theme_mode';
  static const String keyUnitSystem = 'unit_system';
}

class MealTypeConstants {
  MealTypeConstants._();
  
  static const String breakfast = 'breakfast';
  static const String lunch = 'lunch';
  static const String dinner = 'dinner';
  static const String snack = 'snack';
  
  static const List<String> all = [breakfast, lunch, dinner, snack];
}

class DietTypeConstants {
  DietTypeConstants._();
  
  static const String none = 'none';
  static const String vegetarian = 'vegetarian';
  static const String vegan = 'vegan';
  static const String keto = 'keto';
  static const String paleo = 'paleo';
  static const String lowCarb = 'low_carb';
  static const String mediterranean = 'mediterranean';
  
  static const List<String> all = [
    none, vegetarian, vegan, keto, paleo, lowCarb, mediterranean
  ];
}

