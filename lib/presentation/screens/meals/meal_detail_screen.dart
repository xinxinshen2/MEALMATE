import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/data/models/food_model.dart';
import 'package:mealmate/data/repositories/food_repository.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/widgets/loading/skeleton_loader.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/presentation/widgets/buttons/action_button_bar.dart';
import 'package:mealmate/core/theme/dialog_theme.dart' as app_dialog;
import 'package:uuid/uuid.dart';

// Provider for food entries by meal type
final mealEntriesProvider = FutureProvider.autoDispose.family<List<FoodEntry>, MealType>((ref, mealType) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId.isEmpty) return [];
  
  final foodRepo = FoodRepository();
  final today = DateTime.now();
  return await foodRepo.getFoodEntriesByMealType(userId, today, mealType);
});

class MealDetailScreen extends ConsumerWidget {
  final MealType mealType;

  const MealDetailScreen({
    super.key,
    required this.mealType,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mealEntriesAsync = ref.watch(mealEntriesProvider(mealType));
    final mealInfo = _getMealInfo(mealType);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        title: Row(
          children: [
            Text(
              mealInfo.emoji,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              mealInfo.name,
              style: AppTypography.headline.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
      body: mealEntriesAsync.when(
        data: (entries) {
          final totalCalories = entries.fold<int>(0, (sum, entry) => sum + entry.calories);
          final totalProtein = entries.fold<double>(0, (sum, entry) => sum + entry.proteinG);
          final totalCarbs = entries.fold<double>(0, (sum, entry) => sum + entry.carbsG);
          final totalFat = entries.fold<double>(0, (sum, entry) => sum + entry.fatG);

          return CustomScrollView(
            slivers: [
              // Summary Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                  child: Container(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total',
                          style: AppTypography.title3.copyWith(
                            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatItem(
                              'Calories',
                              '$totalCalories',
                              mealInfo.color,
                              isDark,
                            ),
                            _buildStatItem(
                              'Protein',
                              '${totalProtein.toStringAsFixed(1)}g',
                              AppColors.primary,
                              isDark,
                            ),
                            _buildStatItem(
                              'Carbs',
                              '${totalCarbs.toStringAsFixed(1)}g',
                              AppColors.secondary,
                              isDark,
                            ),
                            _buildStatItem(
                              'Fat',
                              '${totalFat.toStringAsFixed(1)}g',
                              AppColors.accent,
                              isDark,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Food Entries List
              if (entries.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant_outlined,
                          size: 64,
                          color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          'No items logged yet',
                          style: AppTypography.title3.copyWith(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Add your first item below',
                          style: AppTypography.body.copyWith(
                            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final entry = entries[index];
                        return _buildFoodEntryItem(context, ref, entry, isDark);
                      },
                      childCount: entries.length,
                    ),
                  ),
                ),

              // Add Food Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.lg),
                      Divider(
                        color: isDark ? AppColors.darkDivider : AppColors.separator,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Add Food',
                        style: AppTypography.title2.copyWith(
                          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: _buildAddOption(
                              context,
                              isDark,
                              icon: Icons.search,
                              label: 'Search',
                              color: AppColors.primary,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                final mealTypeName = mealType.toString().split('.').last;
                                context.push('/food-logging?mealType=$mealTypeName');
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: _buildAddOption(
                              context,
                              isDark,
                              icon: Icons.camera_alt,
                              label: 'AI Scan',
                              color: AppColors.secondary,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                context.push('/ai-camera');
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: _buildAddOption(
                              context,
                              isDark,
                              icon: Icons.edit,
                              label: 'Manual',
                              color: AppColors.accent,
                              onTap: () {
                                HapticFeedback.lightImpact();
                                _showManualEntrySheet(context, ref, isDark);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.pageHorizontal),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: SkeletonList(itemCount: 3, isHorizontal: true),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Failed to load entries',
                style: AppTypography.headline.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => ref.refresh(mealEntriesProvider(mealType)),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color, bool isDark) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.title3.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.caption1.copyWith(
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildFoodEntryItem(
    BuildContext context,
    WidgetRef ref,
    FoodEntry entry,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: _getMealInfo(mealType).color.withAlpha(26),
            borderRadius: AppSpacing.borderRadiusSm,
          ),
          child: Icon(
            Icons.restaurant,
            color: _getMealInfo(mealType).color,
          ),
        ),
        title: Text(
          entry.displayName,
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        subtitle: entry.notes != null && entry.notes!.isNotEmpty
            ? Text(
                entry.notes!,
                style: AppTypography.caption1.copyWith(
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
              )
            : Text(
                DateFormat('HH:mm').format(entry.loggedAt),
                style: AppTypography.caption1.copyWith(
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
              ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${entry.calories}',
                  style: AppTypography.title3.copyWith(
                    color: _getMealInfo(mealType).color,
                  ),
                ),
                Text(
                  'kcal',
                  style: AppTypography.caption2.copyWith(
                    color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              icon: Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error,
                size: 20,
              ),
              onPressed: () => _showDeleteConfirmation(context, ref, entry, isDark),
              tooltip: 'Delete',
            ),
          ],
        ),
        onTap: () {
          // Could show edit dialog in the future
        },
      ),
    );
  }

  Widget _buildAddOption(
    BuildContext context,
    bool isDark, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(
            color: color.withAlpha(77),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.caption1.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showManualEntrySheet(BuildContext context, WidgetRef ref, bool isDark) {
    final nameController = TextEditingController();
    final caloriesController = TextEditingController();
    final proteinController = TextEditingController();
    final carbsController = TextEditingController();
    final fatController = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: AppSpacing.pageHorizontal,
          right: AppSpacing.pageHorizontal,
          top: AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkDivider : AppColors.separator,
                  borderRadius: AppSpacing.borderRadiusFull,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Manual Entry',
              style: AppTypography.title2.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Food Name',
                hintText: 'e.g., Grilled Chicken',
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: caloriesController,
              decoration: InputDecoration(
                labelText: 'Calories',
                hintText: 'e.g., 250',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: proteinController,
                    decoration: InputDecoration(
                      labelText: 'Protein (g)',
                      hintText: '0',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: carbsController,
                    decoration: InputDecoration(
                      labelText: 'Carbs (g)',
                      hintText: '0',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: fatController,
                    decoration: InputDecoration(
                      labelText: 'Fat (g)',
                      hintText: '0',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final name = nameController.text.trim();
                  final calories = int.tryParse(caloriesController.text) ?? 0;
                  final protein = double.tryParse(proteinController.text) ?? 0;
                  final carbs = double.tryParse(carbsController.text) ?? 0;
                  final fat = double.tryParse(fatController.text) ?? 0;

                  if (name.isEmpty) {
                    EnhancedSnackBar.showWarning(
                      context,
                      message: 'Please enter a food name',
                    );
                    return;
                  }

                  // Show confirmation dialog
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
                      shape: app_dialog.AppDialogTheme.shape,
                      titlePadding: app_dialog.AppDialogTheme.titlePadding,
                      contentPadding: app_dialog.AppDialogTheme.contentPadding,
                      actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
                      title: Row(
                        children: [
                          Icon(
                            Icons.edit_rounded,
                            color: AppColors.primary,
                            size: 24,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Add Food',
                              style: AppTypography.title2.copyWith(
                                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                              ),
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
                              'Add "$name" to ${_getMealInfo(mealType).name}?',
                              style: AppTypography.body.copyWith(
                                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
                                borderRadius: AppSpacing.borderRadiusSm,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildStatItem('Calories', '$calories', _getMealInfo(mealType).color, isDark),
                                  if (protein > 0) _buildStatItem('Protein', '${protein.toStringAsFixed(1)}g', AppColors.primary, isDark),
                                  if (carbs > 0) _buildStatItem('Carbs', '${carbs.toStringAsFixed(1)}g', AppColors.secondary, isDark),
                                  if (fat > 0) _buildStatItem('Fat', '${fat.toStringAsFixed(1)}g', AppColors.accent, isDark),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        DialogActions(
                          cancelLabel: 'Cancel',
                          primaryLabel: 'Add',
                          onCancel: () => Navigator.pop(dialogContext, false),
                          onPrimary: () => Navigator.pop(dialogContext, true),
                          isDark: isDark,
                        ),
                      ],
                    ),
                  );

                  if (confirmed != true) return;

                  final userId = ref.read(currentUserIdProvider);
                  final addFoodEntry = ref.read(addFoodEntryProvider);

                  final entry = FoodEntry(
                    id: const Uuid().v4(),
                    userId: userId,
                    mealType: mealType,
                    servingQuantity: 1.0,
                    calories: calories,
                    proteinG: protein,
                    carbsG: carbs,
                    fatG: fat,
                    customFoodName: name,
                    loggedAt: DateTime.now(),
                    createdAt: DateTime.now(),
                  );

                  await addFoodEntry(entry);
                  ref.invalidate(mealEntriesProvider(mealType));
                  ref.invalidate(dashboardSummaryProvider);

                  Navigator.pop(context);
                  EnhancedSnackBar.showSuccess(
                    context,
                    message: 'Added $name to ${_getMealInfo(mealType).name}',
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                ),
                child: const Text('Add'),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    WidgetRef ref,
    FoodEntry entry,
    bool isDark,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Row(
          children: [
            Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Delete Entry',
                style: AppTypography.title2.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: Text(
            'Are you sure you want to delete "${entry.displayName}"?',
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Cancel',
            primaryLabel: 'Delete',
            onCancel: () => Navigator.pop(dialogContext, false),
            onPrimary: () => Navigator.pop(dialogContext, true),
            isDestructive: true,
            isDark: isDark,
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      HapticFeedback.mediumImpact();
      final deleteFoodEntry = ref.read(deleteFoodEntryProvider);
      await deleteFoodEntry(entry.id, mealType);
      
      ref.invalidate(mealEntriesProvider(mealType));
      ref.invalidate(dashboardSummaryProvider);

      if (context.mounted) {
        EnhancedSnackBar.showSuccess(
          context,
          message: 'Entry deleted',
        );
      }
    } catch (e) {
      if (context.mounted) {
        EnhancedSnackBar.showError(
          context,
          message: 'Failed to delete entry: $e',
        );
      }
    }
  }

  _MealInfo _getMealInfo(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return _MealInfo(
          name: 'Breakfast',
          emoji: '🌅',
          color: AppColors.breakfastColor,
        );
      case MealType.lunch:
        return _MealInfo(
          name: 'Lunch',
          emoji: '☀️',
          color: AppColors.lunchColor,
        );
      case MealType.dinner:
        return _MealInfo(
          name: 'Dinner',
          emoji: '🌙',
          color: AppColors.dinnerColor,
        );
      case MealType.snack:
        return _MealInfo(
          name: 'Snacks',
          emoji: '🍿',
          color: AppColors.snackColor,
        );
    }
  }
}

class _MealInfo {
  final String name;
  final String emoji;
  final Color color;

  _MealInfo({
    required this.name,
    required this.emoji,
    required this.color,
  });
}

