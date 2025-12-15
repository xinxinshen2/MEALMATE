import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/data/models/pantry_model.dart';
import 'package:mealmate/data/repositories/pantry_repository.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/widgets/loading/skeleton_loader.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/presentation/widgets/buttons/action_button_bar.dart';
import 'package:mealmate/core/theme/dialog_theme.dart' as app_dialog;
import 'package:mealmate/presentation/widgets/animations/animated_card.dart';

final pantryProvider = FutureProvider.autoDispose<List<PantryItem>>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId.isEmpty) return [];
  
  final repo = PantryRepository();
  return await repo.getPantryItems(userId);
});

class PantryScreen extends ConsumerWidget {
  const PantryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pantryAsync = ref.watch(pantryProvider);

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
          'My Pantry',
          style: AppTypography.headline.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.add_rounded,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            onPressed: () => _showAddItemDialog(context, ref, isDark),
            tooltip: 'Add item',
          ),
        ],
      ),
      body: pantryAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.kitchen_outlined,
                    size: 64,
                    color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Your pantry is empty',
                    style: AppTypography.title3.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Add ingredients you have at home',
                    style: AppTypography.subhead.copyWith(
                      color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildPantryItem(context, ref, item, isDark);
            },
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
                'Failed to load pantry: $error',
                style: AppTypography.headline.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () {
                  ref.invalidate(pantryProvider);
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPantryItem(
    BuildContext context,
    WidgetRef ref,
    PantryItem item,
    bool isDark,
  ) {
    return AnimatedCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      onTap: () => _showEditItemDialog(context, ref, item, isDark),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(26),
            borderRadius: AppSpacing.borderRadiusSm,
          ),
          child: Icon(
            Icons.shopping_bag_rounded,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          item.ingredientName,
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item.displayText,
              style: AppTypography.caption1.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
            ),
            if (item.expiryDate != null)
              Text(
                'Expires: ${item.expiryDate!.toString().split(' ')[0]}',
                style: AppTypography.caption2.copyWith(
                  color: item.expiryDate!.isBefore(DateTime.now())
                      ? AppColors.error
                      : (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary),
                ),
              ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
          onPressed: () => _showDeleteDialog(context, ref, item, isDark),
        ),
      ),
    );
  }

  void _showAddItemDialog(BuildContext context, WidgetRef ref, bool isDark) {
    _showItemDialog(context, ref, null, isDark);
  }

  void _showEditItemDialog(
    BuildContext context,
    WidgetRef ref,
    PantryItem item,
    bool isDark,
  ) {
    _showItemDialog(context, ref, item, isDark);
  }

  void _showItemDialog(
    BuildContext context,
    WidgetRef ref,
    PantryItem? item,
    bool isDark,
  ) {
    final nameController = TextEditingController(text: item?.ingredientName ?? '');
    final quantityController = TextEditingController(text: item?.quantity.toString() ?? '');
    final unitController = TextEditingController(text: item?.unit ?? 'g');
    final notesController = TextEditingController(text: item?.notes ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Text(
          item == null ? 'Add Item' : 'Edit Item',
          style: AppTypography.title2.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Ingredient Name *',
                    prefixIcon: Icon(Icons.shopping_bag_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: quantityController,
                        decoration: const InputDecoration(
                          labelText: 'Quantity *',
                          prefixIcon: Icon(Icons.numbers_rounded),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: TextField(
                        controller: unitController,
                        decoration: const InputDecoration(
                          labelText: 'Unit *',
                          prefixIcon: Icon(Icons.straighten_rounded),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    prefixIcon: Icon(Icons.note_rounded),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Cancel',
            primaryLabel: item == null ? 'Add' : 'Update',
            onCancel: () => Navigator.pop(context),
            onPrimary: () async {
              if (nameController.text.isEmpty ||
                  quantityController.text.isEmpty ||
                  unitController.text.isEmpty) {
                EnhancedSnackBar.showWarning(
                  context,
                  message: 'Please fill in all required fields',
                );
                return;
              }

              final quantity = double.tryParse(quantityController.text);
              if (quantity == null || quantity < 0) {
                EnhancedSnackBar.showWarning(
                  context,
                  message: 'Please enter a valid quantity',
                );
                return;
              }

              final userId = ref.read(currentUserIdProvider);
              if (userId.isEmpty) {
                Navigator.pop(context);
                return;
              }

              final repo = PantryRepository();
              try {
                final pantryItem = PantryItem(
                  id: item?.id ?? '',
                  userId: userId,
                  ingredientName: nameController.text,
                  quantity: quantity,
                  unit: unitController.text,
                  notes: notesController.text.isEmpty ? null : notesController.text,
                  createdAt: item?.createdAt ?? DateTime.now(),
                  updatedAt: DateTime.now(),
                );

                await repo.upsertPantryItem(pantryItem);
                ref.invalidate(pantryProvider);
                Navigator.pop(context);
              } catch (e) {
                if (context.mounted) {
                  EnhancedSnackBar.showError(
                    context,
                    message: 'Failed to save item: $e',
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

  void _showDeleteDialog(
    BuildContext context,
    WidgetRef ref,
    PantryItem item,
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
          'Delete Item',
          style: AppTypography.title3.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to remove "${item.displayText}" from your pantry?',
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              HapticFeedback.mediumImpact();
              final repo = PantryRepository();
              try {
                await repo.deletePantryItem(item.id);
                ref.invalidate(pantryProvider);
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
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

