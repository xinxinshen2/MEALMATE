import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/core/utils/unit_converter.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';

class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  late double _calorieGoal;
  late double _waterGoal;
  late double _targetWeight;
  late double _proteinGoal;
  late double _carbsGoal;
  late double _fatGoal;
  late String _weightGoalType;
  late String _macroDistribution;

  @override
  void initState() {
    super.initState();
    final goals = ref.read(healthGoalsProvider);
    final settings = ref.read(appSettingsProvider);
    _calorieGoal = goals.calorieGoal.toDouble();
    // Convert water and weight for display based on unit system
    if (settings.units == 'Imperial') {
      _waterGoal = UnitConverter.mlToOunces(goals.waterGoal.toDouble());
      _targetWeight = UnitConverter.kgToPounds(goals.targetWeight);
    } else {
      _waterGoal = goals.waterGoal.toDouble();
      _targetWeight = goals.targetWeight;
    }
    // Clamp macro values to slider ranges to prevent assertion errors
    _proteinGoal = goals.proteinGoal.toDouble().clamp(20.0, 350.0);
    _carbsGoal = goals.carbsGoal.toDouble().clamp(50.0, 600.0);
    _fatGoal = goals.fatGoal.toDouble().clamp(20.0, 250.0);
    _weightGoalType = goals.weightGoalType;
    _macroDistribution = goals.macroDistribution;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(appSettingsProvider);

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
          'Health Goals',
          style: AppTypography.headline.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saveGoals,
            child: Text(
              'Save',
              style: AppTypography.headline.copyWith(color: AppColors.primary),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calorie Goal
            _buildGoalCard(
              title: 'Daily Calorie Goal',
              icon: Icons.local_fire_department_rounded,
              color: AppColors.calories,
              value: _calorieGoal,
              unit: 'kcal',
              min: 1000,
              max: 5000,
              divisions: 80,
              onChanged: (value) => setState(() => _calorieGoal = value),
              isDark: isDark,
            ),
            const SizedBox(height: AppSpacing.md),

            // Water Goal
            _buildGoalCard(
              title: 'Daily Water Goal',
              icon: Icons.water_drop_rounded,
              color: AppColors.water,
              value: _waterGoal,
              unit: UnitConverter.getVolumeUnit(settings.units),
              min: settings.units == 'Imperial' ? 33.8 : 1000, // ~1000ml in oz
              max: settings.units == 'Imperial' ? 169.0 : 5000, // ~5000ml in oz
              divisions: 80,
              onChanged: (value) => setState(() => _waterGoal = value),
              isDark: isDark,
            ),
            const SizedBox(height: AppSpacing.md),

            // Target Weight
            _buildGoalCard(
              title: 'Target Weight',
              icon: Icons.monitor_weight_rounded,
              color: AppColors.primary,
              value: _targetWeight,
              unit: UnitConverter.getWeightUnit(settings.units),
              min: settings.units == 'Imperial' ? 88.2 : 40, // ~40kg in lb
              max: settings.units == 'Imperial' ? 330.7 : 150, // ~150kg in lb
              divisions: 110,
              onChanged: (value) => setState(() => _targetWeight = value),
              isDark: isDark,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Macros Section
            Text(
              'Macro Goals (Daily)',
              style: AppTypography.title3.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Protein
            _buildMacroGoalCard(
              title: 'Protein',
              color: AppColors.protein,
              value: _proteinGoal,
              min: 20,
              max: 350,
              divisions: 330,
              onChanged: (value) => setState(() => _proteinGoal = value),
              isDark: isDark,
            ),
            const SizedBox(height: AppSpacing.sm),

            // Carbs
            _buildMacroGoalCard(
              title: 'Carbohydrates',
              color: AppColors.carbs,
              value: _carbsGoal,
              min: 50,
              max: 600,
              divisions: 550,
              onChanged: (value) => setState(() => _carbsGoal = value),
              isDark: isDark,
            ),
            const SizedBox(height: AppSpacing.sm),

            // Fat
            _buildMacroGoalCard(
              title: 'Fat',
              color: AppColors.fat,
              value: _fatGoal,
              min: 20,
              max: 250,
              divisions: 230,
              onChanged: (value) => setState(() => _fatGoal = value),
              isDark: isDark,
            ),
            const SizedBox(height: AppSpacing.lg),

            // Weight Goal Type Selection
            Text(
              'Weight Goal',
              style: AppTypography.title3.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _buildWeightGoalSelector(isDark),
            const SizedBox(height: AppSpacing.lg),

            // Macro Distribution Selection
            Text(
              'Macro Distribution',
              style: AppTypography.title3.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _buildMacroDistributionSelector(isDark),
            const SizedBox(height: AppSpacing.lg),

            // Info Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.info.withAlpha(26),
                borderRadius: AppSpacing.borderRadiusMd,
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.info.withAlpha(51),
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    child: const Icon(Icons.lightbulb_rounded, color: AppColors.info, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recommended Goals',
                          style: AppTypography.headline.copyWith(
                            color: AppColors.info,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Goals are calculated based on your profile, activity level, weight goal, and macro distribution.',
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
            const SizedBox(height: AppSpacing.md),

            // Calculate Recommended Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _calculateRecommended,
                icon: const Icon(Icons.calculate_rounded),
                label: const Text('Calculate Recommended Goals'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(AppSpacing.md),
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard({
    required String title,
    required IconData icon,
    required Color color,
    required double value,
    required String unit,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: color.withAlpha(26),
                  borderRadius: AppSpacing.borderRadiusSm,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                title,
                style: AppTypography.headline.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value.round().toString(),
                  style: AppTypography.statsLarge.copyWith(color: color),
                ),
                const SizedBox(width: AppSpacing.sm),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    unit,
                    style: AppTypography.body.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color,
              inactiveTrackColor: color.withAlpha(51),
              thumbColor: color,
              overlayColor: color.withAlpha(26),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: (newValue) {
                HapticFeedback.selectionClick();
                onChanged(newValue);
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${min.round()} $unit',
                style: AppTypography.caption1.copyWith(
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
              ),
              Text(
                '${max.round()} $unit',
                style: AppTypography.caption1.copyWith(
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacroGoalCard({
    required String title,
    required Color color,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppSpacing.borderRadiusXs,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.headline.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: color,
                    inactiveTrackColor: color.withAlpha(51),
                    thumbColor: color,
                    overlayColor: color.withAlpha(26),
                    trackHeight: 4,
                  ),
                  child: Slider(
                    value: value,
                    min: min,
                    max: max,
                    divisions: divisions,
                    onChanged: (newValue) {
                      HapticFeedback.selectionClick();
                      onChanged(newValue);
                    },
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 60,
            child: Text(
              '${value.round()}g',
              style: AppTypography.title3.copyWith(color: color),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  void _calculateRecommended() {
    HapticFeedback.mediumImpact();
    
    // Update weight goal type and macro distribution first
    ref.read(healthGoalsProvider.notifier).updateWeightGoalType(_weightGoalType);
    ref.read(healthGoalsProvider.notifier).updateMacroDistribution(_macroDistribution);
    
    // Then calculate recommended goals
    ref.read(healthGoalsProvider.notifier).calculateRecommended();
    final goals = ref.read(healthGoalsProvider);
    final settings = ref.read(appSettingsProvider);
    
    setState(() {
      _calorieGoal = goals.calorieGoal.toDouble();
      // Convert water and weight for display based on unit system
      if (settings.units == 'Imperial') {
        _waterGoal = UnitConverter.mlToOunces(goals.waterGoal.toDouble());
        _targetWeight = UnitConverter.kgToPounds(goals.targetWeight);
      } else {
        _waterGoal = goals.waterGoal.toDouble();
        _targetWeight = goals.targetWeight;
      }
      // Clamp macro values to slider ranges to prevent assertion errors
      _proteinGoal = goals.proteinGoal.toDouble().clamp(20.0, 350.0);
      _carbsGoal = goals.carbsGoal.toDouble().clamp(50.0, 600.0);
      _fatGoal = goals.fatGoal.toDouble().clamp(20.0, 250.0);
      _weightGoalType = goals.weightGoalType;
      _macroDistribution = goals.macroDistribution;
    });

    EnhancedSnackBar.showInfo(
      context,
      message: 'Goals calculated based on your profile and preferences',
    );
  }

  void _saveGoals() {
    HapticFeedback.mediumImpact();
    
    final notifier = ref.read(healthGoalsProvider.notifier);
    final settings = ref.read(appSettingsProvider);
    
    // Convert back to metric for storage
    final waterGoal = settings.units == 'Imperial' 
        ? UnitConverter.ouncesToMl(_waterGoal).round()
        : _waterGoal.round();
    final targetWeight = settings.units == 'Imperial'
        ? UnitConverter.poundsToKg(_targetWeight)
        : _targetWeight;
    
    notifier.updateCalorieGoal(_calorieGoal.round());
    notifier.updateWaterGoal(waterGoal);
    notifier.updateTargetWeight(targetWeight);
    notifier.updateProteinGoal(_proteinGoal.round());
    notifier.updateCarbsGoal(_carbsGoal.round());
    notifier.updateFatGoal(_fatGoal.round());
    notifier.updateWeightGoalType(_weightGoalType);
    notifier.updateMacroDistribution(_macroDistribution);
    
    // Invalidate dependent providers to ensure real-time updates
    ref.invalidate(dashboardSummaryProvider);
    // Note: weeklyReportProvider is a family provider, so we need to invalidate all instances
    // The insight screen will automatically refresh when goals change due to ref.watch
    
    EnhancedSnackBar.showSuccess(
      context,
      message: 'Goals saved successfully!',
    );
    Navigator.pop(context);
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
}
