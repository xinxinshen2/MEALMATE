import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/data/models/recipe_model.dart';
import 'package:mealmate/data/repositories/food_repository.dart';
import 'package:mealmate/data/repositories/recipe_repository.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/presentation/widgets/buttons/action_button_bar.dart';
import 'package:uuid/uuid.dart';
import 'package:mealmate/data/models/food_model.dart';

class CreateRecipeScreen extends ConsumerStatefulWidget {
  const CreateRecipeScreen({super.key});

  @override
  ConsumerState<CreateRecipeScreen> createState() => _CreateRecipeScreenState();
}

class _CreateRecipeScreenState extends ConsumerState<CreateRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _prepTimeController = TextEditingController();
  final _cookTimeController = TextEditingController();
  final _servingsController = TextEditingController(text: '1');
  final _cuisineController = TextEditingController();

  RecipeCategory _selectedCategory = RecipeCategory.dinner;
  Difficulty _selectedDifficulty = Difficulty.medium;
  bool _isPublic = true;
  File? _selectedImage;
  Uint8List? _selectedImageBytes;

  final List<RecipeIngredient> _ingredients = [];
  final List<RecipeStep> _steps = [];
  final List<String> _tags = [];

  bool _isSaving = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _prepTimeController.dispose();
    _cookTimeController.dispose();
    _servingsController.dispose();
    _cuisineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFF7F6F2),
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFF7F6F2),
        elevation: 0,
        toolbarHeight: 72,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back_ios_rounded,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
        ),
        title: Text(
          'Create Recipe',
          style: AppTypography.headline.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 20),
              child: TextButton(
                onPressed: _saveRecipe,
                style: TextButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: Text(
                  'Save',
                  style: AppTypography.headline.copyWith(
                    color: const Color(0xFF2E7D32).withOpacity(0.8),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              
              // Recipe Image
              _buildImagePicker(isDark),
              const SizedBox(height: 24),

              // Basic Info Card
              _buildCard(
                isDark,
                [
                  _buildSectionHeader('Basic Information', isDark),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _nameController,
                    label: 'Recipe Name *',
                    icon: Icons.restaurant_rounded,
                    isDark: isDark,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter recipe name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    icon: Icons.description_rounded,
                    isDark: isDark,
                    maxLines: 3,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Category and Difficulty Card
              _buildCard(
                isDark,
                [
                  _buildSectionHeader('Category & Difficulty', isDark),
                  const SizedBox(height: 12),
                  _buildCategorySelector(isDark),
                  const SizedBox(height: 12),
                  _buildDifficultySelector(isDark),
                ],
              ),
              const SizedBox(height: 24),

              // Time and Servings Card
              _buildCard(
                isDark,
                [
                  _buildSectionHeader('Time & Servings', isDark),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _prepTimeController,
                          label: 'Prep Time (min)',
                          icon: Icons.timer_outlined,
                          isDark: isDark,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildTextField(
                          controller: _cookTimeController,
                          label: 'Cook Time (min)',
                          icon: Icons.timer_rounded,
                          isDark: isDark,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _servingsController,
                    label: 'Servings *',
                    icon: Icons.people_outline_rounded,
                    isDark: isDark,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter servings';
                      }
                      final servings = int.tryParse(value);
                      if (servings == null || servings < 1) {
                        return 'Please enter a valid number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildTextField(
                    controller: _cuisineController,
                    label: 'Cuisine (optional)',
                    icon: Icons.public_rounded,
                    isDark: isDark,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Ingredients Card
              _buildCard(
                isDark,
                [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSectionHeader('Ingredients', isDark),
                      if (_ingredients.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(26),
                            borderRadius: AppSpacing.borderRadiusSm,
                          ),
                          child: Text(
                            '${_ingredients.length}',
                            style: AppTypography.caption1.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildIngredientsList(isDark),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => _showAddIngredientDialog(context, isDark),
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text(
                          '+ Add Ingredient',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF2E7D32),
                          side: const BorderSide(color: Color(0xFF2E7D32), width: 1.4),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Steps Card
              _buildCard(
                isDark,
                [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildSectionHeader('Instructions', isDark),
                      if (_steps.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(26),
                            borderRadius: AppSpacing.borderRadiusSm,
                          ),
                          child: Text(
                            '${_steps.length}',
                            style: AppTypography.caption1.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildStepsList(isDark),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () => _showAddStepDialog(context, isDark),
                        icon: const Icon(Icons.add_rounded, size: 20),
                        label: const Text(
                          '+ Add Step',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF2E7D32),
                          side: const BorderSide(color: Color(0xFF2E7D32), width: 1.4),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Public/Private Toggle Card
              _buildCard(
                isDark,
                [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: SwitchListTile(
                      value: _isPublic,
                      onChanged: (value) {
                        setState(() => _isPublic = value);
                      },
                      title: Text(
                        'Make recipe public',
                        style: AppTypography.body.copyWith(
                          fontSize: 16,
                          color: isDark ? AppColors.darkTextPrimary : const Color(0xFF333333),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Others can view and use your recipe',
                          style: AppTypography.caption1.copyWith(
                            fontSize: 14,
                            color: isDark ? AppColors.darkTextSecondary : const Color(0xFF777777),
                          ),
                        ),
                      ),
                      activeColor: const Color(0xFF2E7D32),
                      activeThumbColor: Colors.white,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker(bool isDark) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _selectImage,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : const Color(0xFFFAF9F7),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFF2E7D32).withOpacity(0.18),
              width: 1.2,
            ),
          ),
          child: _selectedImageBytes != null || _selectedImage != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    height: 180,
                    width: double.infinity,
                    child: kIsWeb && _selectedImageBytes != null
                        ? Image.memory(
                            _selectedImageBytes!,
                            fit: BoxFit.cover,
                          )
                        : _selectedImage != null
                            ? Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              )
                            : const SizedBox(),
                  ),
                )
              : Row(
                  children: [
                    Icon(
                      Icons.add_photo_alternate_rounded,
                      size: 32,
                      color: isDark ? AppColors.darkTextTertiary : const Color(0xFF2E7D32).withOpacity(0.6),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Add Recipe Image',
                      style: AppTypography.subhead.copyWith(
                        fontSize: 15,
                        color: isDark ? AppColors.darkTextSecondary : const Color(0xFF444444),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Future<void> _selectImage() async {
    HapticFeedback.lightImpact();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusLg),
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final image = await _imagePicker.pickImage(source: ImageSource.gallery);
                  if (image != null) {
                    if (kIsWeb) {
                      final bytes = await image.readAsBytes();
                      setState(() {
                        _selectedImageBytes = bytes;
                        _selectedImage = null;
                      });
                    } else {
                      setState(() {
                        _selectedImage = File(image.path);
                        _selectedImageBytes = null;
                      });
                    }
                  }
              },
            ),
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded),
                title: const Text('Take Photo'),
                onTap: () async {
                  Navigator.pop(context);
                  final image = await _imagePicker.pickImage(source: ImageSource.camera);
                  if (image != null) {
                    setState(() {
                      _selectedImage = File(image.path);
                      _selectedImageBytes = null;
                    });
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(bool isDark, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 0, bottom: 12),
      child: Text(
        title,
        style: AppTypography.title3.copyWith(
          fontSize: 18,
          color: isDark ? AppColors.darkTextPrimary : const Color(0xFF333333),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    final isDescription = maxLines > 1;
    return SizedBox(
      height: isDescription ? 100 : 52,
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        textAlignVertical: isDescription ? TextAlignVertical.top : TextAlignVertical.center,
        style: AppTypography.body.copyWith(
          fontSize: 15,
          color: isDark ? AppColors.darkTextPrimary : const Color(0xFF333333),
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: isDark ? AppColors.darkTextTertiary : const Color(0xFF8C8C8C),
            fontSize: 15,
          ),
          hintStyle: TextStyle(
            color: isDark ? AppColors.darkTextTertiary : const Color(0xFF8C8C8C),
            fontSize: 15,
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.only(
              left: 14,
              right: 12,
            ),
            child: Icon(
              icon,
              size: 20,
              color: isDark ? AppColors.darkTextSecondary : const Color(0xFF2E7D32).withOpacity(0.6),
            ),
          ),
          filled: true,
          fillColor: isDark ? AppColors.darkInputBackground : const Color(0xFFF0EEE8),
          contentPadding: EdgeInsets.only(
            left: 0,
            right: 16,
            top: isDescription ? 12 : 0,
            bottom: isDescription ? 12 : 0,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector(bool isDark) {
    IconData? getCategoryIcon(RecipeCategory category) {
      switch (category) {
        case RecipeCategory.breakfast:
          return Icons.wb_sunny_outlined;
        case RecipeCategory.lunch:
          return Icons.restaurant_outlined;
        case RecipeCategory.dinner:
          return Icons.nightlight_outlined;
        case RecipeCategory.snacks:
          return Icons.lunch_dining_outlined;
        case RecipeCategory.desserts:
          return Icons.cake_outlined;
        case RecipeCategory.drinks:
          return Icons.local_drink_outlined;
        case RecipeCategory.mealPrep:
          return Icons.restaurant_menu_outlined;
      }
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: RecipeCategory.values.map((category) {
        final isSelected = _selectedCategory == category;
        final icon = getCategoryIcon(category);
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedCategory = category);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFF2E7D32).withOpacity(0.14)
                  : (isDark ? AppColors.darkInputBackground : const Color(0xFFF4F2EC)),
              borderRadius: BorderRadius.circular(14),
              border: isSelected
                  ? Border.all(
                      color: const Color(0xFF2E7D32).withOpacity(0.25),
                      width: 1,
                    )
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 16,
                    color: isSelected
                        ? const Color(0xFF2E7D32)
                        : (isDark ? AppColors.darkTextSecondary : const Color(0xFF444444).withOpacity(0.85)),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  category.displayName,
                  style: AppTypography.subhead.copyWith(
                    fontSize: 14,
                    color: isSelected
                        ? const Color(0xFF2E7D32)
                        : (isDark ? AppColors.darkTextPrimary : const Color(0xFF444444)),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDifficultySelector(bool isDark) {
    return Row(
      children: Difficulty.values.map((difficulty) {
        final isSelected = _selectedDifficulty == difficulty;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: difficulty != Difficulty.values.last ? 8 : 0,
            ),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedDifficulty = difficulty);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF2E7D32).withOpacity(0.14)
                      : (isDark ? AppColors.darkInputBackground : const Color(0xFFF4F2EC)),
                  borderRadius: BorderRadius.circular(14),
                  border: isSelected
                      ? Border.all(
                          color: const Color(0xFF2E7D32).withOpacity(0.25),
                          width: 1,
                        )
                      : null,
                ),
                child: Center(
                  child: Text(
                    difficulty.name.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: AppTypography.subhead.copyWith(
                      fontSize: 13,
                      color: isSelected
                          ? const Color(0xFF2E7D32)
                          : (isDark ? AppColors.darkTextPrimary : const Color(0xFF444444)),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildIngredientsList(bool isDark) {
    if (_ingredients.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 36,
                color: isDark ? AppColors.darkTextTertiary : const Color(0xFF2E7D32).withOpacity(0.55),
              ),
              const SizedBox(height: 20),
              Text(
                'No ingredients added yet',
                style: AppTypography.subhead.copyWith(
                  fontSize: 15,
                  color: isDark ? AppColors.darkTextTertiary : const Color(0xFF9A9A9A),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: _ingredients.asMap().entries.map((entry) {
        final index = entry.key;
        final ingredient = entry.value;
        return Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
            borderRadius: AppSpacing.borderRadiusMd,
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(26),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: AppTypography.caption1.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  ingredient.displayText,
                  style: AppTypography.body.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                onPressed: () {
                  setState(() => _ingredients.removeAt(index));
                },
                tooltip: 'Remove',
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStepsList(bool isDark) {
    if (_steps.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.list_outlined,
                size: 40,
                color: isDark ? AppColors.darkTextTertiary : const Color(0xFFB5B5B5),
              ),
              const SizedBox(height: 20),
              Text(
                'No steps added yet',
                style: AppTypography.subhead.copyWith(
                  fontSize: 15,
                  color: isDark ? AppColors.darkTextTertiary : const Color(0xFF9A9A9A),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: _steps.map((step) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
            borderRadius: AppSpacing.borderRadiusMd,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(26),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Center(
                  child: Text(
                    '${step.stepNumber}',
                    style: AppTypography.caption1.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.instruction,
                      style: AppTypography.body.copyWith(
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      ),
                    ),
                    if (step.durationMin != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '⏱ ${step.durationMin} min',
                        style: AppTypography.caption1.copyWith(
                          color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
                onPressed: () {
                  setState(() {
                    _steps.remove(step);
                    // Reorder steps
                    for (int i = 0; i < _steps.length; i++) {
                      _steps[i] = _steps[i].copyWith(stepNumber: i + 1);
                    }
                  });
                },
                tooltip: 'Remove',
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  void _showAddIngredientDialog(BuildContext context, bool isDark) {
    final nameController = TextEditingController();
    final quantityController = TextEditingController();
    final unitController = TextEditingController(text: 'g');
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
        ),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add Ingredient',
                      style: AppTypography.title2.copyWith(
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Content
              SingleChildScrollView(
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
              const SizedBox(height: AppSpacing.lg),
              // Actions
              DialogActions(
                cancelLabel: 'Cancel',
                primaryLabel: 'Add',
                onCancel: () => Navigator.pop(context),
                onPrimary: () {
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
                  if (quantity == null || quantity <= 0) {
                    EnhancedSnackBar.showWarning(
                      context,
                      message: 'Please enter a valid quantity',
                    );
                    return;
                  }

                  setState(() {
                    _ingredients.add(RecipeIngredient(
                      id: const Uuid().v4(),
                      recipeId: '',
                      ingredientName: nameController.text,
                      quantity: quantity,
                      unit: unitController.text,
                      notes: notesController.text.isEmpty ? null : notesController.text,
                      orderIndex: _ingredients.length,
                    ));
                  });

                  Navigator.pop(context);
                },
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddStepDialog(BuildContext context, bool isDark) {
    final instructionController = TextEditingController();
    final durationController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppSpacing.borderRadiusLg,
        ),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.85,
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Add Step',
                      style: AppTypography.title2.copyWith(
                        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              // Content
              SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: instructionController,
                      decoration: const InputDecoration(
                        labelText: 'Instruction *',
                        prefixIcon: Icon(Icons.list_rounded),
                      ),
                      maxLines: 4,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: durationController,
                      decoration: const InputDecoration(
                        labelText: 'Duration (minutes, optional)',
                        prefixIcon: Icon(Icons.timer_outlined),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              // Actions
              DialogActions(
                cancelLabel: 'Cancel',
                primaryLabel: 'Add',
                onCancel: () => Navigator.pop(context),
                onPrimary: () {
                  if (instructionController.text.isEmpty) {
                    EnhancedSnackBar.showWarning(
                      context,
                      message: 'Please enter an instruction',
                    );
                    return;
                  }

                  setState(() {
                    _steps.add(RecipeStep(
                      id: const Uuid().v4(),
                      recipeId: '',
                      stepNumber: _steps.length + 1,
                      instruction: instructionController.text,
                      durationMin: durationController.text.isNotEmpty
                          ? int.tryParse(durationController.text)
                          : null,
                    ));
                  });

                  Navigator.pop(context);
                },
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveRecipe() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_ingredients.isEmpty) {
      EnhancedSnackBar.showError(
        context,
        message: 'Please add at least one ingredient',
      );
      return;
    }

    if (_steps.isEmpty) {
      EnhancedSnackBar.showError(
        context,
        message: 'Please add at least one step',
      );
      return;
    }

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      final userId = ref.read(currentUserIdProvider);
      if (userId.isEmpty) {
        throw Exception('Please log in to create recipes');
      }

      // Upload recipe image if selected
      String? imageUrl;
      if (_selectedImageBytes != null || _selectedImage != null) {
        Uint8List imageBytes;
        String fileExtension;
        
        if (kIsWeb && _selectedImageBytes != null) {
          imageBytes = _selectedImageBytes!;
          fileExtension = 'jpg'; // Default for web
        } else if (_selectedImage != null) {
          imageBytes = await _selectedImage!.readAsBytes();
          fileExtension = _selectedImage!.path.split('.').last;
        } else {
          throw Exception('No image selected');
        }
        
        imageUrl = await SupabaseService.uploadRecipeImage(userId, imageBytes, fileExtension);
        if (imageUrl == null) {
          debugPrint('Warning: Failed to upload recipe image, continuing without image');
        }
      }

      // Calculate nutrition from ingredients
      final servings = int.tryParse(_servingsController.text) ?? 1;
      final nutrition = await _calculateNutrition(_ingredients, servings);

      final recipe = Recipe(
        id: const Uuid().v4(),
        name: _nameController.text,
        description: _descriptionController.text.isEmpty
            ? null
            : _descriptionController.text,
        imageUrl: imageUrl,
        prepTimeMin: _prepTimeController.text.isNotEmpty
            ? int.tryParse(_prepTimeController.text)
            : null,
        cookTimeMin: _cookTimeController.text.isNotEmpty
            ? int.tryParse(_cookTimeController.text)
            : null,
        servings: servings,
        difficulty: _selectedDifficulty,
        caloriesPerServing: nutrition['calories']?.toInt(),
        proteinG: nutrition['protein'],
        carbsG: nutrition['carbs'],
        fatG: nutrition['fat'],
        category: _selectedCategory,
        cuisine: _cuisineController.text.isEmpty ? null : _cuisineController.text,
        createdBy: userId,
        isPublic: _isPublic,
        viewCount: 0,
        tags: _tags,
        ingredients: _ingredients,
        steps: _steps,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repo = RecipeRepository();
      await repo.createRecipe(recipe);

      if (mounted) {
        // Show success message
        EnhancedSnackBar.showSuccess(
          context,
          message: 'Recipe created successfully!',
        );
        
        // Wait a bit before navigating to show the message
        await Future.delayed(const Duration(milliseconds: 500));
        
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      debugPrint('Error creating recipe: $e');
      if (mounted) {
        // Show error message with more details
        String errorMessage = 'Failed to create recipe';
        if (e.toString().contains('network') || e.toString().contains('connection')) {
          errorMessage = 'Network error. Please check your connection and try again.';
        } else if (e.toString().contains('permission') || e.toString().contains('unauthorized')) {
          errorMessage = 'Permission denied. Please make sure you are logged in.';
        } else if (e.toString().contains('validation') || e.toString().contains('invalid')) {
          errorMessage = 'Invalid data. Please check all fields and try again.';
        } else {
          errorMessage = 'Failed to create recipe: ${e.toString().split(':').last.trim()}';
        }
        
        EnhancedSnackBar.showError(
          context,
          message: errorMessage,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  /// Calculate nutrition values from ingredients
  /// Automatically tries to match ingredients to foods by name if foodId is not provided
  Future<Map<String, double?>> _calculateNutrition(
    List<RecipeIngredient> ingredients,
    int servings,
  ) async {
    double totalCalories = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFat = 0;
    int ingredientsWithNutrition = 0;

    final foodRepo = FoodRepository();

    for (final ingredient in ingredients) {
      Food? food;
      
      // First, try to get nutrition from foodId if available
      if (ingredient.foodId != null && ingredient.foodId!.isNotEmpty) {
        try {
          food = await foodRepo.getFoodById(ingredient.foodId!);
        } catch (e) {
          debugPrint('Error fetching food by ID for ${ingredient.ingredientName}: $e');
        }
      }
      
      // If no food found and user hasn't manually linked, try auto-matching by name
      if (food == null) {
        try {
          // Search for foods matching the ingredient name
          final matchingFoods = await foodRepo.searchFoods(ingredient.ingredientName, limit: 5);
          
          if (matchingFoods.isNotEmpty) {
            // Try to find best match (exact name match or similar)
            food = matchingFoods.firstWhere(
              (f) => f.name.toLowerCase() == ingredient.ingredientName.toLowerCase(),
              orElse: () => matchingFoods.first,
            );
          }
        } catch (e) {
          debugPrint('Error searching foods for ${ingredient.ingredientName}: $e');
        }
      }
      
      // Calculate nutrition if food found
      if (food != null) {
        try {
          // Calculate quantity ratio (ingredient quantity / food serving size)
          // Convert units if needed (simplified - assumes same unit or g/ml)
          double quantityRatio = ingredient.quantity / food.servingSize;
          
          totalCalories += (food.calories * quantityRatio);
          totalProtein += (food.proteinG * quantityRatio);
          totalCarbs += (food.carbsG * quantityRatio);
          totalFat += (food.fatG * quantityRatio);
          ingredientsWithNutrition++;
        } catch (e) {
          debugPrint('Error calculating nutrition for ${ingredient.ingredientName}: $e');
        }
      }
    }

    // If we have nutrition data for at least some ingredients, calculate per serving
    if (ingredientsWithNutrition > 0 && servings > 0) {
      return {
        'calories': (totalCalories / servings).round().toDouble(),
        'protein': totalProtein / servings,
        'carbs': totalCarbs / servings,
        'fat': totalFat / servings,
      };
    }

    // If no nutrition data available, return null
    return {
      'calories': null,
      'protein': null,
      'carbs': null,
      'fat': null,
    };
  }
}

