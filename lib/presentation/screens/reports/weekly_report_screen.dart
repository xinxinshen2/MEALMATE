import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/data/models/weekly_report_model.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';
import 'package:mealmate/presentation/widgets/loading/skeleton_loader.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/presentation/widgets/buttons/action_button_bar.dart';
import 'package:mealmate/core/theme/dialog_theme.dart' as app_dialog;
import 'package:mealmate/core/services/user_preferences_service.dart';
import 'package:mealmate/core/utils/unit_converter.dart';
import 'package:intl/intl.dart';

class WeeklyReportScreen extends ConsumerStatefulWidget {
  const WeeklyReportScreen({super.key});

  @override
  ConsumerState<WeeklyReportScreen> createState() => _WeeklyReportScreenState();
}

class _WeeklyReportScreenState extends ConsumerState<WeeklyReportScreen> {
  DateTime _weekStart = DateTime.now().subtract(
    Duration(days: DateTime.now().weekday - 1),
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final weekEnd = _weekStart.add(const Duration(days: 6));
    final dateFormat = DateFormat('MMM d');
    final reportAsync = ref.watch(weeklyReportProvider(_weekStart));
    final goals = ref.watch(healthGoalsProvider);
    final settings = ref.watch(appSettingsProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFF8F5EF),
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFF8F5EF),
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () {
            HapticFeedback.lightImpact();
            context.go('/');
          },
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        title: Text(
          'Insights',
          style: AppTypography.headline.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.ios_share_rounded,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              _showShareReportDialog(context, isDark);
            },
          ),
        ],
      ),
      body: reportAsync.when(
        data: (report) => SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Week Selector
            _buildWeekSelector(dateFormat, weekEnd, isDark),
            const SizedBox(height: 28),

            // Health Score Card
            _buildHealthScoreCard(report, goals, isDark),
            const SizedBox(height: 28),

            // Summary Stats
            _buildSummaryStats(report, settings.units, isDark),
            const SizedBox(height: 28),

            // Daily Calories Chart
            _buildSectionHeader('Calorie Trend', isDark),
            const SizedBox(height: 16),
            _buildCaloriesChart(report, goals.calorieGoal, isDark),
            const SizedBox(height: 28),

            // Nutrient Distribution
            _buildSectionHeader('Nutrients', isDark),
            const SizedBox(height: 16),
            _buildNutrientSection(report, goals, isDark),
            const SizedBox(height: 28),

            // AI Insights
            _buildSectionHeader('AI Insights', isDark),
            const SizedBox(height: 16),
            _buildInsightsList(report, goals, isDark),
            
            const SizedBox(height: 120),
          ],
          ),
        ),
        loading: () => SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: SkeletonList(itemCount: 5),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              Text('Error loading report', style: AppTypography.body),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.refresh(weeklyReportProvider(_weekStart)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeekSelector(DateFormat dateFormat, DateTime weekEnd, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: const Color(0x14000000),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(
              Icons.chevron_left_rounded,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(() {
                _weekStart = _weekStart.subtract(const Duration(days: 7));
              });
            },
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: EdgeInsets.zero,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              '${dateFormat.format(_weekStart)} - ${dateFormat.format(weekEnd)}',
              style: AppTypography.headline.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.chevron_right_rounded,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(() {
                _weekStart = _weekStart.add(const Duration(days: 7));
              });
            },
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 0),
      child: Text(
        title,
        style: AppTypography.title2.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.darkTextPrimary : const Color(0xFF333333),
        ),
      ),
    );
  }

  Widget _buildHealthScoreCard(WeeklyReport report, HealthGoals goals, bool isDark) {
    // Calculate health score based on goal compliance
    final calorieCompliance = goals.calorieGoal > 0 
        ? (report.avgDailyCalories / goals.calorieGoal).clamp(0.0, 1.0)
        : 0.0;
    final waterCompliance = goals.waterGoal > 0
        ? (report.avgDailyWaterMl / goals.waterGoal).clamp(0.0, 1.0)
        : 0.0;
    final proteinCompliance = goals.proteinGoal > 0
        ? (report.avgProteinG / goals.proteinGoal).clamp(0.0, 1.0)
        : 0.0;
    
    // Health score: average of all compliances, weighted
    final healthScore = ((calorieCompliance * 0.4 + waterCompliance * 0.3 + proteinCompliance * 0.3) * 100).round();
    final healthScoreNormalized = healthScore / 100.0;
    
    String message;
    if (healthScore >= 80) {
      message = 'Great week! Keep it up! 🎉';
    } else if (healthScore >= 60) {
      message = 'Good progress! You\'re on track! 💪';
    } else {
      message = 'Keep going! Every day counts! 🌱';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF4C8F56),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0x14000000),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Health Score',
                  style: AppTypography.subhead.copyWith(
                    fontSize: 14,
                    color: const Color(0xFFE7F7E9),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '$healthScore',
                  style: AppTypography.statsLarge.copyWith(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: AppTypography.subhead.copyWith(
                    fontSize: 14,
                    color: const Color(0xFFE7F7E9),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120,
                  height: 120,
                  child: CircularProgressIndicator(
                    value: healthScoreNormalized,
                    strokeWidth: 12,
                    backgroundColor: Colors.white.withAlpha(51),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStats(WeeklyReport report, String unitSystem, bool isDark) {
    // Format water based on unit system
    final waterDisplay = unitSystem == 'Imperial'
        ? UnitConverter.formatVolumeDecimal(report.totalWaterMl.toDouble(), unitSystem)
        : '${(report.totalWaterMl / 1000).toStringAsFixed(1)} L';
    
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Calories',
            _formatNumber(report.totalCalories),
            'kcal',
            const Color(0xFF4C8F56),
            Icons.local_fire_department_rounded,
            isDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Water',
            waterDisplay.split(' ')[0],
            waterDisplay.split(' ').length > 1 ? waterDisplay.split(' ')[1] : 'L',
            const Color(0xFF4C8F56),
            Icons.water_drop_rounded,
            isDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Active',
            '${report.activeDays}/7',
            'days',
            const Color(0xFF4C8F56),
            Icons.check_circle_rounded,
            isDark,
          ),
        ),
      ],
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }

  Widget _buildStatCard(
    String title,
    String value,
    String unit,
    Color color,
    IconData icon,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: const Color(0x14000000),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: const Color(0xFF4C8F56),
            size: 24,
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTypography.title3.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkTextPrimary : const Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            unit,
            style: AppTypography.caption1.copyWith(
              fontSize: 13,
              color: isDark ? AppColors.darkTextTertiary : const Color(0xFF7C7C7C),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTypography.caption2.copyWith(
              fontSize: 13,
              color: isDark ? AppColors.darkTextSecondary : const Color(0xFF7C7C7C),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCaloriesChart(WeeklyReport report, int calorieGoal, bool isDark) {
    final dailyCalories = report.dailyBreakdown.map((d) => d.calories).toList();
    final maxCalories = dailyCalories.isEmpty 
        ? 3000 
        : (dailyCalories.reduce((a, b) => a > b ? a : b) * 1.2).round().clamp(2000, 5000);

    return Container(
      height: 200,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: const Color(0x14000000),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxCalories.toDouble(),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              tooltipBgColor: isDark ? AppColors.darkSurface : AppColors.surface,
              tooltipRoundedRadius: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '${rod.toY.toInt()} kcal',
                  AppTypography.caption1.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                  if (value.toInt() >= 0 && value.toInt() < days.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      days[value.toInt()],
                      style: AppTypography.caption1.copyWith(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                      ),
                    ),
                  );
                  }
                  return const SizedBox();
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            horizontalInterval: (maxCalories / 4).round().toDouble(),
            getDrawingHorizontalLine: (value) => FlLine(
              color: isDark ? AppColors.darkDivider : const Color(0xFFE8E2D8),
              strokeWidth: 1,
              dashArray: [5, 5],
            ),
          ),
          extraLinesData: ExtraLinesData(
            horizontalLines: calorieGoal > 0 ? [
              HorizontalLine(
                y: calorieGoal.toDouble(),
                color: const Color(0xFFE67F7F),
                strokeWidth: 2,
                dashArray: [8, 4],
              ),
            ] : [],
          ),
          barGroups: dailyCalories.asMap().entries.map((entry) {
            final isOverGoal = calorieGoal > 0 && entry.value > calorieGoal;
            return BarChartGroupData(
              x: entry.key,
              barRods: [
                BarChartRodData(
                  toY: entry.value.toDouble(),
                  color: isOverGoal ? const Color(0xFFE67F7F) : const Color(0xFF4C8F56),
                  width: 24,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildNutrientSection(WeeklyReport report, HealthGoals goals, bool isDark) {
    final totalMacros = report.avgCarbsG + report.avgProteinG + report.avgFatG;
    final carbsPercent = totalMacros > 0 ? (report.avgCarbsG / totalMacros * 100).round() : 0;
    final proteinPercent = totalMacros > 0 ? (report.avgProteinG / totalMacros * 100).round() : 0;
    final fatPercent = totalMacros > 0 ? (report.avgFatG / totalMacros * 100).round() : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: const Color(0x14000000),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: totalMacros > 0 ? PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 42,
                sections: [
                  PieChartSectionData(
                    value: report.avgCarbsG,
                    color: const Color(0xFFE8A26D),
                    title: '',
                    radius: 39,
                  ),
                  PieChartSectionData(
                    value: report.avgProteinG,
                    color: const Color(0xFFD4838A),
                    title: '',
                    radius: 39,
                  ),
                  PieChartSectionData(
                    value: report.avgFatG,
                    color: const Color(0xFFA899D9),
                    title: '',
                    radius: 39,
                  ),
                ],
              ),
            ) : const Center(
              child: Text('No data'),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNutrientRow('Carbs', '$carbsPercent%', report.avgCarbsG.round(), goals.carbsGoal, const Color(0xFFE8A26D), isDark),
                const SizedBox(height: 12),
                _buildNutrientRow('Protein', '$proteinPercent%', report.avgProteinG.round(), goals.proteinGoal, const Color(0xFFD4838A), isDark),
                const SizedBox(height: 12),
                _buildNutrientRow('Fat', '$fatPercent%', report.avgFatG.round(), goals.fatGoal, const Color(0xFFA899D9), isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientRow(
    String label,
    String percentage,
    int value,
    int goal,
    Color color,
    bool isDark,
  ) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTypography.subhead.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.darkTextPrimary : const Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${value}g avg',
                          style: AppTypography.caption1.copyWith(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextTertiary : const Color(0xFF7C7C7C),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '/ ${goal}g goal',
                          style: AppTypography.caption1.copyWith(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextTertiary : const Color(0xFF7C7C7C),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                percentage,
                style: AppTypography.subhead.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInsightsList(WeeklyReport report, HealthGoals goals, bool isDark) {
    final insights = <Widget>[];

    // Only show insights if user has logged data for at least 3 days
    if (report.activeDays < 3) {
      insights.add(_buildInsightCard(
        icon: Icons.lightbulb_rounded,
        color: AppColors.info,
        title: 'Build the habit',
        message: 'Log meals and water for at least 3 days to see personalized insights!',
        isDark: isDark,
      ));
      return Column(children: insights);
    }

    // Water insight - only if there's meaningful water data
    if (report.totalWaterMl > 0) {
      final waterPercent = goals.waterGoal > 0 
          ? (report.avgDailyWaterMl / goals.waterGoal * 100)
          : 0;
      
      if (waterPercent >= 90) {
        insights.add(_buildInsightCard(
          icon: Icons.thumb_up_rounded,
          color: AppColors.success,
          title: 'Great hydration!',
          message: 'You met your water goal consistently this week.',
          isDark: isDark,
        ));
      } else if (waterPercent < 70) {
        final waterDiff = goals.waterGoal - report.avgDailyWaterMl;
        insights.add(_buildInsightCard(
          icon: Icons.warning_amber_rounded,
          color: AppColors.warning,
          title: 'Hydration reminder',
          message: 'Your water intake was ${(waterDiff / 1000).toStringAsFixed(1)}L below target. Aim for ${(goals.waterGoal / 1000).toStringAsFixed(1)}L daily.',
          isDark: isDark,
        ));
      }
    }

    // Protein insight - only if there's meaningful protein data
    if (report.avgProteinG > 0 && goals.proteinGoal > 0) {
      final proteinDiff = report.avgProteinG - goals.proteinGoal;
      if (proteinDiff < -15) {
        insights.add(_buildInsightCard(
          icon: Icons.warning_amber_rounded,
          color: AppColors.warning,
          title: 'Protein deficit',
          message: 'Protein intake was ${proteinDiff.abs().toStringAsFixed(0)}g below target on average.',
          isDark: isDark,
        ));
      } else if (proteinDiff > 15) {
        insights.add(_buildInsightCard(
          icon: Icons.thumb_up_rounded,
          color: AppColors.success,
          title: 'Excellent protein!',
          message: 'You exceeded your protein goal by ${proteinDiff.toStringAsFixed(0)}g on average.',
          isDark: isDark,
        ));
      }
    }

    // Calorie insight - only if there's meaningful calorie data and significant difference
    if (report.avgDailyCalories > 0 && goals.calorieGoal > 0) {
      final calorieDiff = report.avgDailyCalories - goals.calorieGoal;
      final caloriePercentDiff = (calorieDiff.abs() / goals.calorieGoal * 100);
      
      // Only show if difference is more than 15% of goal
      if (caloriePercentDiff > 15) {
        if (calorieDiff > 0) {
          insights.add(_buildInsightCard(
            icon: Icons.info_rounded,
            color: AppColors.info,
            title: 'Calorie intake',
            message: 'You consumed ${calorieDiff.toStringAsFixed(0)} more calories than your goal on average (${caloriePercentDiff.toStringAsFixed(0)}% over).',
            isDark: isDark,
          ));
        } else {
          insights.add(_buildInsightCard(
            icon: Icons.info_rounded,
            color: AppColors.info,
            title: 'Calorie intake',
            message: 'You consumed ${calorieDiff.abs().toStringAsFixed(0)} fewer calories than your goal on average (${caloriePercentDiff.toStringAsFixed(0)}% under).',
            isDark: isDark,
          ));
        }
      }
    }

    // Active days insight
    if (report.activeDays >= 6) {
      insights.add(_buildInsightCard(
        icon: Icons.emoji_events_rounded,
        color: AppColors.success,
        title: 'Consistency champion!',
        message: 'You logged meals ${report.activeDays} out of 7 days this week. Keep it up!',
          isDark: isDark,
      ));
    } else if (report.activeDays >= 3 && report.activeDays < 5) {
      insights.add(_buildInsightCard(
          icon: Icons.lightbulb_rounded,
          color: AppColors.info,
        title: 'Build the habit',
        message: 'Try logging at least one meal per day to track your progress better.',
        isDark: isDark,
      ));
    }

    if (insights.isEmpty) {
      insights.add(_buildInsightCard(
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
        title: 'On track!',
        message: 'Your nutrition data looks balanced this week. Keep up the great work!',
          isDark: isDark,
      ));
    }

    return Column(
      children: insights.asMap().entries.map((entry) {
        return Padding(
          padding: EdgeInsets.only(bottom: entry.key < insights.length - 1 ? 16 : 0),
          child: entry.value,
        );
      }).toList(),
    );
  }

  Widget _buildInsightCard({
    required IconData icon,
    required Color color,
    required String title,
    required String message,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: const Color(0x14000000),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F9F4),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: const Color(0xFF4C8F56),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.headline.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextPrimary : const Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: AppTypography.subhead.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: isDark ? AppColors.darkTextSecondary : const Color(0xFF7C7C7C),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showShareReportDialog(BuildContext context, bool isDark) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
        shape: app_dialog.AppDialogTheme.shape,
        titlePadding: app_dialog.AppDialogTheme.titlePadding,
        contentPadding: app_dialog.AppDialogTheme.contentPadding,
        actionsPadding: app_dialog.AppDialogTheme.actionsPadding,
        title: Text(
          'Share Weekly Report',
          style: AppTypography.title2.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        content: SizedBox(
          width: app_dialog.AppDialogTheme.getDialogWidth(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Share your weekly health insights with friends or export your data.',
                style: AppTypography.subhead.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildShareButton(
                  context,
                  Icons.image_rounded,
                  'Image',
                  isDark,
                  () {
                    Navigator.pop(context);
                    EnhancedSnackBar.showSuccess(
                      context,
                      message: 'Report saved as image!',
                    );
                  },
                ),
                _buildShareButton(
                  context,
                  Icons.description_rounded,
                  'PDF',
                  isDark,
                  () {
                    Navigator.pop(context);
                    EnhancedSnackBar.showInfo(
                      context,
                      message: 'PDF export coming soon!',
                    );
                  },
                ),
                _buildShareButton(
                  context,
                  Icons.share_rounded,
                  'Share',
                  isDark,
                  () {
                    Navigator.pop(context);
                    EnhancedSnackBar.showInfo(
                      context,
                      message: 'Opening share options...',
                    );
                  },
                ),
              ],
            ),
            ],
          ),
        ),
        actions: [
          DialogActions(
            cancelLabel: 'Cancel',
            primaryLabel: 'OK',
            onCancel: () => Navigator.pop(context),
            onPrimary: () => Navigator.pop(context),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildShareButton(
    BuildContext context,
    IconData icon,
    String label,
    bool isDark,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            style: AppTypography.caption1.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
