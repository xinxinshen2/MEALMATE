import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mealmate/core/services/supabase_service.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    HapticFeedback.lightImpact();

    final result = await SupabaseService.signInWithEmail(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result.success) {
      HapticFeedback.mediumImpact();
      
      if (mounted) {
        final userId = SupabaseService.currentUser?.id;
        if (userId == null || userId.isEmpty) {
          context.go('/setup');
          return;
        }
        
        // Check Supabase directly for user profile data
        final hasCompletedSetup = await SupabaseService.hasCompletedSetup(userId);
        
        if (hasCompletedSetup) {
          // User has complete profile in Supabase, go to home
          // Also set the local flag for future checks
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('setup_completed', true);
          
          // Refresh user profile provider to load data from Supabase
          ref.invalidate(userProfileProvider);
          
          context.go('/');
        } else {
          // User doesn't have complete profile, show setup
          // Refresh user profile provider to load any existing data
          ref.invalidate(userProfileProvider);
          context.go('/setup');
        }
      }
    } else {
      setState(() => _errorMessage = result.errorMessage);
      HapticFeedback.heavyImpact();
    }
  }

  // TODO: Enable when OAuth is configured
  // Future<void> _handleGoogleSignIn() async {
  //   setState(() {
  //     _isLoading = true;
  //     _errorMessage = null;
  //   });
  //
  //   final result = await SupabaseService.signInWithGoogle();
  //
  //   if (!mounted) return;
  //
  //   setState(() => _isLoading = false);
  //
  //   if (result.success) {
  //     HapticFeedback.mediumImpact();
  //     context.go('/');
  //   } else if (result.errorMessage != null) {
  //     setState(() => _errorMessage = result.errorMessage);
  //     HapticFeedback.heavyImpact();
  //   }
  // }

  // Future<void> _handleAppleSignIn() async {
  //   setState(() {
  //     _isLoading = true;
  //     _errorMessage = null;
  //   });
  //
  //   final result = await SupabaseService.signInWithApple();
  //
  //   if (!mounted) return;
  //
  //   setState(() => _isLoading = false);
  //
  //   if (result.success) {
  //     HapticFeedback.mediumImpact();
  //     context.go('/');
  //   } else if (result.errorMessage != null) {
  //     setState(() => _errorMessage = result.errorMessage);
  //     HapticFeedback.heavyImpact();
  //   }
  // }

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
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  context.go('/onboarding');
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

              // Header
              _buildHeader(isDark),
              
              const SizedBox(height: AppSpacing.xxl),

              // Form
              _buildLoginForm(isDark),
              
              const SizedBox(height: AppSpacing.lg),

              // Error message
              if (_errorMessage != null) _buildErrorMessage(isDark),

              const SizedBox(height: AppSpacing.lg),

              // Login button
              _buildLoginButton(isDark),
              
              const SizedBox(height: AppSpacing.lg),

              // Forgot password
              _buildForgotPassword(isDark),
              
              const SizedBox(height: AppSpacing.xxl),

              // TODO: Enable when OAuth is configured
              // // Divider
              // _buildDivider(isDark),
              // 
              // const SizedBox(height: AppSpacing.lg),
              //
              // // Social login buttons
              // _buildSocialLogins(isDark),
              
              const SizedBox(height: AppSpacing.lg),

              // Sign up link
              _buildSignUpLink(isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // App logo
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(26),
            borderRadius: AppSpacing.borderRadiusMd,
          ),
          child: const Icon(
            Icons.restaurant_menu_rounded,
            color: AppColors.primary,
            size: 32,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Welcome Back',
          style: AppTypography.largeTitle.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Sign in to continue your health journey',
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm(bool isDark) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // Email field
          _buildTextField(
            controller: _emailController,
            label: 'Email',
            hint: 'Enter your email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            isDark: isDark,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                return 'Please enter a valid email';
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          
          // Password field
          _buildTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Enter your password',
            icon: Icons.lock_outline_rounded,
            obscureText: _obscurePassword,
            isDark: isDark,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.subhead.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          validator: validator,
          style: AppTypography.body.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTypography.body.copyWith(
              color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
            ),
            prefixIcon: Icon(
              icon,
              color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
            ),
            suffixIcon: suffixIcon,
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
          ),
        ),
      ],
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

  Widget _buildLoginButton(bool isDark) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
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
                'Sign In',
                style: AppTypography.headline.copyWith(color: Colors.white),
              ),
      ),
    );
  }

  Widget _buildForgotPassword(bool isDark) {
    return Center(
      child: TextButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          context.push('/forgot-password');
        },
        child: Text(
          'Forgot Password?',
          style: AppTypography.subhead.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // TODO: Enable when OAuth is configured
  // Widget _buildDivider(bool isDark) {
  //   return Row(
  //     children: [
  //       Expanded(
  //         child: Divider(
  //           color: isDark ? AppColors.darkDivider : AppColors.separator,
  //         ),
  //       ),
  //       Padding(
  //         padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
  //         child: Text(
  //           'or continue with',
  //           style: AppTypography.caption1.copyWith(
  //             color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
  //           ),
  //         ),
  //       ),
  //       Expanded(
  //         child: Divider(
  //           color: isDark ? AppColors.darkDivider : AppColors.separator,
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // Widget _buildSocialLogins(bool isDark) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.center,
  //     children: [
  //       _buildSocialButton(
  //         icon: Icons.g_mobiledata_rounded,
  //         label: 'Google',
  //         isDark: isDark,
  //         onTap: _handleGoogleSignIn,
  //       ),
  //       const SizedBox(width: AppSpacing.md),
  //       _buildSocialButton(
  //         icon: Icons.apple_rounded,
  //         label: 'Apple',
  //         isDark: isDark,
  //         onTap: _handleAppleSignIn,
  //       ),
  //     ],
  //   );
  // }

  // Widget _buildSocialButton({
  //   required IconData icon,
  //   required String label,
  //   required bool isDark,
  //   required VoidCallback onTap,
  // }) {
  //   return GestureDetector(
  //     onTap: () {
  //       HapticFeedback.lightImpact();
  //       onTap();
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(
  //         horizontal: AppSpacing.xl,
  //         vertical: AppSpacing.md,
  //       ),
  //       decoration: BoxDecoration(
  //         color: isDark ? AppColors.darkSurface : AppColors.surface,
  //         borderRadius: AppSpacing.borderRadiusMd,
  //         border: Border.all(
  //           color: isDark ? AppColors.darkDivider : AppColors.separator,
  //         ),
  //       ),
  //       child: Row(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           Icon(
  //             icon,
  //             size: 24,
  //             color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
  //           ),
  //           const SizedBox(width: AppSpacing.sm),
  //           Text(
  //             label,
  //             style: AppTypography.headline.copyWith(
  //               color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget _buildSignUpLink(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account? ",
          style: AppTypography.subhead.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            context.push('/register');
          },
          child: Text(
            'Sign Up',
            style: AppTypography.subhead.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

