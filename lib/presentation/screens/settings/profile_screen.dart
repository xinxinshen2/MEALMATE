import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mealmate/core/theme/app_colors.dart';
import 'package:mealmate/core/theme/app_spacing.dart';
import 'package:mealmate/core/theme/app_typography.dart';
import 'package:mealmate/core/services/user_preferences_service.dart';
import 'package:mealmate/core/services/supabase_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:mealmate/presentation/widgets/feedback/enhanced_snackbar.dart';
import 'package:mealmate/core/utils/unit_converter.dart';
import 'package:mealmate/presentation/providers/dashboard_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;

  late String _selectedGender;
  late String _selectedActivity;
  late DateTime _selectedDate;
  String? _avatarUrl;
  File? _selectedImage;
  Uint8List? _selectedImageBytes; // For Web platform
  String? _selectedImageName; // For Web platform to get file extension
  bool _isSaving = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Initialize controllers with default values first
    final profile = ref.read(userProfileProvider);
    _nameController = TextEditingController(text: profile.name);
    _emailController = TextEditingController(text: profile.email);
    _heightController = TextEditingController(text: profile.height.toInt().toString());
    _weightController = TextEditingController(text: profile.weight.toInt().toString());
    _selectedGender = profile.gender;
    _selectedActivity = profile.activityLevel;
    _selectedDate = profile.birthDate;
    _avatarUrl = profile.avatarUrl;
    
    // Refresh data from Supabase after frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // The notifier will automatically reload from Supabase on initialization
      // Wait a bit for the data to load, then update controllers
      await Future.delayed(const Duration(milliseconds: 100));
      _updateControllersFromProfile();
    });
  }

  void _updateControllersFromProfile() {
    final profile = ref.read(userProfileProvider);
    final settings = ref.read(appSettingsProvider);
    if (mounted) {
      setState(() {
        _nameController.text = profile.name;
        _emailController.text = profile.email;
        // Convert height and weight based on unit system
        if (settings.units == 'Imperial') {
          final heightFeetInches = UnitConverter.cmToFeetInches(profile.height);
          _heightController.text = '${heightFeetInches['feet']}\'${heightFeetInches['inches']}"';
          _weightController.text = UnitConverter.kgToPounds(profile.weight).toStringAsFixed(1);
        } else {
          _heightController.text = profile.height.toInt().toString();
          _weightController.text = profile.weight.toInt().toString();
        }
        _selectedGender = profile.gender;
        _selectedActivity = profile.activityLevel;
        _selectedDate = profile.birthDate;
        _avatarUrl = profile.avatarUrl;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profile = ref.watch(userProfileProvider);
    
    // Update controllers when profile changes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_nameController.text != profile.name) {
        _nameController.text = profile.name;
      }
      if (_emailController.text != profile.email) {
        _emailController.text = profile.email;
      }
      if (_avatarUrl != profile.avatarUrl) {
        setState(() {
          _avatarUrl = profile.avatarUrl;
        });
      }
    });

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
          'Edit Profile',
          style: AppTypography.headline.copyWith(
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
          TextButton(
            onPressed: _saveProfile,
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
            // Avatar
            Center(
              child: GestureDetector(
                onTap: _selectAvatar,
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(26),
                      shape: BoxShape.circle,
                    ),
                      child: _selectedImageBytes != null || _selectedImage != null
                          ? ClipOval(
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
                                      : const Icon(
                                          Icons.person_rounded,
                                          size: 50,
                                          color: AppColors.primary,
                                        ),
                            )
                          : (_avatarUrl != null && _avatarUrl!.isNotEmpty
                              ? ClipOval(
                                  child: CachedNetworkImage(
                                    imageUrl: _avatarUrl!,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => const CircularProgressIndicator(),
                                    errorWidget: (context, url, error) => const Icon(
                      Icons.person_rounded,
                      size: 50,
                      color: AppColors.primary,
                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.person_rounded,
                                  size: 50,
                                  color: AppColors.primary,
                                )),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // BMI Display - Moved to top for prominence
            _buildBMICard(isDark),
            const SizedBox(height: AppSpacing.lg),

            // Basic Info Section
            _buildSectionHeader('Basic Information', isDark),
            const SizedBox(height: AppSpacing.md),
            
            _buildCard(isDark, [
              _buildTextField(
                controller: _nameController,
                label: 'Full Name',
                icon: Icons.person_outline_rounded,
                isDark: isDark,
              ),
              const Divider(height: 1),
              _buildTextField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                isDark: isDark,
              ),
              const Divider(height: 1),
              _buildDateSelector(isDark),
            ]),

            const SizedBox(height: AppSpacing.lg),

            // Gender
            _buildSectionHeader('Gender', isDark),
            const SizedBox(height: AppSpacing.md),
            _buildGenderSelector(isDark),

            const SizedBox(height: AppSpacing.lg),

            // Physical Stats Section
            _buildSectionHeader('Physical Stats', isDark),
            const SizedBox(height: AppSpacing.md),
            
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    controller: _heightController,
                    label: 'Height',
                    unit: UnitConverter.getHeightUnit(ref.read(appSettingsProvider).units),
                    icon: Icons.height_rounded,
                    color: AppColors.primary,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _buildStatCard(
                    controller: _weightController,
                    label: 'Weight',
                    unit: UnitConverter.getWeightUnit(ref.read(appSettingsProvider).units),
                    icon: Icons.monitor_weight_outlined,
                    color: AppColors.calories,
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Activity Level
            _buildSectionHeader('Activity Level', isDark),
            const SizedBox(height: AppSpacing.md),
            _buildActivityLevelSelector(isDark),

            const SizedBox(height: 100),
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

  Widget _buildCard(bool isDark, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            size: 22,
          ),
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
                labelStyle: AppTypography.caption1.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector(bool isDark) {
    return InkWell(
      onTap: () => _selectDate(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Date of Birth',
                    style: AppTypography.caption1.copyWith(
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

  Widget _buildGenderSelector(bool isDark) {
    return Row(
      children: ['Male', 'Female', 'Other'].map((gender) {
        final isSelected = _selectedGender == gender;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: gender != 'Other' ? AppSpacing.sm : 0,
            ),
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

  Widget _buildStatCard({
    required TextEditingController controller,
    required String label,
    required String unit,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(
                label,
                style: AppTypography.caption1.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: AppTypography.statsMedium.copyWith(
                    color: color,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              Text(
                unit,
                style: AppTypography.subhead.copyWith(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBMICard(bool isDark) {
    final height = double.tryParse(_heightController.text) ?? 0;
    final weight = double.tryParse(_weightController.text) ?? 0;
    final bmi = height > 0 ? weight / ((height / 100) * (height / 100)) : 0.0;
    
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
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bmiColor.withAlpha(26),
        borderRadius: AppSpacing.borderRadiusMd,
        border: Border.all(color: bmiColor.withAlpha(51)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: bmiColor.withAlpha(51),
              borderRadius: AppSpacing.borderRadiusSm,
            ),
            child: Icon(Icons.analytics_rounded, color: bmiColor, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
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
                  style: AppTypography.title2.copyWith(color: bmiColor),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: bmiColor,
              borderRadius: AppSpacing.borderRadiusFull,
            ),
            child: Text(
              bmiCategory,
              style: AppTypography.caption1.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityLevelSelector(bool isDark) {
    final levels = [
      ('Sedentary', 'Little or no exercise', Icons.weekend_rounded),
      ('Light', '1-3 days/week', Icons.directions_walk_rounded),
      ('Moderate', '3-5 days/week', Icons.directions_run_rounded),
      ('Active', '6-7 days/week', Icons.fitness_center_rounded),
      ('Very Active', 'Intense daily', Icons.sports_gymnastics_rounded),
    ];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.surface,
        borderRadius: AppSpacing.borderRadiusMd,
      ),
      child: Column(
        children: levels.asMap().entries.map((entry) {
          final index = entry.key;
          final level = entry.value;
          final isSelected = _selectedActivity == level.$1;
          
          return Column(
            children: [
              InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _selectedActivity = level.$1);
                },
                borderRadius: AppSpacing.borderRadiusMd,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? AppColors.primary.withAlpha(26) 
                              : (isDark ? AppColors.darkInputBackground : AppColors.inputBackground),
                          borderRadius: AppSpacing.borderRadiusSm,
                        ),
                        child: Icon(
                          level.$3,
                          color: isSelected ? AppColors.primary : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              level.$1,
                              style: AppTypography.headline.copyWith(
                                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              level.$2,
                              style: AppTypography.caption1.copyWith(
                                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle_rounded, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              if (index < levels.length - 1)
                Divider(
                  height: 1,
                  indent: 56,
                  color: isDark ? AppColors.darkDivider : AppColors.separator,
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectAvatar() async {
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
            Container(
              width: 36,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkDivider : AppColors.separator,
                borderRadius: AppSpacing.borderRadiusFull,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(context);
                final image = await _imagePicker.pickImage(source: ImageSource.gallery);
                if (image != null) {
                  if (kIsWeb) {
                    // For Web, read as bytes
                    final bytes = await image.readAsBytes();
                    if (mounted) {
                      setState(() {
                        _selectedImageBytes = bytes;
                        _selectedImageName = image.name; // Save file name for extension
                        _selectedImage = null;
                      });
                    }
                  } else {
                    setState(() {
                      _selectedImage = File(image.path);
                      _selectedImageBytes = null;
                      _selectedImageName = null;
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
            if (_avatarUrl != null || _selectedImage != null || _selectedImageBytes != null)
              ListTile(
                leading: const Icon(Icons.delete_rounded, color: AppColors.error),
                title: const Text('Remove Photo', style: TextStyle(color: AppColors.error)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedImage = null;
                    _selectedImageBytes = null;
                    _selectedImageName = null;
                    _avatarUrl = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    
    HapticFeedback.mediumImpact();
    setState(() => _isSaving = true);
    
    try {
    final notifier = ref.read(userProfileProvider.notifier);
      
      // Upload avatar if a new image was selected
      String? newAvatarUrl = _avatarUrl;
      if (_selectedImageBytes != null || _selectedImage != null) {
        final userId = SupabaseService.currentUser?.id;
        if (userId != null && userId.isNotEmpty) {
          Uint8List imageBytes;
          String fileExtension;
          
          if (kIsWeb && _selectedImageBytes != null) {
            // For Web platform
            imageBytes = _selectedImageBytes!;
            // Get extension from file name if available, otherwise default to jpg
            if (_selectedImageName != null && _selectedImageName!.contains('.')) {
              fileExtension = _selectedImageName!.split('.').last.toLowerCase();
            } else {
              fileExtension = 'jpg'; // Default to jpg for Web
            }
          } else if (_selectedImage != null) {
            // For mobile platforms
            imageBytes = await _selectedImage!.readAsBytes();
            fileExtension = _selectedImage!.path.split('.').last;
          } else {
            throw Exception('No image selected');
          }
          
          newAvatarUrl = await SupabaseService.uploadAvatar(userId, imageBytes, fileExtension);
          
          if (newAvatarUrl != null) {
            await notifier.updateAvatarUrl(newAvatarUrl);
            setState(() {
              _avatarUrl = newAvatarUrl;
              _selectedImage = null;
              _selectedImageBytes = null;
              _selectedImageName = null;
            });
          }
        }
      } else if (_avatarUrl == null && _selectedImage == null && _selectedImageBytes == null && _selectedImageName == null) {
        // Remove avatar
        await notifier.updateAvatarUrl(null);
      }

      // Update profile fields - use batch update for better performance
      final settings = ref.read(appSettingsProvider);
      final height = UnitConverter.parseHeight(_heightController.text, settings.units);
      final weight = UnitConverter.parseWeight(_weightController.text, settings.units);
      
      await notifier.updateProfileBatch(
        name: _nameController.text,
        email: _emailController.text,
        gender: _selectedGender,
        height: height,
        weight: weight,
        birthDate: _selectedDate,
        activityLevel: _selectedActivity,
        avatarUrl: newAvatarUrl,
      );
    
      // Invalidate dashboard to ensure profile changes are reflected
      // (e.g., name in header, avatar, etc.)
      ref.invalidate(dashboardSummaryProvider);
    
      if (mounted) {
        EnhancedSnackBar.showSuccess(
          context,
          message: 'Profile saved successfully!',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      print('Error saving profile: $e');
      if (mounted) {
        EnhancedSnackBar.showError(
          context,
          message: 'Failed to save profile: ${e.toString()}',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}
