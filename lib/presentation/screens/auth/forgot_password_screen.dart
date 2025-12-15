import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';

enum ResetPasswordStep { enterEmail, enterOtp, setNewPassword, success }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  ResetPasswordStep _currentStep = ResetPasswordStep.enterEmail;

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    if (!_emailFormKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    HapticFeedback.lightImpact();

    final result = await SupabaseService.sendPasswordResetEmail(
      email: _emailController.text.trim(),
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result.success) {
      HapticFeedback.mediumImpact();
      setState(() => _currentStep = ResetPasswordStep.enterOtp);
    } else {
      setState(() => _errorMessage = result.errorMessage);
      HapticFeedback.heavyImpact();
    }
  }

  Future<void> _handleVerifyOtp() async {
    if (_otpController.text.trim().length < 6) {
      setState(() => _errorMessage = 'Please enter the 6-digit code');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    HapticFeedback.lightImpact();

    final result = await SupabaseService.verifyOtp(
      email: _emailController.text.trim(),
      token: _otpController.text.trim(),
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result.success) {
      HapticFeedback.mediumImpact();
      setState(() => _currentStep = ResetPasswordStep.setNewPassword);
    } else {
      setState(() => _errorMessage = result.errorMessage);
      HapticFeedback.heavyImpact();
    }
  }

  Future<void> _handleSetNewPassword() async {
    if (!_passwordFormKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    HapticFeedback.lightImpact();

    final result = await SupabaseService.updatePassword(
      newPassword: _passwordController.text,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result.success) {
      HapticFeedback.mediumImpact();
      setState(() => _currentStep = ResetPasswordStep.success);
    } else {
      setState(() => _errorMessage = result.errorMessage);
      HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.xl),
              
              // Back button
              if (_currentStep != ResetPasswordStep.success)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    if (_currentStep == ResetPasswordStep.enterEmail) {
                      Navigator.of(context).pop();
                    } else if (_currentStep == ResetPasswordStep.enterOtp) {
                      setState(() => _currentStep = ResetPasswordStep.enterEmail);
                    } else if (_currentStep == ResetPasswordStep.setNewPassword) {
                      setState(() => _currentStep = ResetPasswordStep.enterOtp);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.surface,
                      borderRadius: AppSpacing.borderRadiusSm,
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_rounded,
                      size: 20,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    ),
                  ),
                ),
              
              const SizedBox(height: AppSpacing.xxl),

              // Step indicator
              if (_currentStep != ResetPasswordStep.success)
                _buildStepIndicator(isDark),
              
              const SizedBox(height: AppSpacing.xl),

              // Content based on step
              _buildStepContent(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator(bool isDark) {
    final steps = ['Email', 'Verify', 'Password'];
    final currentIndex = _currentStep.index;

    return Row(
      children: List.generate(steps.length, (index) {
        final isActive = index <= currentIndex;
        final isCompleted = index < currentIndex;
        
        return Expanded(
          child: Row(
            children: [
              // Step circle
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isActive ? AppColors.primary : (isDark ? AppColors.darkSurface : AppColors.surface),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isActive ? AppColors.primary : (isDark ? AppColors.darkDivider : AppColors.separator),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                      : Text(
                          '${index + 1}',
                          style: AppTypography.caption1.copyWith(
                            color: isActive ? Colors.white : (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              // Connector line
              if (index < steps.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    color: index < currentIndex 
                        ? AppColors.primary 
                        : (isDark ? AppColors.darkDivider : AppColors.separator),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStepContent(bool isDark) {
    switch (_currentStep) {
      case ResetPasswordStep.enterEmail:
        return _buildEmailStep(isDark);
      case ResetPasswordStep.enterOtp:
        return _buildOtpStep(isDark);
      case ResetPasswordStep.setNewPassword:
        return _buildPasswordStep(isDark);
      case ResetPasswordStep.success:
        return _buildSuccessContent(isDark);
    }
  }

  Widget _buildEmailStep(bool isDark) {
    return Form(
      key: _emailFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(
            icon: Icons.lock_reset_rounded,
            title: 'Forgot Password?',
            subtitle: "Enter your email and we'll send you a verification code.",
            isDark: isDark,
          ),
          
          const SizedBox(height: AppSpacing.xxl),

          // Email field
          _buildLabel('Email', isDark),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            decoration: _buildInputDecoration(
              hint: 'Enter your email',
              icon: Icons.email_outlined,
              isDark: isDark,
            ),
          ),
          
          const SizedBox(height: AppSpacing.md),

          // Error message
          if (_errorMessage != null) _buildErrorMessage(isDark),

          const SizedBox(height: AppSpacing.lg),

          // Send button
          _buildButton(
            text: 'Send Code',
            onPressed: _handleSendOtp,
            isDark: isDark,
          ),
          
          const SizedBox(height: AppSpacing.xl),

          // Back to login
          _buildBackToLoginLink(isDark),
        ],
      ),
    );
  }

  Widget _buildOtpStep(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        _buildHeader(
          icon: Icons.mark_email_read_rounded,
          title: 'Check Your Email',
          subtitle: 'Enter the 6-digit code sent to ${_emailController.text.trim()}',
          isDark: isDark,
        ),
        
        const SizedBox(height: AppSpacing.xxl),

        // OTP field
        _buildLabel('Verification Code', isDark),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          style: AppTypography.title1.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            letterSpacing: 8,
          ),
          decoration: _buildInputDecoration(
            hint: '• • • • • •',
            isDark: isDark,
          ).copyWith(
            counterText: '',
            prefixIcon: null,
          ),
        ),
        
        const SizedBox(height: AppSpacing.md),

        // Error message
        if (_errorMessage != null) _buildErrorMessage(isDark),

        const SizedBox(height: AppSpacing.lg),

        // Verify button
        _buildButton(
          text: 'Verify Code',
          onPressed: _handleVerifyOtp,
          isDark: isDark,
        ),

        const SizedBox(height: AppSpacing.lg),

        // Resend code
        Center(
          child: TextButton(
            onPressed: _isLoading ? null : () async {
              setState(() {
                _isLoading = true;
                _errorMessage = null;
              });
              
              final result = await SupabaseService.sendPasswordResetEmail(
                email: _emailController.text.trim(),
              );
              
              if (!mounted) return;
              
              setState(() => _isLoading = false);
              
              if (result.success) {
                EnhancedSnackBar.showSuccess(
                  context,
                  message: 'New code sent!',
                );
              } else {
                setState(() => _errorMessage = result.errorMessage);
              }
            },
            child: Text(
              "Didn't receive code? Resend",
              style: AppTypography.subhead.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordStep(bool isDark) {
    return Form(
      key: _passwordFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(
            icon: Icons.lock_rounded,
            title: 'Set New Password',
            subtitle: 'Create a strong password for your account.',
            isDark: isDark,
          ),
          
          const SizedBox(height: AppSpacing.xxl),

          // New password field
          _buildLabel('New Password', isDark),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a password';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            decoration: _buildInputDecoration(
              hint: 'Enter new password',
              icon: Icons.lock_outline_rounded,
              isDark: isDark,
            ).copyWith(
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
          ),
          
          const SizedBox(height: AppSpacing.md),

          // Confirm password field
          _buildLabel('Confirm Password', isDark),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your password';
              }
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
            style: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            decoration: _buildInputDecoration(
              hint: 'Confirm new password',
              icon: Icons.lock_outline_rounded,
              isDark: isDark,
            ).copyWith(
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
                onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
              ),
            ),
          ),
          
          const SizedBox(height: AppSpacing.md),

          // Error message
          if (_errorMessage != null) _buildErrorMessage(isDark),

          const SizedBox(height: AppSpacing.lg),

          // Set password button
          _buildButton(
            text: 'Reset Password',
            onPressed: _handleSetNewPassword,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessContent(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: AppSpacing.xxl),
        
        // Success icon
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: AppColors.success.withAlpha(26),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: AppColors.success,
            size: 56,
          ),
        ),
        
        const SizedBox(height: AppSpacing.xl),
        
        // Success title
        Text(
          'Password Reset!',
          style: AppTypography.title1.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: AppSpacing.md),
        
        // Success message
        Text(
          'Your password has been successfully reset. You can now sign in with your new password.',
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: AppSpacing.xxl),
        
        // Back to login button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              context.go('/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: AppSpacing.borderRadiusMd,
              ),
              elevation: 0,
            ),
            child: Text(
              'Back to Login',
              style: AppTypography.headline.copyWith(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(26),
            borderRadius: AppSpacing.borderRadiusMd,
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 32,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          title,
          style: AppTypography.largeTitle.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildLabel(String text, bool isDark) {
    return Text(
      text,
      style: AppTypography.subhead.copyWith(
        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    IconData? icon,
    required bool isDark,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTypography.body.copyWith(
        color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
      ),
      prefixIcon: icon != null
          ? Icon(icon, color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
          : null,
      filled: true,
      fillColor: isDark ? AppColors.darkInputBackground : AppColors.inputBackground,
      border: OutlineInputBorder(
        borderRadius: AppSpacing.borderRadiusMd,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppSpacing.borderRadiusMd,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppSpacing.borderRadiusMd,
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: AppSpacing.borderRadiusMd,
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppSpacing.borderRadiusMd,
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
    );
  }

  Widget _buildErrorMessage(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.error.withAlpha(26),
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(color: AppColors.error.withAlpha(51)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              _errorMessage!,
              style: AppTypography.subhead.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required VoidCallback onPressed,
    required bool isDark,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withAlpha(128),
          shape: RoundedRectangleBorder(
            borderRadius: AppSpacing.borderRadiusMd,
          ),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                text,
                style: AppTypography.headline.copyWith(color: Colors.white),
              ),
      ),
    );
  }

  Widget _buildBackToLoginLink(bool isDark) {
    return Center(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.of(context).pop();
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.arrow_back_rounded,
              size: 18,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'Back to Login',
              style: AppTypography.subhead.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
