import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mealmate/app/app.dart';
import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/core/services/notification_service.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await SupabaseService.initialize();

  // Initialize Notifications
  final notificationService = NotificationService();
  await notificationService.initialize();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MealMateApp(),
    ),
  );
}
