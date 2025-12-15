import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/data/models/pantry_model.dart';
import 'package:mealmate/data/repositories/pantry_repository.dart';
import 'package:mealmate/data/repositories/shopping_list_repository.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/widgets/loading/skeleton_loader.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/presentation/widgets/buttons/action_button_bar.dart';
import 'package:mealmate/core/theme/dialog_theme.dart' as app_dialog;

final shoppingListProvider = FutureProvider.autoDispose<List<ShoppingListItem>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId.isEmpty) return [];
  
  final repo = ShoppingListRepository();
  return await repo.getShoppingListItems(userId, includeCompleted: false);
});

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final shoppingListAsync = ref.watch(shoppingListProvider);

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
        title: Text(
          'Shopping List',
          style: AppTypography.headline.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.delete_sweep_rounded,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            onPressed: () => _showClearCompletedDialog(context, ref, isDark),
            tooltip: 'Clear completed',
          ),
        ],
      ),
      body: shoppingListAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Your shopping list is empty',
                    style: AppTypography.title3.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Missing ingredients from recipes will appear here',
                    style: AppTypography.subhead.copyWith(
                      color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // Group by priority
          final urgentItems = items.where((item) => item.priority == 2).toList();
          final highItems = items.where((item) => item.priority == 1).toList();
          final normalItems = items.where((item) => item.priority == 0).toList();

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
            children: [
              if (urgentItems.isNotEmpty) ...[
                _buildSectionHeader('Urgent', AppColors.error, isDark),
                const SizedBox(height: AppSpacing.sm),
                ...urgentItems.map((item) => _buildListItem(context, ref, item, isDark)),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (highItems.isNotEmpty) ...[
                _buildSectionHeader('High Priority', AppColors.warning, isDark),
                const SizedBox(height: AppSpacing.sm),
                ...highItems.map((item) => _buildListItem(context, ref, item, isDark)),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (normalItems.isNotEmpty) ...[
                _buildSectionHeader('Normal', isDark ? AppColors.darkTextSecondary : AppColors.textSecondary, isDark),
                const SizedBox(height: AppSpacing.sm),
                ...normalItems.map((item) => _buildListItem(context, ref, item, isDark)),
              ],
            ],
          );
        },
        loading: () => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: SkeletonList(itemCount: 5, isHorizontal: true),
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
                'Failed to load shopping list: $error',
                style: AppTypography.headline.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () {
                  ref.invalidate(shoppingListProvider);
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color, bool isDark) {
    return Text(
      title,
      style: AppTypography.title3.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildListItem(
    BuildContext context,
    WidgetRef ref,
    ShoppingListItem item,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
        border: item.priority >= 1
            ? Border.all(
                color: item.priority == 2 ? AppColors.error : AppColors.warning,
                width: 1,
              )
            : null,
      ),
      child: CheckboxListTile(
        value: item.isCompleted,
        onChanged: (value) async {
          HapticFeedback.selectionClick();
          final repo = ShoppingListRepository();
          
          // If marking as completed, ask if user wants to add to pantry BEFORE updating
          if (value == true && context.mounted) {
            final shouldAddToPantry = await _showAddToPantryDialog(
              context,
              item,
              isDark,
            );
            
            // If user cancelled the dialog, don't update the item
            if (shouldAddToPantry == null) {
              return;
            }
            
            try {
              // Update the item completion status
              await repo.toggleItemCompletion(item.id, true);
              
              // Add to pantry if user confirmed
              if (shouldAddToPantry == true) {
                final userId = ref.read(currentUserIdProvider);
                if (userId.isNotEmpty) {
                  final pantryRepo = PantryRepository();
                  try {
                    // Check if item already exists in pantry
                    final existingItem = await pantryRepo.getPantryItem(
                      userId,
                      item.ingredientName,
                      item.unit,
                    );
                    
                    final newQuantity = existingItem != null
                        ? existingItem.quantity + item.quantity
                        : item.quantity;
                    
                    final pantryItem = PantryItem(
                      id: existingItem?.id ?? '',
                      userId: userId,
                      ingredientName: item.ingredientName,
                      quantity: newQuantity,
                      unit: item.unit,
                      notes: item.notes,
                      createdAt: existingItem?.createdAt ?? DateTime.now(),
                      updatedAt: DateTime.now(),
                    );
                    
                    await pantryRepo.upsertPantryItem(pantryItem);
                    
                    if (context.mounted) {
                      EnhancedSnackBar.showSuccess(
                        context,
                        message: 'Added to pantry!',
                      );
                    }
                  } catch (e) {
                    print('Error adding to pantry: $e');
                  }
                }
              }
              
              // Refresh the shopping list after update
              ref.invalidate(shoppingListProvider);
            } catch (e) {
              if (context.mounted) {
                EnhancedSnackBar.showError(
                  context,
                  message: 'Failed to update item: $e',
                );
              }
            }
          } else if (value == false) {
            // Unmarking as completed - just update without dialog
            try {
              await repo.toggleItemCompletion(item.id, false);
              ref.invalidate(shoppingListProvider);
            } catch (e) {
              if (context.mounted) {
                EnhancedSnackBar.showError(
                  context,
                  message: 'Failed to update item: $e',
                );
              }
            }
          }
        },
        title: Text(
          item.displayText,
          style: AppTypography.body.copyWith(
            color: item.isCompleted
                ? (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
                : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: item.notes != null && item.notes!.isNotEmpty
            ? Text(
                item.notes!,
                style: AppTypography.caption1.copyWith(
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
              )
            : null,
        secondary: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.priority >= 1)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (item.priority == 2 ? AppColors.error : AppColors.warning)
                      .withAlpha(26),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Text(
                  item.priorityLabel,
                  style: AppTypography.caption2.copyWith(
                    color: item.priority == 2 ? AppColors.error : AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              color: AppColors.error,
              onPressed: () => _showDeleteDialog(context, ref, item, isDark),
            ),
          ],
        ),
        activeColor: AppColors.primary,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusMd,
        ),
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    WidgetRef ref,
    ShoppingListItem item,
    bool isDark,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Text(
          'Delete Item',
          style: AppTypography.title2.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: Text(
            'Are you sure you want to remove "${item.displayText}" from your shopping list?',
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Cancel',
            primaryLabel: 'Delete',
            onCancel: () => Navigator.pop(context),
            onPrimary: () async {
              Navigator.pop(context);
              HapticFeedback.mediumImpact();
              final repo = ShoppingListRepository();
              try {
                await repo.deleteShoppingListItem(item.id);
                // Invalidate both shopping list provider and dashboard provider
                ref.invalidate(shoppingListProvider);
                // Also invalidate dashboard provider to refresh the count
                ref.invalidate(dashboardSummaryProvider);
                if (context.mounted) {
                  EnhancedSnackBar.showSuccess(
                    context,
                    message: 'Item removed',
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  EnhancedSnackBar.showError(
                    context,
                    message: 'Failed to delete item: $e',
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

  void _showClearCompletedDialog(
    BuildContext context,
    WidgetRef ref,
    bool isDark,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
        ),
        title: Text(
          'Clear Completed',
          style: AppTypography.title3.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Remove all completed items from your shopping list?',
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Cancel',
            primaryLabel: 'Clear',
            onCancel: () => Navigator.pop(context),
            onPrimary: () async {
              Navigator.pop(context);
              HapticFeedback.mediumImpact();
              final userId = ref.read(currentUserIdProvider);
              final repo = ShoppingListRepository();
              try {
                await repo.clearCompletedItems(userId);
                // Invalidate both shopping list provider and dashboard provider
                ref.invalidate(shoppingListProvider);
                ref.invalidate(dashboardSummaryProvider);
                if (context.mounted) {
                  EnhancedSnackBar.showSuccess(
                    context,
                    message: 'Completed items cleared',
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  EnhancedSnackBar.showError(
                    context,
                    message: 'Failed to clear items: $e',
                  );
                }
              }
            },
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Future<bool?> _showAddToPantryDialog(
    BuildContext context,
    ShoppingListItem item,
    bool isDark,
  ) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Row(
          children: [
            Icon(
              Icons.kitchen_rounded,
              color: AppColors.success,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                'Add to Pantry?',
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
            'Would you like to add "${item.displayText}" to your pantry?',
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Skip',
            primaryLabel: 'Add to Pantry',
            onCancel: () => Navigator.pop(context, false),
            onPrimary: () => Navigator.pop(context, true),
            primaryColor: AppColors.success,
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}

