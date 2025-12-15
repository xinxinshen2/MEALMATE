import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';
import 'package:mealmate/data/models/dashboard_model.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/widgets/calorie_ring.dart';
import 'package:mealmate/presentation/widgets/macro_card.dart';
import 'package:mealmate/presentation/widgets/meal_timeline_card.dart';
import 'package:mealmate/presentation/screens/shopping_list/shopping_list_screen.dart';
import 'package:mealmate/presentation/widgets/loading/skeleton_loader.dart';
import 'package:mealmate/core/utils/unit_converter.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(dashboardSummaryProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: dashboardAsync.when(
        data: (dashboard) => _buildContent(context, ref, dashboard),
        loading: () => _buildLoadingState(isDark),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Failed to load data',
                style: AppTypography.headline.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => ref.refresh(dashboardSummaryProvider),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, DashboardSummary dashboard) {
    return RefreshIndicator.adaptive(
      onRefresh: () async {
        HapticFeedback.mediumImpact();
        ref.invalidate(dashboardSummaryProvider);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.md,
                  AppSpacing.pageHorizontal,
                  AppSpacing.sm,
                ),
                child: _buildHeader(context, ref),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal,
                vertical: AppSpacing.lg,
              ),
              child: _buildMainSection(context, ref, dashboard),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal,
                vertical: AppSpacing.lg,
              ),
              child: _buildStatsRow(context, ref, dashboard),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal,
                vertical: AppSpacing.lg,
              ),
              child: _buildMacrosRow(context, dashboard),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                14,
                AppSpacing.pageHorizontal,
                AppSpacing.md,
              ),
              child: _buildQuickActions(context, ref),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                28,
                AppSpacing.pageHorizontal,
                AppSpacing.lg,
              ),
              child: _buildMealsSection(context, dashboard),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = DateTime.now();
    final greeting = _getGreeting(now.hour);
    final profile = ref.watch(userProfileProvider);
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: AppTypography.largeTitle.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                  color: isDark ? AppColors.darkTextPrimary : const Color(0xFF2A2A2A),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                DateFormat('EEEE, MMMM d').format(now),
                style: AppTypography.callout.copyWith(
                  fontSize: 14,
                  color: isDark ? AppColors.darkTextSecondary : const Color(0xFF5A5A5A),
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            context.push('/settings/profile');
          },
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: profile.avatarUrl != null && profile.avatarUrl!.isNotEmpty
                ? ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: profile.avatarUrl!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => const CircularProgressIndicator(strokeWidth: 2),
                      errorWidget: (context, url, error) => const Icon(
                        Icons.person_rounded,
                        color: AppColors.primary,
                        size: 30,
                      ),
                    ),
                  )
                : const Icon(
                    Icons.person_rounded,
                    color: AppColors.primary,
                    size: 30,
                  ),
          ),
        ),
      ],
    );
  }

  String _getGreeting(int hour) {
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Widget _buildLoadingState(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(width: 200, height: 32),
                  const SizedBox(height: AppSpacing.sm),
                  SkeletonLoader(width: 150, height: 16),
                ],
              ),
              SkeletonLoader(
                width: 44,
                height: 44,
                borderRadius: BorderRadius.circular(22),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          SkeletonLoader(width: double.infinity, height: 300),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(child: SkeletonLoader(width: double.infinity, height: 120)),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: SkeletonLoader(width: double.infinity, height: 120)),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: SkeletonLoader(width: double.infinity, height: 120)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SkeletonLoader(width: double.infinity, height: 100),
        ],
      ),
    );
  }

  Widget _buildMainSection(BuildContext context, WidgetRef ref, DashboardSummary dashboard) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(appSettingsProvider);
    
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusLg,
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: Center(
              child: CalorieRing(
                consumed: dashboard.calories.consumed,
                goal: dashboard.calories.goal,
                remaining: dashboard.calories.remaining,
                percentage: dashboard.calories.percentComplete,
                size: 200,
                strokeWidth: 14,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(left: 26),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: _buildMealTimer(context, ref, isDark, settings),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: _buildWaterTimer(context, ref, dashboard, isDark, settings),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealTimer(BuildContext context, WidgetRef ref, bool isDark, AppSettings settings) {
    final now = DateTime.now();
    final currentTime = TimeOfDay.fromDateTime(now);
    
    TimeOfDay? breakfastTime = _parseTimeString(settings.mealReminderBreakfastTime);
    TimeOfDay? lunchTime = _parseTimeString(settings.mealReminderLunchTime);
    TimeOfDay? dinnerTime = _parseTimeString(settings.mealReminderDinnerTime);
    
    String nextMealName = 'No meal';
    String nextMealTime = '--:--';
    Color mealColor = AppColors.accent;
    double progress = 0.0;
    int minutesUntil = 0;
    
    if (settings.mealRemindersEnabled) {
      List<Map<String, dynamic>> meals = [];
      if (breakfastTime != null) {
        meals.add({'name': 'Breakfast', 'time': breakfastTime});
      }
      if (lunchTime != null) {
        meals.add({'name': 'Lunch', 'time': lunchTime});
      }
      if (dinnerTime != null) {
        meals.add({'name': 'Dinner', 'time': dinnerTime});
      }
      
      meals.sort((a, b) {
        final aMinutes = a['time'].hour * 60 + a['time'].minute;
        final bMinutes = b['time'].hour * 60 + b['time'].minute;
        return aMinutes.compareTo(bMinutes);
      });
      
      final currentMinutes = currentTime.hour * 60 + currentTime.minute;
      Map<String, dynamic>? nextMeal;
      
      for (var meal in meals) {
        final mealMinutes = meal['time'].hour * 60 + meal['time'].minute;
        if (mealMinutes > currentMinutes) {
          nextMeal = meal;
          break;
        }
      }
      
      if (nextMeal == null && meals.isNotEmpty) {
        nextMeal = meals[0];
      }
      
      if (nextMeal != null) {
        nextMealName = nextMeal['name'];
        final time = nextMeal['time'] as TimeOfDay;
        
        final mealMinutes = time.hour * 60 + time.minute;
        if (mealMinutes > currentMinutes) {
          minutesUntil = mealMinutes - currentMinutes;
        } else {
          minutesUntil = (24 * 60 - currentMinutes) + mealMinutes;
        }
        
        if (minutesUntil >= 60) {
          final hours = minutesUntil ~/ 60;
          final mins = minutesUntil % 60;
          nextMealTime = '${hours}h ${mins}m';
        } else {
          nextMealTime = '${minutesUntil}m';
        }
        
        progress = (1 - (minutesUntil / 240.0).clamp(0.0, 1.0));
      }
    }
    
    return _buildTimerRing(
      size: 120,
      progress: progress,
      color: mealColor,
      centerText: nextMealTime,
      label: nextMealName,
      isDark: isDark,
      strokeWidth: 8,
      backgroundColorOpacity: 0.14,
    );
  }

  Widget _buildWaterTimer(BuildContext context, WidgetRef ref, DashboardSummary dashboard, bool isDark, AppSettings settings) {
    final consumed = dashboard.water.consumed;
    final goal = dashboard.water.goal;
    final percentage = goal > 0 ? (consumed / goal).clamp(0.0, 1.0) : 0.0;
    
    final now = DateTime.now();
    final intervalHours = settings.waterReminderInterval;
    final intervalMinutes = intervalHours * 60;
    
    final currentMinutes = now.hour * 60 + now.minute;
    final startHour = 8;
    final endHour = 22;
    
    int minutesUntilNextReminder = 0;
    if (now.hour < startHour) {
      minutesUntilNextReminder = (startHour * 60) - currentMinutes;
    } else if (now.hour >= endHour) {
      minutesUntilNextReminder = (24 * 60 - currentMinutes) + (startHour * 60);
    } else {
      final minutesSinceStart = currentMinutes - (startHour * 60);
      final intervalsPassed = minutesSinceStart ~/ intervalMinutes;
      final nextReminderMinutes = (startHour * 60) + ((intervalsPassed + 1) * intervalMinutes);
      
      if (nextReminderMinutes > (endHour * 60)) {
        minutesUntilNextReminder = (24 * 60 - currentMinutes) + (startHour * 60);
      } else {
        minutesUntilNextReminder = nextReminderMinutes - currentMinutes;
      }
    }
    
    String timeText;
    if (minutesUntilNextReminder >= 60) {
      final hours = minutesUntilNextReminder ~/ 60;
      final mins = minutesUntilNextReminder % 60;
      timeText = '${hours}h ${mins}m';
    } else {
      timeText = '${minutesUntilNextReminder}m';
    }
    
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.push('/water');
      },
      child: _buildTimerRing(
        size: 120,
        progress: percentage,
        color: AppColors.water,
        centerText: timeText,
        label: 'Hydrate',
        isDark: isDark,
        strokeWidth: 8,
        backgroundColorOpacity: 0.135,
      ),
    );
  }

  Widget _buildTimerRing({
    required double size,
    required double progress,
    required Color color,
    required String centerText,
    required String label,
    required bool isDark,
    double strokeWidth = 14,
    double? backgroundColorOpacity,
  }) {

    final opacity = backgroundColorOpacity ?? 0.135;
    final backgroundColor = isDark 
        ? AppColors.darkInputBackground 
        : color.withOpacity(opacity); 
    
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background ring - lighter shade of same color
            CustomPaint(
              size: Size(size, size),
              painter: _SimpleRingPainter(
                progress: 1.0,
                strokeWidth: strokeWidth,
                color: backgroundColor,
              ),
            ),

            CustomPaint(
              size: Size(size, size),
              painter: _SimpleRingPainter(
                progress: progress.clamp(0.0, 1.0),
                strokeWidth: strokeWidth,
                color: color,
              ),
            ),

            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  centerText,
                  style: AppTypography.statsSmall.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : const Color(0xFF2A2A2A),
                    fontWeight: FontWeight.w500,
                    fontSize: 17,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: AppTypography.caption2.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : const Color(0xFF2A2A2A),
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, WidgetRef ref, DashboardSummary dashboard) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(appSettingsProvider);
    final consumed = dashboard.water.consumed;
    final goal = dashboard.water.goal;
    final remaining = (goal - consumed).clamp(0, goal);
    
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            'Consumed',
            '${dashboard.calories.consumed}',
            'kcal',
            isDark,
          ),
        ),
        const SizedBox(width: AppSpacing.md), // 16px spacing
        Expanded(
          child: _buildStatCard(
            context,
            'Remaining',
            '${dashboard.calories.remaining}',
            'kcal',
            isDark,
          ),
        ),
        const SizedBox(width: AppSpacing.md), // 16px spacing
        Expanded(
          child: _buildStatCard(
            context,
            'Goal',
            '${dashboard.calories.goal}',
            'kcal',
            isDark,
          ),
        ),
        const SizedBox(width: AppSpacing.md), 
        Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              context.push('/water');
            },
            child: _buildStatCard(
              context,
              'Hydration',
              UnitConverter.formatVolume(remaining, settings.units),
              UnitConverter.getVolumeUnit(settings.units),
              isDark,
            ),
          ),
        ),
      ],
    );
  }

  TimeOfDay? _parseTimeString(String timeString) {
    try {
      final parts = timeString.split(':');
      if (parts.length == 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        return TimeOfDay(hour: hour, minute: minute);
      }
    } catch (e) {
      print('Error parsing time string: $e');
    }
    return null;
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    String unit,
    bool isDark,
  ) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: 96, 
      ),
      padding: const EdgeInsets.all(AppSpacing.md), 
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkInputBackground : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            value,
            style: AppTypography.statsSmall.copyWith(
              color: isDark ? AppColors.darkTextPrimary : const Color(0xFF2A2A2A),
              fontWeight: FontWeight.w500,
              fontSize: 20,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs), 
          Text(
            unit,
            style: AppTypography.caption1.copyWith(
              color: isDark ? AppColors.darkTextSecondary : const Color(0xFF5A5A5A),
              fontWeight: FontWeight.w400,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs), 
          Text(
            label,
            style: AppTypography.caption2.copyWith(
              color: isDark ? AppColors.darkTextTertiary : const Color(0xFF7A7A7A),
              fontWeight: FontWeight.w500,
              fontSize: 12, 
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildMacrosRow(BuildContext context, dashboard) {
    return Row(
      children: [
        Expanded(
          child: MacroCard(
            label: 'Protein',
            value: dashboard.macros.protein.consumed,
            goal: dashboard.macros.protein.goal,
            unit: 'g',
            color: AppColors.protein,
            icon: Icons.restaurant_outlined,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: MacroCard(
            label: 'Carbs',
            value: dashboard.macros.carbs.consumed,
            goal: dashboard.macros.carbs.goal,
            unit: 'g',
            color: AppColors.carbs,
            icon: Icons.eco_outlined,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: MacroCard(
            label: 'Fat',
            value: dashboard.macros.fat.consumed,
            goal: dashboard.macros.fat.goal,
            unit: 'g',
            color: AppColors.fat,
            icon: Icons.water_drop_outlined,
          ),
        ),
      ],
    );
  }


  Widget _buildMealsSection(BuildContext context, dashboard) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Today's Meals",
          style: AppTypography.title2.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.darkTextPrimary : const Color(0xFF2A2A2A),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Ultra-light gray divider for section separation
        Divider(
          height: 1,
          thickness: 1,
          color: isDark 
              ? AppColors.darkDivider.withOpacity(0.3) 
              : const Color(0xFFE4E0DA),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.surface,
            borderRadius: AppSpacing.borderRadiusMd,
            boxShadow: isDark ? null : [
              BoxShadow(
                color: Colors.black.withAlpha(4),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              for (var i = 0; i < dashboard.meals.length; i++) ...[
                MealTimelineCard(
                  meal: dashboard.meals[i],
                  onTap: () {
                    HapticFeedback.lightImpact();
                    try {
                      final meal = dashboard.meals[i];
                      final mealTypeName = meal.mealType.toString().split('.').last;
                      context.push('/meal/$mealTypeName');
                    } catch (e) {
                      print('Error navigating to meal detail: $e');
                      // Fallback: navigate to food logging
                      final meal = dashboard.meals[i];
                      final mealTypeName = meal.mealType.toString().split('.').last;
                      context.push('/food-logging?mealType=$mealTypeName');
                    }
                  },
                ),
                if (i < dashboard.meals.length - 1)
                  Divider(
                    height: 1,
                    indent: 56,
                    color: isDark ? AppColors.darkDivider : AppColors.separator,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final shoppingListAsync = ref.watch(shoppingListProvider);

    return shoppingListAsync.when(
      data: (items) {
        final shoppingListCount = items.length;

        return Row(
          children: [
            // Shopping List Card
            Expanded(
              child: _buildQuickActionCard(
                context,
                isDark,
                icon: Icons.shopping_cart_outlined,
                title: 'Shopping List',
                subtitle: shoppingListCount > 0
                    ? '$shoppingListCount items'
                    : 'All done!',
                color: shoppingListCount > 0 ? AppColors.warning : AppColors.success,
                onTap: () => context.push('/shopping-list'),
                badge: shoppingListCount > 0 ? shoppingListCount : null,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            // Pantry Card
            Expanded(
              child: _buildQuickActionCard(
                context,
                isDark,
                icon: Icons.kitchen_outlined,
                title: 'My Pantry',
                subtitle: 'Ingredients',
                color: AppColors.primary,
                onTap: () => context.push('/pantry'),
              ),
            ),
          ],
        );
      },
      loading: () => Row(
        children: [
          Expanded(child: _buildQuickActionCard(
            context,
            isDark,
            icon: Icons.shopping_cart_outlined,
            title: 'Shopping List',
            subtitle: 'Loading...',
            color: AppColors.primary,
            onTap: () => context.push('/shopping-list'),
          )),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: _buildQuickActionCard(
            context,
            isDark,
            icon: Icons.kitchen_outlined,
            title: 'My Pantry',
            subtitle: 'Ingredients',
            color: AppColors.primary,
            onTap: () => context.push('/pantry'),
          )),
        ],
      ),
      error: (_, __) => Row(
        children: [
          Expanded(child: _buildQuickActionCard(
            context,
            isDark,
            icon: Icons.shopping_cart_outlined,
            title: 'Shopping List',
            subtitle: 'Error',
            color: AppColors.primary,
            onTap: () => context.push('/shopping-list'),
          )),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: _buildQuickActionCard(
            context,
            isDark,
            icon: Icons.kitchen_outlined,
            title: 'My Pantry',
            subtitle: 'Ingredients',
            color: AppColors.primary,
            onTap: () => context.push('/pantry'),
          )),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    int? badge,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: AppSpacing.borderRadiusMd,
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: AppColors.primary,
                  size: 22,
                ),
                if (badge != null && badge > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: AppSpacing.borderRadiusFull,
                    ),
                    child: Text(
                      '$badge',
                      style: AppTypography.caption2.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: AppTypography.headline.copyWith(
                fontSize: 14,
                color: isDark ? AppColors.darkTextPrimary : const Color(0xFF2A2A2A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTypography.caption1.copyWith(
                fontSize: 12,
                color: isDark ? AppColors.darkTextSecondary : const Color(0xFF5A5A5A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SimpleRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;

  _SimpleRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (progress >= 1.0) {
      canvas.drawCircle(center, radius, paint);
    } else {
      final sweepAngle = 2 * math.pi * progress;
      canvas.drawArc(
        rect,
        -math.pi / 2,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SimpleRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
