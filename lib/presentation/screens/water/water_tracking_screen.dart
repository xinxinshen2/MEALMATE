import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/widgets/loading/skeleton_loader.dart';
import 'package:mealmate/presentation/widgets/animations/animated_button.dart';
import 'package:mealmate/presentation/widgets/animations/animated_card.dart';
import 'package:mealmate/core/utils/unit_converter.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';
import 'package:mealmate/presentation/widgets/buttons/action_button_bar.dart';
import 'package:mealmate/core/theme/dialog_theme.dart' as app_dialog;

class WaterTrackingScreen extends ConsumerStatefulWidget {
  const WaterTrackingScreen({super.key});

  @override
  ConsumerState<WaterTrackingScreen> createState() => _WaterTrackingScreenState();
}

class _WaterTrackingScreenState extends ConsumerState<WaterTrackingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;
  double _previousPercentage = 0.0;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _progressAnimation = Tween<double>(begin: 0.0, end: 0.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  void _animateProgress(double newPercentage) {
    _progressAnimation = Tween<double>(
      begin: _previousPercentage,
      end: newPercentage,
    ).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeOutCubic),
    );
    _progressController.forward(from: 0.0);
    _previousPercentage = newPercentage;
  }

  @override
  Widget build(BuildContext context) {
    final waterAsync = ref.watch(todayWaterSummaryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Animate progress when data changes
    waterAsync.whenData((water) {
      final percentage = water.goal > 0 
          ? (water.consumed / water.goal * 100).clamp(0.0, 100.0) 
          : 0.0;
      if (percentage != _previousPercentage) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _animateProgress(percentage);
        });
      }
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => context.go('/'),
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        title: Text(
          'Water',
          style: AppTypography.headline.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        elevation: 0,
      ),
      body: waterAsync.when(
        data: (water) => _buildContent(context, ref, water, isDark),
        loading: () => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: Column(
            children: [
              SkeletonLoader(width: double.infinity, height: 200),
              const SizedBox(height: AppSpacing.lg),
              SkeletonLoader(width: double.infinity, height: 100),
            ],
          ),
        ),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.error,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Failed to load data',
                style: AppTypography.headline.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => ref.refresh(todayWaterSummaryProvider),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, water, bool isDark) {
    final percentage = water.goal > 0 
        ? (water.consumed / water.goal * 100).clamp(0.0, 100.0) 
        : 0.0;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
      child: Column(
        children: [
          // Water progress circle
          const SizedBox(height: AppSpacing.lg),
          _buildWaterCircle(context, ref, water, percentage, isDark),
          const SizedBox(height: AppSpacing.xxl),

          // Quick add buttons
          Text(
            'Quick Add',
            style: AppTypography.title3.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _buildQuickAddButtons(context, ref, isDark),
          const SizedBox(height: AppSpacing.xl),

          // Today's log
          _buildTodayLog(context, ref, water, isDark),
        ],
      ),
    );
  }

  Widget _buildWaterCircle(
    BuildContext context,
    WidgetRef ref,
    water,
    double percentage,
    bool isDark,
  ) {
    final settings = ref.watch(appSettingsProvider);
    return AnimatedBuilder(
      animation: _progressAnimation,
      builder: (context, child) {
        final animatedPercentage = _progressAnimation.value;
        return Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isDark ? AppColors.darkSurface : AppColors.surface,
            boxShadow: isDark ? null : [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Progress ring
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: animatedPercentage / 100,
                  strokeWidth: 12,
                  backgroundColor: isDark 
                      ? AppColors.darkInputBackground 
                      : AppColors.inputBackground,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.water),
                  strokeCap: StrokeCap.round,
                ),
              ),
          // Center content
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.water_drop_rounded,
                color: AppColors.water,
                size: 32,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                settings.units == 'Imperial'
                    ? UnitConverter.formatVolumeDecimal(UnitConverter.mlToOunces(water.consumed.toDouble()), settings.units)
                    : '${water.consumed}',
                style: AppTypography.statsLarge.copyWith(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                ),
              ),
              Text(
                '/ ${UnitConverter.formatVolume(water.goal, settings.units)}',
                style: AppTypography.subhead.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.water.withAlpha(26),
                  borderRadius: AppSpacing.borderRadiusFull,
                ),
                child: Text(
                  '${animatedPercentage.toInt()}%',
                  style: AppTypography.caption1.copyWith(
                    color: AppColors.water,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
        );
      },
    );
  }

  Widget _buildQuickAddButtons(BuildContext context, WidgetRef ref, bool isDark) {
    final addWater = ref.read(addWaterEntryProvider);
    final settings = ref.watch(appSettingsProvider);

    // Quick add amounts in ml (will be converted for display)
    final amount1 = 250;
    final amount2 = 500;
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildQuickAddButton(
          context,
          label: settings.units == 'Imperial'
              ? UnitConverter.formatVolume(amount1, settings.units)
              : '$amount1 ml',
          icon: Icons.water_drop_outlined,
          isDark: isDark,
          onTap: () {
            HapticFeedback.mediumImpact();
            addWater(amount1);
          },
        ),
        const SizedBox(width: AppSpacing.md),
        _buildQuickAddButton(
          context,
          label: settings.units == 'Imperial'
              ? UnitConverter.formatVolume(amount2, settings.units)
              : '$amount2 ml',
          icon: Icons.water_drop_rounded,
          isDark: isDark,
          isLarge: true,
          onTap: () {
            HapticFeedback.mediumImpact();
            addWater(amount2);
          },
        ),
        const SizedBox(width: AppSpacing.md),
        _buildQuickAddButton(
          context,
          label: 'Custom',
          icon: Icons.edit_rounded,
          isDark: isDark,
          onTap: () {
            HapticFeedback.lightImpact();
            _showCustomAmountDialog(context, ref);
          },
        ),
      ],
    );
  }

  Widget _buildQuickAddButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool isDark,
    bool isLarge = false,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: isLarge ? 100 : 85,
      child: AnimatedButton(
        onPressed: onTap,
        backgroundColor: isLarge 
            ? AppColors.water 
            : (isDark ? AppColors.darkSurface : AppColors.surface),
        foregroundColor: isLarge 
            ? Colors.white 
            : (isDark ? AppColors.darkTextPrimary : AppColors.water),
        padding: EdgeInsets.symmetric(
          vertical: isLarge ? AppSpacing.lg : AppSpacing.md,
          horizontal: AppSpacing.md,
        ),
        borderRadius: AppSpacing.borderRadiusMd,
        enableHaptic: false, // Already handled in onTap
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isLarge 
                  ? Colors.white 
                  : (isDark ? AppColors.darkTextPrimary : AppColors.water),
              size: isLarge ? 28 : 24,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: AppTypography.caption1.copyWith(
                color: isLarge 
                    ? Colors.white 
                    : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayLog(BuildContext context, WidgetRef ref, water, bool isDark) {
    final settings = ref.watch(appSettingsProvider);
    if (water.entries.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.surface,
          borderRadius: AppSpacing.borderRadiusMd,
        ),
        child: Column(
          children: [
            Icon(
              Icons.water_drop_outlined,
              size: 48,
              color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'No water logged today',
              style: AppTypography.headline.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Tap the buttons above to start tracking',
              style: AppTypography.subhead.copyWith(
                color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              "Today's Log",
              style: AppTypography.headline.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
          const Divider(height: 1),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: water.entries.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              indent: AppSpacing.md,
              color: isDark ? AppColors.darkDivider : AppColors.separator,
            ),
            itemBuilder: (context, index) {
              final entry = water.entries[index];
              return AnimatedCard(
                onTap: null,
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: AppColors.water.withAlpha(26),
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: AppColors.water,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    UnitConverter.formatVolume(entry.amountMl, settings.units),
                    style: AppTypography.headline.copyWith(
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                  trailing: Text(
                    DateFormat('h:mm a').format(entry.loggedAt),
                    style: AppTypography.subhead.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showCustomAmountDialog(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.read(appSettingsProvider);
    final controller = TextEditingController();
    final unit = UnitConverter.getVolumeUnit(settings.units);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Text(
          'Custom Amount',
          style: AppTypography.title2.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Enter amount in $unit',
              suffixText: unit,
              hintStyle: AppTypography.body.copyWith(
                color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              ),
            ),
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Cancel',
            primaryLabel: 'Add',
            onCancel: () => Navigator.pop(context),
            onPrimary: () {
              final input = double.tryParse(controller.text);
              if (input != null && input > 0) {
                HapticFeedback.mediumImpact();
                // Convert to ml for storage
                final amountMl = settings.units == 'Imperial'
                    ? UnitConverter.ouncesToMl(input).round()
                    : input.round();
                ref.read(addWaterEntryProvider)(amountMl);
                Navigator.pop(context);
              }
            },
            isDark: isDark,
          ),
        ],
      ),
    );
  }
}
