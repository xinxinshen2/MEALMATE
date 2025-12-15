import 'package:flutter/material.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';

/// Apple-style water progress bar with animated fill
class WaterProgressBar extends StatefulWidget {
  final int consumed;
  final int goal;
  final double height;

  const WaterProgressBar({
    super.key,
    required this.consumed,
    required this.goal,
    this.height = 8,
  });

  @override
  State<WaterProgressBar> createState() => _WaterProgressBarState();
}

class _WaterProgressBarState extends State<WaterProgressBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    final percentage = widget.goal > 0 
        ? (widget.consumed / widget.goal).clamp(0.0, 1.0) 
        : 0.0;

    _animation = Tween<double>(
      begin: 0,
      end: percentage,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward();
  }

  @override
  void didUpdateWidget(WaterProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.consumed != widget.consumed || 
        oldWidget.goal != widget.goal) {
      final percentage = widget.goal > 0 
          ? (widget.consumed / widget.goal).clamp(0.0, 1.0) 
          : 0.0;

      _animation = Tween<double>(
        begin: _animation.value,
        end: percentage,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: isDark 
                ? AppColors.darkInputBackground 
                : AppColors.inputBackground,
            borderRadius: AppSpacing.borderRadiusFull,
          ),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: _animation.value,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.water, AppColors.waterLight],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: AppSpacing.borderRadiusFull,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
