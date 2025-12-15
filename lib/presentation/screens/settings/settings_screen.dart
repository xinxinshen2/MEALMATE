import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';
import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/presentation/widgets/buttons/action_button_bar.dart';
import 'package:mealmate/core/theme/dialog_theme.dart' as app_dialog;
import 'package:mealmate/core/utils/unit_converter.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = ref.watch(userProfileProvider);
    final goals = ref.watch(healthGoalsProvider);
    final settings = ref.watch(appSettingsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Large Title App Bar
          SliverAppBar(
            expandedHeight: 110,
            floating: true,
            pinned: true,
            backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(
                left: AppSpacing.pageHorizontal,
                bottom: 16,
              ),
              title: Text(
                'Profile',
                style: AppTypography.largeTitle.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
            ),
          ),

          // Profile header
          SliverToBoxAdapter(
            child: _buildProfileHeader(context, profile, isDark),
          ),

          // Settings sections
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Goals section
                  _buildSectionTitle('Goals', isDark),
                  const SizedBox(height: AppSpacing.sm),
                  _buildSettingsGroup(context, isDark, [
                    _SettingsItem(
                      icon: Icons.flag_rounded,
                      iconColor: AppColors.primary,
                      title: 'Daily Calorie Goal',
                      value: '${goals.calorieGoal} kcal',
                      onTap: () => context.push('/settings/goals'),
                    ),
                    _SettingsItem(
                      icon: Icons.water_drop_rounded,
                      iconColor: AppColors.water,
                      title: 'Water Goal',
                      value: UnitConverter.formatVolume(goals.waterGoal, settings.units),
                      onTap: () => context.push('/settings/goals'),
                    ),
                    _SettingsItem(
                      icon: Icons.monitor_weight_rounded,
                      iconColor: AppColors.calories,
                      title: 'Target Weight',
                      value: UnitConverter.formatWeight(goals.targetWeight, settings.units),
                      onTap: () => context.push('/settings/goals'),
                    ),
                  ]),
                  
                  const SizedBox(height: AppSpacing.lg),

                  // Reminders section
                  _buildSectionTitle('Reminders', isDark),
                  const SizedBox(height: AppSpacing.sm),
                  _buildSettingsGroup(context, isDark, [
                    _SettingsItem(
                      icon: Icons.notifications_rounded,
                      iconColor: AppColors.error,
                      title: 'Notifications',
                      trailing: _buildSwitch(
                        settings.notificationsEnabled,
                        (value) {
                          HapticFeedback.lightImpact();
                          ref.read(appSettingsProvider.notifier).toggleNotifications(value);
                        },
                      ),
                    ),
                    _SettingsItem(
                      icon: Icons.restaurant_rounded,
                      iconColor: AppColors.breakfastColor,
                      title: 'Meal Reminders',
                      value: settings.mealRemindersEnabled 
                          ? '${settings.mealReminderBreakfastTime}, ${settings.mealReminderLunchTime}, ${settings.mealReminderDinnerTime}'
                          : 'Off',
                      onTap: () {
                        if (settings.mealRemindersEnabled) {
                          _showMealReminderTimeDialog(context, ref, settings, isDark);
                        } else {
                          // If disabled, toggle it on first
                          ref.read(appSettingsProvider.notifier).toggleMealReminders(true);
                        }
                      },
                    ),
                    _SettingsItem(
                      icon: Icons.water_drop_outlined,
                      iconColor: AppColors.water,
                      title: 'Water Reminders',
                      value: 'Every ${settings.waterReminderInterval} hours',
                      onTap: () => _showWaterReminderDialog(context, ref, settings.waterReminderInterval, isDark),
                    ),
                  ]),

                  const SizedBox(height: AppSpacing.lg),

                  // Shopping & Pantry section
                  _buildSectionTitle('Shopping & Pantry', isDark),
                  const SizedBox(height: AppSpacing.sm),
                  _buildSettingsGroup(context, isDark, [
                    _SettingsItem(
                      icon: Icons.shopping_cart_rounded,
                      iconColor: AppColors.primary,
                      title: 'Shopping List',
                      value: 'Missing ingredients',
                      onTap: () => context.push('/shopping-list'),
                    ),
                    _SettingsItem(
                      icon: Icons.kitchen_rounded,
                      iconColor: AppColors.success,
                      title: 'My Pantry',
                      value: 'Ingredients inventory',
                      onTap: () => context.push('/pantry'),
                    ),
                  ]),

                  const SizedBox(height: AppSpacing.lg),

                  // Preferences section
                  _buildSectionTitle('Preferences', isDark),
                  const SizedBox(height: AppSpacing.sm),
                  _buildSettingsGroup(context, isDark, [
                    _SettingsItem(
                      icon: Icons.straighten_rounded,
                      iconColor: AppColors.fat,
                      title: 'Units',
                      value: settings.units,
                      onTap: () => _showUnitsDialog(context, ref, settings.units, isDark),
                    ),
                    _SettingsItem(
                      icon: Icons.dark_mode_rounded,
                      iconColor: AppColors.dinnerColor,
                      title: 'Dark Mode',
                      trailing: _buildSwitch(
                        settings.darkModeEnabled,
                        (value) {
                          HapticFeedback.lightImpact();
                          ref.read(appSettingsProvider.notifier).toggleDarkMode(value);
                        },
                      ),
                    ),
                  ]),

                  const SizedBox(height: AppSpacing.lg),

                  // About section
                  _buildSectionTitle('About', isDark),
                  const SizedBox(height: AppSpacing.sm),
                  _buildSettingsGroup(context, isDark, [
                    _SettingsItem(
                      icon: Icons.info_outline_rounded,
                      iconColor: AppColors.water,
                      title: 'About MealMate',
                      onTap: () => _showAboutDialog(context, isDark),
                    ),
                    _SettingsItem(
                      icon: Icons.privacy_tip_outlined,
                      iconColor: AppColors.primary,
                      title: 'Privacy Policy',
                      onTap: () => _showPrivacyPolicy(context, isDark),
                    ),
                  ]),

                  const SizedBox(height: AppSpacing.lg),

                  // Sign Out section
                  _buildSignOutButton(context, ref, isDark),

                  const SizedBox(height: AppSpacing.xl),

                  // Version
                  Center(
                    child: Text(
                      'Version 1.0.0',
                      style: AppTypography.caption1.copyWith(
                        color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserProfile profile, bool isDark) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        context.push('/settings/profile');
      },
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.pageHorizontal),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: AppSpacing.borderRadiusMd,
          boxShadow: isDark ? null : [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 64,
              height: 64,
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
                          size: 32,
                        ),
                      ),
                    )
                  : const Icon(
                Icons.person_rounded,
                color: AppColors.primary,
                size: 32,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            
            // User info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.name,
                    style: AppTypography.title3.copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    profile.email,
                    style: AppTypography.subhead.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // BMI Display
                  _buildBMIBadge(profile.bmi, isDark),
                ],
              ),
            ),
            
            // Arrow
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.sm),
      child: Text(
        title.toUpperCase(),
        style: AppTypography.caption1.copyWith(
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(
    BuildContext context,
    bool isDark,
    List<_SettingsItem> items,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            _buildSettingsRow(context, items[i], isDark),
            if (i < items.length - 1)
              Divider(
                height: 1,
                indent: 56,
                color: isDark ? AppColors.darkDivider : AppColors.separator,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildSettingsRow(
    BuildContext context,
    _SettingsItem item,
    bool isDark,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: AppSpacing.borderRadiusMd,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 4,
          ),
          child: Row(
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: item.iconColor.withAlpha(26),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Icon(
                  item.icon,
                  color: item.iconColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              
              // Title
              Expanded(
                child: Text(
                  item.title,
                  style: AppTypography.body.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
              ),
              
              // Value or trailing widget
              if (item.trailing != null)
                item.trailing!
              else if (item.value != null)
                Text(
                  item.value!,
                  style: AppTypography.subhead.copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                  ),
                ),
              
              // Arrow (if tappable and no trailing widget)
              if (item.onTap != null && item.trailing == null) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                  size: 20,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitch(bool value, ValueChanged<bool> onChanged) {
    return Switch.adaptive(
      value: value,
      onChanged: onChanged,
      activeColor: AppColors.primary,
    );
  }

  void _showUnitsDialog(BuildContext context, WidgetRef ref, String currentUnit, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Text(
          'Units',
          style: AppTypography.title2.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildUnitOption(context, ref, 'Metric', 'kg, cm, ml', currentUnit, isDark),
              const SizedBox(height: AppSpacing.sm),
              _buildUnitOption(context, ref, 'Imperial', 'lb, ft, oz', currentUnit, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUnitOption(
    BuildContext context,
    WidgetRef ref,
    String unit,
    String description,
    String currentUnit,
    bool isDark,
  ) {
    final isSelected = currentUnit == unit;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        ref.read(appSettingsProvider.notifier).updateUnits(unit);
        Navigator.pop(context);
        EnhancedSnackBar.showSuccess(
          context,
          message: 'Units changed to $unit',
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppColors.primary.withAlpha(26) 
              : (isDark ? AppColors.darkInputBackground : AppColors.inputBackground),
          borderRadius: AppSpacing.borderRadiusSm,
          border: isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    unit,
                    style: AppTypography.headline.copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    description,
                    style: AppTypography.caption1.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  void _showMealReminderTimeDialog(BuildContext context, WidgetRef ref, AppSettings settings, bool isDark) {
    TimeOfDay _parseTimeString(String timeString) {
      final parts = timeString.split(':');
      if (parts.length == 2) {
        final hour = int.tryParse(parts[0]) ?? 8;
        final minute = int.tryParse(parts[1]) ?? 0;
        return TimeOfDay(hour: hour, minute: minute);
      }
      return const TimeOfDay(hour: 8, minute: 0);
    }

    TimeOfDay breakfastTime = _parseTimeString(settings.mealReminderBreakfastTime);
    TimeOfDay lunchTime = _parseTimeString(settings.mealReminderLunchTime);
    TimeOfDay dinnerTime = _parseTimeString(settings.mealReminderDinnerTime);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusLg,
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          title: Text(
            'Meal Reminder Times',
            style: AppTypography.title2.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.85,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTimeSelectorInDialog(
                  label: 'Breakfast',
                  icon: Icons.wb_sunny_rounded,
                  iconColor: AppColors.breakfastColor,
                  time: breakfastTime,
                  isDark: isDark,
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: breakfastTime,
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(
                              primary: AppColors.primary,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setDialogState(() => breakfastTime = picked);
                      HapticFeedback.selectionClick();
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildTimeSelectorInDialog(
                  label: 'Lunch',
                  icon: Icons.lunch_dining_rounded,
                  iconColor: AppColors.lunchColor,
                  time: lunchTime,
                  isDark: isDark,
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: lunchTime,
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(
                              primary: AppColors.primary,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setDialogState(() => lunchTime = picked);
                      HapticFeedback.selectionClick();
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                _buildTimeSelectorInDialog(
                  label: 'Dinner',
                  icon: Icons.dinner_dining_rounded,
                  iconColor: AppColors.dinnerColor,
                  time: dinnerTime,
                  isDark: isDark,
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: dinnerTime,
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: ColorScheme.light(
                              primary: AppColors.primary,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setDialogState(() => dinnerTime = picked);
                      HapticFeedback.selectionClick();
                    }
                  },
                ),
                ],
              ),
            ),
          ),
          actions: [
            DialogActions(
              cancelLabel: 'Cancel',
              primaryLabel: 'Save',
              onCancel: () => Navigator.pop(context),
              onPrimary: () {
                HapticFeedback.mediumImpact();
                ref.read(appSettingsProvider.notifier).updateMealReminderTimes(
                  breakfastTime: '${breakfastTime.hour.toString().padLeft(2, '0')}:${breakfastTime.minute.toString().padLeft(2, '0')}',
                  lunchTime: '${lunchTime.hour.toString().padLeft(2, '0')}:${lunchTime.minute.toString().padLeft(2, '0')}',
                  dinnerTime: '${dinnerTime.hour.toString().padLeft(2, '0')}:${dinnerTime.minute.toString().padLeft(2, '0')}',
                );
                Navigator.pop(context);
                EnhancedSnackBar.showSuccess(
                  context,
                  message: 'Meal reminder times updated',
                );
              },
              isDark: isDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSelectorInDialog({
    required String label,
    required IconData icon,
    required Color iconColor,
    required TimeOfDay time,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppSpacing.borderRadiusMd,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
          borderRadius: AppSpacing.borderRadiusMd,
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Text(
                label,
                style: AppTypography.headline.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
              style: AppTypography.title3.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  void _showWaterReminderDialog(BuildContext context, WidgetRef ref, int currentInterval, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Text(
          'Water Reminder',
          style: AppTypography.title2.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [1, 2, 3, 4].map((hours) {
              final isSelected = currentInterval == hours;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref.read(appSettingsProvider.notifier).updateWaterReminderInterval(hours);
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? AppColors.water.withAlpha(26) 
                          : (isDark ? AppColors.darkInputBackground : AppColors.inputBackground),
                      borderRadius: AppSpacing.borderRadiusSm,
                      border: isSelected ? Border.all(color: AppColors.water, width: 2) : null,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.water_drop_rounded,
                          color: isSelected ? AppColors.water : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'Every $hours ${hours == 1 ? 'hour' : 'hours'}',
                            style: AppTypography.headline.copyWith(
                              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(Icons.check_circle_rounded, color: AppColors.water),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(26),
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: const Icon(Icons.restaurant_menu_rounded, color: AppColors.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              'MealMate',
              style: AppTypography.title2.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Intelligent Diet & Health Companion',
                style: AppTypography.headline.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'MealMate helps you track your daily nutrition, water intake, and provides AI-powered insights for a healthier lifestyle.',
                style: AppTypography.subhead.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Version 1.0.0',
                style: AppTypography.caption1.copyWith(
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Text(
          'Privacy Policy',
          style: AppTypography.title2.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPrivacySection('Data Collection', 
                  'We collect nutrition and health data you input to provide personalized recommendations.', isDark),
                const SizedBox(height: AppSpacing.md),
                _buildPrivacySection('Data Storage', 
                  'Your data is stored securely and encrypted. We never sell your personal information.', isDark),
                const SizedBox(height: AppSpacing.md),
                _buildPrivacySection('Third Parties', 
                  'We may use third-party services for analytics to improve the app experience.', isDark),
                const SizedBox(height: AppSpacing.md),
                _buildPrivacySection('Your Rights', 
                  'You can request deletion of your data at any time through the app settings.', isDark),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySection(String title, String content, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.headline.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          content,
          style: AppTypography.subhead.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildBMIBadge(double bmi, bool isDark) {
    if (bmi <= 0) return const SizedBox.shrink();
    
    Color bmiColor;
    
    if (bmi < 18.5) {
      bmiColor = AppColors.info;
    } else if (bmi < 25) {
      bmiColor = AppColors.success;
    } else if (bmi < 30) {
      bmiColor = AppColors.warning;
    } else {
      bmiColor = AppColors.error;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bmiColor.withAlpha(26),
        borderRadius: AppSpacing.borderRadiusSm,
        border: Border.all(color: bmiColor.withAlpha(51), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.analytics_rounded,
            size: 12,
            color: bmiColor,
          ),
          const SizedBox(width: 4),
          Text(
            'BMI: ${bmi.toStringAsFixed(1)}',
            style: AppTypography.caption1.copyWith(
              color: bmiColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignOutButton(BuildContext context, WidgetRef ref, bool isDark) {
    return GestureDetector(
      onTap: () => _showSignOutDialog(context, ref, isDark),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: AppSpacing.borderRadiusMd,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.error.withAlpha(26),
                borderRadius: AppSpacing.borderRadiusSm,
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: AppColors.error,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                'Sign Out',
                style: AppTypography.body.copyWith(
                  color: AppColors.error,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showSignOutDialog(BuildContext context, WidgetRef ref, bool isDark) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Text(
          'Sign Out',
          style: AppTypography.title2.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(dialogContext),
          child: Text(
            'Are you sure you want to sign out of your account?',
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Cancel',
            primaryLabel: 'Sign Out',
            onCancel: () => Navigator.pop(dialogContext),
            onPrimary: () async {
              HapticFeedback.mediumImpact();
              Navigator.pop(dialogContext);
              
              try {
                final result = await SupabaseService.signOut();
                
                if (result.success) {
                  // Clear local user preferences
                  final prefs = ref.read(userPreferencesProvider);
                  await prefs.clearUserData();
                  
                  // Invalidate all providers to clear state
                  ref.invalidate(userProfileProvider);
                  ref.invalidate(healthGoalsProvider);
                  ref.invalidate(dashboardSummaryProvider);
                  
                  if (context.mounted) {
                    context.go('/login');
                  }
                } else {
                  // Show error if sign out failed
                  if (context.mounted) {
                    EnhancedSnackBar.showError(
                      context,
                      message: result.errorMessage ?? 'Failed to sign out',
                    );
                  }
                }
              } catch (e) {
                // Show error if sign out failed
                if (context.mounted) {
                  EnhancedSnackBar.showError(
                    context,
                    message: 'Error signing out: $e',
                  );
                }
              }
            },
            isDestructive: true,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

class _SettingsItem {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  _SettingsItem({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.value,
    this.trailing,
    this.onTap,
  });
}
