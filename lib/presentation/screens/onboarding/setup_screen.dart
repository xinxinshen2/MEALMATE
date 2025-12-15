import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';
import 'package:mealmate/core/services/supabase_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/core/utils/unit_converter.dart';

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isSaving = false;

  // Profile fields
  final _nameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _calorieGoalController = TextEditingController(text: '2000');
  final _waterGoalController = TextEditingController(text: '2500');
  final _targetWeightController = TextEditingController();

  String _selectedGender = 'Male';
  String _selectedActivity = 'Moderate';
  DateTime _selectedDate = DateTime(1990, 5, 15);
  int _waterReminderInterval = 2;
  bool _mealRemindersEnabled = true;
  TimeOfDay _breakfastTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _lunchTime = const TimeOfDay(hour: 12, minute: 30);
  TimeOfDay _dinnerTime = const TimeOfDay(hour: 19, minute: 0);
  String _weightGoalType = 'maintain';
  String _macroDistribution = 'standard';

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _calorieGoalController.dispose();
    _waterGoalController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  Future<void> _completeSetup() async {
    if (!_validateCurrentPage()) return;

    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      final userId = SupabaseService.currentUser?.id;
      if (userId == null || userId.isEmpty) {
        if (mounted) {
          EnhancedSnackBar.showError(
            context,
            message: 'Please log in to continue',
          );
        }
        return;
      }

      final notifier = ref.read(userProfileProvider.notifier);
      final goalsNotifier = ref.read(healthGoalsProvider.notifier);
      final settingsNotifier = ref.read(appSettingsProvider.notifier);
      final currentSettings = ref.read(appSettingsProvider);

      // Save profile data
      await notifier.updateName(_nameController.text.trim());
      await notifier.updateGender(_selectedGender);
      final height = UnitConverter.parseHeight(_heightController.text, currentSettings.units);
      final weight = UnitConverter.parseWeight(_weightController.text, currentSettings.units);
      await notifier.updateHeight(height);
      await notifier.updateWeight(weight);
      await notifier.updateBirthDate(_selectedDate);
      await notifier.updateActivityLevel(_selectedActivity);

      // Save health goals
      goalsNotifier.updateWeightGoalType(_weightGoalType);
      goalsNotifier.updateMacroDistribution(_macroDistribution);
      goalsNotifier.updateCalorieGoal(int.tryParse(_calorieGoalController.text) ?? 2000);
      final waterGoal = UnitConverter.parseVolume(_waterGoalController.text, currentSettings.units);
      goalsNotifier.updateWaterGoal(waterGoal.round());
      final targetWeightInput = _targetWeightController.text;
      if (targetWeightInput.isNotEmpty) {
        final targetWeight = UnitConverter.parseWeight(targetWeightInput, currentSettings.units);
        goalsNotifier.updateTargetWeight(targetWeight);
      }

      // Save app settings
      await settingsNotifier.updateWaterReminderInterval(_waterReminderInterval);
      await settingsNotifier.toggleMealReminders(_mealRemindersEnabled);
      await settingsNotifier.updateMealReminderTimes(
        breakfastTime: '${_breakfastTime.hour.toString().padLeft(2, '0')}:${_breakfastTime.minute.toString().padLeft(2, '0')}',
        lunchTime: '${_lunchTime.hour.toString().padLeft(2, '0')}:${_lunchTime.minute.toString().padLeft(2, '0')}',
        dinnerTime: '${_dinnerTime.hour.toString().padLeft(2, '0')}:${_dinnerTime.minute.toString().padLeft(2, '0')}',
      );

      // Mark setup as complete
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('setup_completed', true);

      if (mounted) {
        context.go('/');
      }
    } catch (e) {
      if (mounted) {
        EnhancedSnackBar.showError(
          context,
          message: 'Error saving data: $e',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  bool _validateCurrentPage() {
    switch (_currentPage) {
      case 0: // Basic Info
        if (_nameController.text.trim().isEmpty) {
          EnhancedSnackBar.showWarning(
            context,
            message: 'Please enter your name',
          );
          return false;
        }
        return true;
      case 1: // Physical Stats
        if (_heightController.text.isEmpty || double.tryParse(_heightController.text) == null) {
          EnhancedSnackBar.showWarning(
            context,
            message: 'Please enter a valid height',
          );
          return false;
        }
        if (_weightController.text.isEmpty || double.tryParse(_weightController.text) == null) {
          EnhancedSnackBar.showWarning(
            context,
            message: 'Please enter a valid weight',
          );
          return false;
        }
        return true;
      case 2: // Goals
        if (_calorieGoalController.text.isEmpty || int.tryParse(_calorieGoalController.text) == null) {
          EnhancedSnackBar.showWarning(
            context,
            message: 'Please enter a valid calorie goal',
          );
          return false;
        }
        if (_waterGoalController.text.isEmpty || int.tryParse(_waterGoalController.text) == null) {
          EnhancedSnackBar.showWarning(
            context,
            message: 'Please enter a valid water goal',
          );
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        elevation: 0,
        leading: _currentPage > 0
            ? IconButton(
                icon: Icon(
                  Icons.arrow_back_ios_rounded,
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
                onPressed: () {
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
              )
            : null,
        title: Text(
          'Setup Profile',
          style: AppTypography.headline.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
      ),
      body: Column(
        children: [
          // Progress indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal, vertical: AppSpacing.md),
            child: Row(
              children: List.generate(3, (index) {
                return Expanded(
                  child: Container(
                    height: 4,
                    margin: EdgeInsets.only(right: index < 2 ? AppSpacing.sm : 0),
                    decoration: BoxDecoration(
                      color: index <= _currentPage
                          ? AppColors.primary
                          : (isDark ? AppColors.darkDivider : AppColors.separator),
                      borderRadius: AppSpacing.borderRadiusFull,
                    ),
                  ),
                );
              }),
            ),
          ),

          // Page content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) => setState(() => _currentPage = index),
              children: [
                _buildBasicInfoPage(isDark),
                _buildPhysicalStatsPage(isDark),
                _buildGoalsPage(isDark),
              ],
            ),
          ),

          // Navigation buttons
          Padding(
            padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
            child: Row(
              children: [
                if (_currentPage > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving
                          ? null
                          : () {
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                      ),
                      child: const Text('Back'),
                    ),
                  ),
                if (_currentPage > 0) const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _handleNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(_currentPage < 2 ? 'Next' : 'Complete Setup'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  void _handleNext() {
    if (!_validateCurrentPage()) return;

    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeSetup();
    }
  }

  Widget _buildBasicInfoPage(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Basic Information',
            style: AppTypography.largeTitle.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Let\'s start with some basic information about you',
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Name
          _buildTextField(
            controller: _nameController,
            label: 'Full Name',
            icon: Icons.person_outline_rounded,
            isDark: isDark,
          ),
          const SizedBox(height: AppSpacing.lg),

          // Date of Birth
          _buildDateSelector(isDark),
          const SizedBox(height: AppSpacing.lg),

          // Gender
          Text(
            'Gender',
            style: AppTypography.subhead.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildGenderSelector(isDark),
          const SizedBox(height: AppSpacing.lg),

          // Activity Level
          Text(
            'Activity Level',
            style: AppTypography.subhead.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildActivitySelector(isDark),
        ],
      ),
    );
  }

  Widget _buildPhysicalStatsPage(bool isDark) {
    final height = double.tryParse(_heightController.text) ?? 0;
    final weight = double.tryParse(_weightController.text) ?? 0;
    final bmi = height > 0 ? weight / ((height / 100) * (height / 100)) : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Physical Stats',
            style: AppTypography.largeTitle.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Help us calculate your BMI and personalized goals',
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Height and Weight
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _heightController,
                  label: 'Height (${UnitConverter.getHeightUnit(ref.read(appSettingsProvider).units)})',
                  icon: Icons.height_rounded,
                  keyboardType: TextInputType.number,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _buildTextField(
                  controller: _weightController,
                  label: 'Weight (${UnitConverter.getWeightUnit(ref.read(appSettingsProvider).units)})',
                  icon: Icons.monitor_weight_outlined,
                  keyboardType: TextInputType.number,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // BMI Display - Prominent
          if (height > 0 && weight > 0) _buildBMIDisplay(bmi, isDark),
        ],
      ),
    );
  }

  Widget _buildGoalsPage(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Health Goals',
            style: AppTypography.largeTitle.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Set your daily goals and reminders',
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Calorie Goal
          _buildTextField(
            controller: _calorieGoalController,
            label: 'Daily Calorie Goal',
            icon: Icons.local_fire_department_rounded,
            keyboardType: TextInputType.number,
            isDark: isDark,
            suffix: 'kcal',
          ),
          const SizedBox(height: AppSpacing.lg),

          // Water Goal
          _buildTextField(
            controller: _waterGoalController,
            label: 'Daily Water Goal',
            icon: Icons.water_drop_rounded,
            keyboardType: TextInputType.number,
            isDark: isDark,
            suffix: UnitConverter.getVolumeUnit(ref.read(appSettingsProvider).units),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Target Weight
          _buildTextField(
            controller: _targetWeightController,
            label: 'Target Weight (optional)',
            icon: Icons.flag_rounded,
            keyboardType: TextInputType.number,
            isDark: isDark,
            suffix: UnitConverter.getWeightUnit(ref.read(appSettingsProvider).units),
          ),
          const SizedBox(height: AppSpacing.xl),

          // Weight Goal Type Selection
          _buildSectionHeader('Weight Goal', isDark),
          const SizedBox(height: AppSpacing.md),
          _buildWeightGoalSelector(isDark),
          const SizedBox(height: AppSpacing.lg),

          // Macro Distribution Selection
          _buildSectionHeader('Macro Distribution', isDark),
          const SizedBox(height: AppSpacing.md),
          _buildMacroDistributionSelector(isDark),
          const SizedBox(height: AppSpacing.xl),

          // Calculate Recommended Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _calculateRecommendedGoals,
              icon: const Icon(Icons.calculate_rounded),
              label: const Text('Calculate Recommended Goals'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(AppSpacing.md),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Water Reminder
          _buildSectionHeader('Water Reminder', isDark),
          const SizedBox(height: AppSpacing.md),
          _buildWaterReminderSelector(isDark),
          const SizedBox(height: AppSpacing.lg),

          // Meal Reminders
          _buildSectionHeader('Meal Reminders', isDark),
          const SizedBox(height: AppSpacing.md),
          _buildMealReminderToggle(isDark),
          if (_mealRemindersEnabled) ...[
            const SizedBox(height: AppSpacing.md),
            _buildMealReminderTimeSelector(isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
    String? suffix,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: AppTypography.body.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                labelText: label,
                border: InputBorder.none,
                suffixText: suffix,
                labelStyle: AppTypography.subhead.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(bool isDark) {
    return GestureDetector(
      onTap: () => _selectDate(isDark),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: AppSpacing.borderRadiusMd,
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded, color: AppColors.primary, size: 24),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Date of Birth',
                    style: AppTypography.subhead.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('MMMM d, yyyy').format(_selectedDate),
                    style: AppTypography.body.copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(bool isDark) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: isDark ? AppColors.darkSurface : AppColors.surface,
              onSurface: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Widget _buildGenderSelector(bool isDark) {
    return Row(
      children: ['Male', 'Female', 'Other'].map((gender) {
        final isSelected = _selectedGender == gender;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: gender != 'Other' ? AppSpacing.sm : 0),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedGender = gender);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary
                      : (isDark ? AppColors.darkSurface : AppColors.surface),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Center(
                  child: Text(
                    gender,
                    style: AppTypography.headline.copyWith(
                      color: isSelected
                          ? Colors.white
                          : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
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

  Widget _buildActivitySelector(bool isDark) {
    final activities = [
      'Sedentary',
      'Lightly Active',
      'Moderate',
      'Very Active',
      'Extremely Active',
    ];

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: activities.map((activity) {
        final isSelected = _selectedActivity == activity;
        return GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() => _selectedActivity = activity);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? AppColors.darkSurface : AppColors.surface),
              borderRadius: AppSpacing.borderRadiusSm,
            ),
            child: Text(
              activity,
              style: AppTypography.subhead.copyWith(
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBMIDisplay(double bmi, bool isDark) {
    String bmiCategory;
    Color bmiColor;

    if (bmi < 18.5) {
      bmiCategory = 'Underweight';
      bmiColor = AppColors.info;
    } else if (bmi < 25) {
      bmiCategory = 'Normal';
      bmiColor = AppColors.success;
    } else if (bmi < 30) {
      bmiCategory = 'Overweight';
      bmiColor = AppColors.warning;
    } else {
      bmiCategory = 'Obese';
      bmiColor = AppColors.error;
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: bmiColor.withAlpha(26),
        borderRadius: AppSpacing.borderRadiusLg,
        border: Border.all(color: bmiColor.withAlpha(77), width: 2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.analytics_rounded, color: bmiColor, size: 32),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your BMI',
                    style: AppTypography.caption1.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    bmi.toStringAsFixed(1),
                    style: AppTypography.headline1.copyWith(
                      color: bmiColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: bmiColor,
              borderRadius: AppSpacing.borderRadiusFull,
            ),
            child: Text(
              bmiCategory,
              style: AppTypography.headline.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaterReminderSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Column(
        children: [1, 2, 3, 4].map((hours) {
          final isSelected = _waterReminderInterval == hours;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _waterReminderInterval = hours);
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
                      Icon(Icons.check_circle_rounded, color: AppColors.water),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMealReminderToggle(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Row(
        children: [
          Icon(Icons.restaurant_rounded, color: AppColors.breakfastColor, size: 24),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'Enable meal reminders',
              style: AppTypography.body.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
          Switch.adaptive(
            value: _mealRemindersEnabled,
            onChanged: (value) {
              HapticFeedback.selectionClick();
              setState(() => _mealRemindersEnabled = value);
            },
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildMealReminderTimeSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Column(
        children: [
          _buildTimeSelector(
            label: 'Breakfast',
            icon: Icons.wb_sunny_rounded,
            iconColor: AppColors.breakfastColor,
            time: _breakfastTime,
            isDark: isDark,
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _breakfastTime,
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
                setState(() => _breakfastTime = picked);
                HapticFeedback.selectionClick();
              }
            },
          ),
          const Divider(height: AppSpacing.lg),
          _buildTimeSelector(
            label: 'Lunch',
            icon: Icons.lunch_dining_rounded,
            iconColor: AppColors.lunchColor,
            time: _lunchTime,
            isDark: isDark,
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _lunchTime,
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
                setState(() => _lunchTime = picked);
                HapticFeedback.selectionClick();
              }
            },
          ),
          const Divider(height: AppSpacing.lg),
          _buildTimeSelector(
            label: 'Dinner',
            icon: Icons.dinner_dining_rounded,
            iconColor: AppColors.dinnerColor,
            time: _dinnerTime,
            isDark: isDark,
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: _dinnerTime,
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
                setState(() => _dinnerTime = picked);
                HapticFeedback.selectionClick();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSelector({
    required String label,
    required IconData icon,
    required Color iconColor,
    required TimeOfDay time,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppSpacing.borderRadiusSm,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: AppTypography.body.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
              style: AppTypography.body.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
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

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: AppTypography.title3.copyWith(
        color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
      ),
    );
  }

  Widget _buildWeightGoalSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildGoalTypeOption(
              'lose',
              'Lose Weight',
              Icons.trending_down_rounded,
              AppColors.error,
              isDark,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _buildGoalTypeOption(
              'maintain',
              'Maintain',
              Icons.trending_flat_rounded,
              AppColors.primary,
              isDark,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _buildGoalTypeOption(
              'gain',
              'Gain Weight',
              Icons.trending_up_rounded,
              AppColors.success,
              isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalTypeOption(
    String value,
    String label,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    final isSelected = _weightGoalType == value;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _weightGoalType = value);
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withAlpha(26)
              : (isDark ? AppColors.darkInputBackground : AppColors.inputBackground),
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(
            color: isSelected ? color : (isDark ? AppColors.darkDivider : AppColors.separator),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : AppColors.textSecondary, size: 24),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.caption1.copyWith(
                color: isSelected
                    ? color
                    : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroDistributionSelector(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Column(
        children: [
          _buildMacroOption(
            'standard',
            'Standard',
            '25% Protein, 50% Carbs, 25% Fat',
            isDark,
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildMacroOption(
            'high_protein',
            'High Protein',
            '35% Protein, 35% Carbs, 30% Fat',
            isDark,
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildMacroOption(
            'low_carb',
            'Low Carb',
            '30% Protein, 20% Carbs, 50% Fat',
            isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildMacroOption(
    String value,
    String title,
    String description,
    bool isDark,
  ) {
    final isSelected = _macroDistribution == value;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() => _macroDistribution = value);
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withAlpha(26)
              : (isDark ? AppColors.darkInputBackground : AppColors.inputBackground),
          borderRadius: AppSpacing.borderRadiusMd,
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : (isDark ? AppColors.darkDivider : AppColors.separator),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.headline.copyWith(
                      color: isSelected
                          ? AppColors.primary
                          : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: AppTypography.caption1.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _calculateRecommendedGoals() {
    HapticFeedback.mediumImpact();
    
    // First, we need to save the profile data temporarily to calculate recommendations
    final prefs = ref.read(userPreferencesProvider);
    
    // Temporarily update preferences with current form data for calculation
    final currentSettings = ref.read(appSettingsProvider);
    final height = UnitConverter.parseHeight(_heightController.text, currentSettings.units);
    final weight = UnitConverter.parseWeight(_weightController.text, currentSettings.units);
    
    // Temporarily set values for calculation
    prefs.height = height;
    prefs.weight = weight;
    prefs.gender = _selectedGender;
    prefs.birthDate = _selectedDate;
    prefs.activityLevel = _selectedActivity;
    prefs.weightGoalType = _weightGoalType;
    prefs.macroDistribution = _macroDistribution;
    
    // Calculate recommended goals
    final goalsNotifier = ref.read(healthGoalsProvider.notifier);
    goalsNotifier.updateWeightGoalType(_weightGoalType);
    goalsNotifier.updateMacroDistribution(_macroDistribution);
    goalsNotifier.calculateRecommended();
    
    // Get calculated goals
    final goals = ref.read(healthGoalsProvider);
    
    // Update form fields with calculated values
    setState(() {
      _calorieGoalController.text = goals.calorieGoal.toString();
      if (currentSettings.units == 'Imperial') {
        _waterGoalController.text = UnitConverter.mlToOunces(goals.waterGoal.toDouble()).round().toString();
        if (goals.targetWeight > 0) {
          _targetWeightController.text = UnitConverter.kgToPounds(goals.targetWeight).toStringAsFixed(1);
        }
      } else {
        _waterGoalController.text = goals.waterGoal.toString();
        if (goals.targetWeight > 0) {
          _targetWeightController.text = goals.targetWeight.toStringAsFixed(1);
        }
      }
    });

    EnhancedSnackBar.showInfo(
      context,
      message: 'Goals calculated based on your profile and preferences',
    );
  }
}

