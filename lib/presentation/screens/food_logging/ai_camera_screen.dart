import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/core/services/ai_food_recognition_service.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/widgets/buttons/action_button_bar.dart';
import 'package:mealmate/core/theme/dialog_theme.dart' as app_dialog;
import 'package:mealmate/presentation/screens/meals/meal_detail_screen.dart';
import 'package:mealmate/data/models/food_model.dart';
import 'package:uuid/uuid.dart';

class AICameraScreen extends ConsumerStatefulWidget {
  const AICameraScreen({super.key});

  @override
  ConsumerState<AICameraScreen> createState() => _AICameraScreenState();
}

class _AICameraScreenState extends ConsumerState<AICameraScreen> {
  bool _isAnalyzing = false;
  bool _hasResults = false;
  File? _selectedImage;
  List<RecognizedFood> _recognizedFoods = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _hasResults ? _buildResultsView() : _buildCameraView(),
      ),
    );
  }

  Widget _buildCameraView() {
    final aiService = ref.read(aiFoodRecognitionProvider);

    return Stack(
      children: [
        // Camera preview / selected image
        Container(
          color: Colors.black87,
          child: _selectedImage != null
              ? Image.file(
                  _selectedImage!,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt,
                        size: 80,
                        color: Colors.white.withAlpha(128),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Take a photo of your food',
                        style: AppTypography.body1.copyWith(color: Colors.white54),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'AI will recognize and estimate calories',
                        style: AppTypography.caption.copyWith(color: Colors.white38),
                      ),
                    ],
                  ),
                ),
        ),

        // Loading overlay
        if (_isAnalyzing)
          Container(
            color: Colors.black54,
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'Analyzing food...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),

        // Top bar
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black54, Colors.transparent],
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  'AI Food Scanner',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),

        // Bottom controls
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black87, Colors.transparent],
              ),
            ),
            child: Column(
              children: [
                if (_selectedImage != null) ...[
                  Text(
                    'Tap the button to analyze',
                    style: AppTypography.body2.copyWith(color: Colors.white70),
                  ),
                ] else ...[
                  Text(
                    'Choose an option below',
                    style: AppTypography.body2.copyWith(color: Colors.white70),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Gallery button
                    _buildActionButton(
                      icon: Icons.photo_library,
                      label: 'Gallery',
                      onTap: () async {
                        final image = await aiService.pickImageFromGallery();
                        if (image != null) {
                          setState(() => _selectedImage = image);
                        }
                      },
                    ),

                    // Camera/Analyze button
                    GestureDetector(
                      onTap: _isAnalyzing
                          ? null
                          : () async {
                              if (_selectedImage != null) {
                                // Analyze selected image
                                await _analyzeImage(_selectedImage!);
                              } else {
                                // Take photo
                                final image = await aiService.pickImageFromCamera();
                                if (image != null) {
                                  setState(() => _selectedImage = image);
                                }
                              }
                            },
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _selectedImage != null
                              ? AppColors.primary
                              : Colors.transparent,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: _selectedImage != null
                            ? const Icon(Icons.check, color: Colors.white, size: 32)
                            : Container(
                                margin: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                      ),
                    ),

                    // Camera button
                    _buildActionButton(
                      icon: Icons.camera_alt,
                      label: 'Camera',
                      onTap: () async {
                        final image = await aiService.pickImageFromCamera();
                        if (image != null) {
                          setState(() => _selectedImage = image);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> _analyzeImage(File image) async {
    final aiService = ref.read(aiFoodRecognitionProvider);

    setState(() => _isAnalyzing = true);

    try {
      final foods = await aiService.recognizeFood(image);
      
      setState(() {
        _isAnalyzing = false;
        _hasResults = true;
        _recognizedFoods = foods;
      });
    } catch (e) {
      setState(() => _isAnalyzing = false);
      
      if (mounted) {
        EnhancedSnackBar.showError(
          context,
          message: 'Error analyzing image: $e',
        );
      }
    }
  }

  int get totalCalories => _recognizedFoods.fold<int>(
    0,
    (sum, food) => sum + food.estimatedCalories,
  );

  Future<void> _addToMealLog(BuildContext context, WidgetRef ref) async {
    try {
      final userId = ref.read(currentUserIdProvider);
      if (userId.isEmpty) {
        EnhancedSnackBar.showWarning(
          context,
          message: 'Please log in to add meals',
        );
        return;
      }

      // Determine meal type based on current time
      final hour = DateTime.now().hour;
      final mealType = hour >= 5 && hour < 11
          ? MealType.breakfast
          : hour >= 11 && hour < 15
              ? MealType.lunch
              : hour >= 15 && hour < 20
                  ? MealType.dinner
                  : MealType.snack;

      // Show confirmation dialog
      final isDark = Theme.of(context).brightness == Brightness.dark;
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
                Icons.camera_alt_rounded,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Add to Meal Log',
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
                  'Add ${_recognizedFoods.length} item${_recognizedFoods.length > 1 ? 's' : ''} to ${mealType.displayName}?',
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
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Calories',
                            style: AppTypography.caption1.copyWith(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '$totalCalories kcal',
                            style: AppTypography.title3.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (_recognizedFoods.length > 1) ...[
                        const SizedBox(height: AppSpacing.sm),
                        const Divider(),
                        const SizedBox(height: AppSpacing.sm),
                        ..._recognizedFoods.map((food) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  food.name,
                                  style: AppTypography.caption1.copyWith(
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${food.estimatedCalories} kcal',
                                style: AppTypography.caption1.copyWith(
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )),
                      ],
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

      final addFoodEntry = ref.read(addFoodEntryProvider);

      // Add each recognized food to meal log
      for (final food in _recognizedFoods) {
        final entry = FoodEntry(
          id: const Uuid().v4(),
          userId: userId,
          foodId: null,
          mealType: mealType,
          servingQuantity: food.estimatedServingG / 100.0, // Convert grams to servings
          calories: food.estimatedCalories,
          proteinG: food.estimatedProtein.toDouble(),
          carbsG: food.estimatedCarbs.toDouble(),
          fatG: food.estimatedFat.toDouble(),
          customFoodName: food.name,
          loggedAt: DateTime.now(),
          createdAt: DateTime.now(),
        );

        await addFoodEntry(entry);
      }

      // Invalidate providers to refresh dashboard and meal detail screens
      ref.invalidate(dashboardSummaryProvider);
      ref.invalidate(todayFoodEntriesProvider);
      ref.invalidate(mealEntriesProvider(mealType));

      if (mounted) {
        Navigator.pop(context);
        EnhancedSnackBar.showSuccess(
          context,
          message: 'Added ${_recognizedFoods.length} item${_recognizedFoods.length > 1 ? 's' : ''} ($totalCalories kcal) to ${mealType.displayName}!',
        );
      }
    } catch (e) {
      if (mounted) {
        EnhancedSnackBar.showError(
          context,
          message: 'Failed to add to meal log: $e',
        );
      }
    }
  }

  Widget _buildResultsView() {

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.black,
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _hasResults = false;
                    _recognizedFoods.clear();
                    _selectedImage = null;
                  });
                },
              ),
              const SizedBox(width: 8),
              Text(
                'Recognized Foods',
                style: AppTypography.headline3.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),

        // Image preview
        if (_selectedImage != null)
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                Image.file(
                  _selectedImage!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
                // Overlay with food labels
                ..._recognizedFoods.asMap().entries.map((entry) {
                  final index = entry.key;
                  final food = entry.value;
                  return Positioned(
                    left: 20.0 + index * 20,
                    top: 20.0 + index * 30,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(77),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Text(
                        food.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

        // Results list
        Expanded(
          flex: 3,
          child: Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_recognizedFoods.length} items detected',
                        style: AppTypography.subtitle1,
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Retake'),
                        onPressed: () {
                          setState(() {
                            _hasResults = false;
                            _recognizedFoods.clear();
                            _selectedImage = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _recognizedFoods.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 64,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No food items detected',
                                style: AppTypography.body1.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try taking a clearer photo',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _recognizedFoods.length,
                          itemBuilder: (context, index) {
                            return _buildDetectedFoodCard(_recognizedFoods[index]);
                          },
                        ),
                ),

                // Total and confirm
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(26),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Estimated Total', style: AppTypography.subtitle1),
                          Text(
                            '$totalCalories kcal',
                            style: AppTypography.statsMedium.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _recognizedFoods.isEmpty
                              ? null
                              : () => _addToMealLog(context, ref),
                          child: const Text('Add to Meal Log'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetectedFoodCard(RecognizedFood food) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withAlpha(51)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(food.name, style: AppTypography.subtitle1),
                    const SizedBox(height: 4),
                    Text(
                      '~${food.estimatedServingG}g serving',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.success.withAlpha(26),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(food.confidence * 100).round()}%',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildNutrientChip(
                'Calories',
                '${food.estimatedCalories}',
                AppColors.calories,
              ),
              const SizedBox(width: 8),
              _buildNutrientChip(
                'Protein',
                '${food.estimatedProtein}g',
                AppColors.protein,
              ),
              const SizedBox(width: 8),
              _buildNutrientChip(
                'Carbs',
                '${food.estimatedCarbs}g',
                AppColors.carbs,
              ),
              const SizedBox(width: 8),
              _buildNutrientChip(
                'Fat',
                '${food.estimatedFat}g',
                AppColors.fat,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: color.withAlpha(26),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: color.withAlpha(179),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
