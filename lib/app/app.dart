import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mealmate/app/router.dart';
import 'package:mealmate/core/theme/app_theme.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';

class MealMateApp extends ConsumerWidget {
  const MealMateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(appSettingsProvider);
    
    return MaterialApp.router(
      title: 'MealMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.darkModeEnabled ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
      // Enable smooth theme transitions
      builder: (context, child) {
        return AnimatedTheme(
          data: Theme.of(context),
          duration: const Duration(milliseconds: 150), // Reduced for faster response
          curve: Curves.easeOut, // Smoother animation curve
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
