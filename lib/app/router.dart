import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mealmate/presentation/screens/main_screen.dart';
import 'package:mealmate/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:mealmate/presentation/screens/recipes/recipes_screen.dart';
import 'package:mealmate/presentation/screens/recipes/recipe_detail_screen.dart';
import 'package:mealmate/presentation/screens/food_logging/food_logging_screen.dart';
import 'package:mealmate/presentation/screens/food_logging/ai_camera_screen.dart';
import 'package:mealmate/presentation/screens/water/water_tracking_screen.dart';
import 'package:mealmate/presentation/screens/reports/weekly_report_screen.dart';
import 'package:mealmate/presentation/screens/settings/settings_screen.dart';
import 'package:mealmate/presentation/screens/settings/profile_screen.dart';
import 'package:mealmate/presentation/screens/settings/goals_screen.dart';
import 'package:mealmate/presentation/screens/recipes/create_recipe_screen.dart';
import 'package:mealmate/presentation/screens/shopping_list/shopping_list_screen.dart';
import 'package:mealmate/presentation/screens/pantry/pantry_screen.dart';
import 'package:mealmate/presentation/screens/meals/meal_detail_screen.dart';
import 'package:mealmate/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:mealmate/presentation/screens/onboarding/setup_screen.dart';
import 'package:mealmate/data/models/food_model.dart';
import 'package:mealmate/presentation/screens/onboarding/splash_screen.dart';
import 'package:mealmate/presentation/screens/auth/login_screen.dart';
import 'package:mealmate/presentation/screens/auth/register_screen.dart';
import 'package:mealmate/presentation/screens/auth/forgot_password_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      // Splash Screen
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      
      // Onboarding
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      
      // Setup (for first-time users after login)
      GoRoute(
        path: '/setup',
        name: 'setup',
        builder: (context, state) => const SetupScreen(),
      ),
      
      // Authentication Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      
      // Main Shell with Bottom Navigation
      ShellRoute(
        builder: (context, state, child) => MainScreen(child: child),
        routes: [
          // Dashboard
          GoRoute(
            path: '/',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          
          // Recipes
          GoRoute(
            path: '/recipes',
            name: 'recipes',
            builder: (context, state) => const RecipesScreen(),
            routes: [
              GoRoute(
                path: 'create',
                name: 'create-recipe',
                builder: (context, state) => const CreateRecipeScreen(),
              ),
              GoRoute(
                path: ':id',
                name: 'recipe-detail',
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return RecipeDetailScreen(recipeId: id);
                },
              ),
            ],
          ),
          
          // Shopping List
          GoRoute(
            path: '/shopping-list',
            name: 'shopping-list',
            builder: (context, state) => const ShoppingListScreen(),
          ),
          
          // Pantry
          GoRoute(
            path: '/pantry',
            name: 'pantry',
            builder: (context, state) => const PantryScreen(),
          ),
          
          // Water Tracking
          GoRoute(
            path: '/water',
            name: 'water',
            builder: (context, state) => const WaterTrackingScreen(),
          ),
          
          // Weekly Report / Insights (inside shell for bottom nav)
          GoRoute(
            path: '/reports',
            name: 'reports',
            builder: (context, state) => const WeeklyReportScreen(),
          ),
          
          // Settings
          GoRoute(
            path: '/settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'profile',
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
              ),
              GoRoute(
                path: 'goals',
                name: 'goals',
                builder: (context, state) => const GoalsScreen(),
              ),
            ],
          ),
        ],
      ),
      
      // Meal Detail (Full Screen) - Shows logged foods for a meal type
      GoRoute(
        path: '/meal/:mealType',
        name: 'meal-detail',
        builder: (context, state) {
          final mealTypeStr = state.pathParameters['mealType']!;
          final mealType = MealType.values.firstWhere(
            (e) => e.toString().split('.').last == mealTypeStr,
            orElse: () => MealType.breakfast,
          );
          return MealDetailScreen(mealType: mealType);
        },
      ),
      
      // Food Logging (Full Screen)
      GoRoute(
        path: '/food-logging',
        name: 'food-logging',
        builder: (context, state) {
          final mealType = state.uri.queryParameters['mealType'];
          return FoodLoggingScreen(initialMealType: mealType);
        },
      ),
      
      // AI Camera (Full Screen)
      GoRoute(
        path: '/ai-camera',
        name: 'ai-camera',
        builder: (context, state) => const AICameraScreen(),
      ),
    ],
  );
});

