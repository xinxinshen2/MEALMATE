import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase Configuration
class SupabaseConfig {
  static const String url = 'https://uwrobjijkvyrkhlvvjsk.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InV3cm9iamlqa3Z5cmtobHZ2anNrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjEwODg5MjYsImV4cCI6MjA3NjY2NDkyNn0.fQoJSA3AM_JG71B0EtqD1n9Moawz9VzKi4BsG7T8_Hg';
}

/// Auth Result class to handle responses
class AuthResult {
  final bool success;
  final String? errorMessage;
  final User? user;

  AuthResult({required this.success, this.errorMessage, this.user});
}

/// Supabase Service for database and auth operations
class SupabaseService {
  static bool _initialized = false;

  /// Initialize Supabase
  static Future<void> initialize() async {
    if (_initialized) return;
    
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
    _initialized = true;
  }

  /// Get the Supabase client
  static SupabaseClient get client => Supabase.instance.client;

  /// Check if configured
  static bool get isConfigured => _initialized;

  /// Get current user
  static User? get currentUser => client.auth.currentUser;

  /// Check if authenticated
  static bool get isAuthenticated => currentUser != null;

  // ============================================
  // AUTHENTICATION METHODS
  // ============================================

  /// Sign in with email and password
  static Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      
      if (response.user != null) {
        return AuthResult(success: true, user: response.user);
      }
      return AuthResult(success: false, errorMessage: 'Login failed. Please try again.');
    } on AuthException catch (e) {
      return AuthResult(success: false, errorMessage: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(success: false, errorMessage: 'An unexpected error occurred.');
    }
  }

  /// Sign up with email and password
  static Future<AuthResult> signUpWithEmail({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: name != null ? {'name': name} : null,
      );
      
      if (response.user != null) {
        // Create user profile in the database
        if (name != null) {
          await _createUserProfile(response.user!.id, name, email);
        }
        return AuthResult(success: true, user: response.user);
      }
      return AuthResult(success: false, errorMessage: 'Registration failed. Please try again.');
    } on AuthException catch (e) {
      return AuthResult(success: false, errorMessage: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(success: false, errorMessage: 'An unexpected error occurred.');
    }
  }

  /// Send password reset email (OTP)
  static Future<AuthResult> sendPasswordResetEmail({required String email}) async {
    try {
      await client.auth.resetPasswordForEmail(email);
      return AuthResult(success: true);
    } on AuthException catch (e) {
      return AuthResult(success: false, errorMessage: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(success: false, errorMessage: 'An unexpected error occurred.');
    }
  }

  /// Verify OTP for password reset
  static Future<AuthResult> verifyOtp({
    required String email,
    required String token,
  }) async {
    try {
      final response = await client.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.recovery,
      );
      
      if (response.user != null) {
        return AuthResult(success: true, user: response.user);
      }
      return AuthResult(success: false, errorMessage: 'Invalid verification code.');
    } on AuthException catch (e) {
      return AuthResult(success: false, errorMessage: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(success: false, errorMessage: 'Failed to verify code.');
    }
  }

  /// Update password (user must be authenticated)
  static Future<AuthResult> updatePassword({required String newPassword}) async {
    try {
      final response = await client.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      
      if (response.user != null) {
        return AuthResult(success: true, user: response.user);
      }
      return AuthResult(success: false, errorMessage: 'Failed to update password.');
    } on AuthException catch (e) {
      return AuthResult(success: false, errorMessage: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(success: false, errorMessage: 'An unexpected error occurred.');
    }
  }

  /// Update user email (user must be authenticated)
  static Future<AuthResult> updateUserEmail(String newEmail) async {
    try {
      final response = await client.auth.updateUser(
        UserAttributes(email: newEmail),
      );
      
      if (response.user != null) {
        return AuthResult(success: true, user: response.user);
      }
      return AuthResult(success: false, errorMessage: 'Failed to update email.');
    } on AuthException catch (e) {
      return AuthResult(success: false, errorMessage: _getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult(success: false, errorMessage: 'An unexpected error occurred.');
    }
  }

  /// Sign out
  static Future<AuthResult> signOut() async {
    try {
      await client.auth.signOut();
      return AuthResult(success: true);
    } catch (e) {
      return AuthResult(success: false, errorMessage: 'Failed to sign out.');
    }
  }

  /// Create user profile in database
  static Future<void> _createUserProfile(String id, String name, String email) async {
    try {
      await client.from('user_profiles').upsert({
        'user_id': id,
        'name': name,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // Profile creation is not critical, log but don't fail
      print('Failed to create user profile: $e');
    }
  }

  // ============================================
  // USER PROFILE METHODS
  // ============================================

  /// Get user profile from database
  static Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    if (userId.isEmpty) return null;
    
    try {
      final response = await client
          .from('user_profiles')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      
      return response;
    } catch (e) {
      print('Error fetching user profile: $e');
      return null;
    }
  }

  /// Check if user has completed setup (has required profile data in Supabase)
  static Future<bool> hasCompletedSetup(String userId) async {
    if (userId.isEmpty) return false;
    
    try {
      final profile = await getUserProfile(userId);
      if (profile == null) return false;
      
      // Check if all required fields are present and valid
      final name = profile['name'] as String?;
      final height = profile['height_cm'] as num?;
      final weight = profile['current_weight_kg'] as num?;
      final dateOfBirth = profile['date_of_birth'] as String?;
      
      return name != null && 
             name.isNotEmpty && 
             name != 'John Doe' &&
             height != null && 
             height > 0 &&
             weight != null && 
             weight > 0 &&
             dateOfBirth != null && 
             dateOfBirth.isNotEmpty;
    } catch (e) {
      print('Error checking setup status: $e');
      return false;
    }
  }

  /// Update user profile in database
  static Future<bool> updateUserProfile({
    required String userId,
    String? name,
    String? avatarUrl,
    DateTime? dateOfBirth,
    String? gender,
    double? heightCm,
    double? currentWeightKg,
    String? activityLevel,
  }) async {
    if (userId.isEmpty) return false;
    
    try {
      // First, check if profile exists
      final existingProfile = await getUserProfile(userId);
      
      // Prepare update data
      final updateData = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (name != null) updateData['name'] = name;
      if (avatarUrl != null) updateData['avatar_url'] = avatarUrl;
      if (dateOfBirth != null) updateData['date_of_birth'] = dateOfBirth.toIso8601String().split('T')[0];
      if (gender != null) updateData['gender'] = gender.toLowerCase();
      if (heightCm != null) updateData['height_cm'] = heightCm;
      if (currentWeightKg != null) updateData['current_weight_kg'] = currentWeightKg;
      if (activityLevel != null) updateData['activity_level'] = activityLevel.toLowerCase();
      
      if (existingProfile != null) {
        // Profile exists, use update
        await client
            .from('user_profiles')
            .update(updateData)
            .eq('user_id', userId);
      } else {
        // Profile doesn't exist, create new one with required fields
        // Get user email as fallback for name if not provided
        final user = currentUser;
        final userName = name ?? user?.email?.split('@').first ?? 'User';
        
        await client
            .from('user_profiles')
            .insert({
              'user_id': userId,
              'name': userName, // Required field
              ...updateData,
            });
      }
      
      return true;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  /// Upload avatar image to Supabase Storage
  static Future<String?> uploadAvatar(String userId, List<int> imageBytes, String fileExtension) async {
    if (userId.isEmpty) return null;
    
    try {
      final fileName = '$userId-${DateTime.now().millisecondsSinceEpoch}.$fileExtension';
      
      // Convert List<int> to Uint8List
      final uint8List = Uint8List.fromList(imageBytes);
      
      // Check if bucket exists by trying to list it
      try {
        await client.storage.from('avatar').list();
      } catch (e) {
        print('Storage bucket "avatar" not found. Please create it in Supabase Dashboard.');
        print('Go to: Storage > New bucket > Name: "avatar" > Public: true');
        return null;
      }
      
      // Upload to Supabase Storage
      // Use user_id as folder to match RLS policy
      final filePath = '$userId/$fileName';
      await client.storage
          .from('avatar')
          .uploadBinary(filePath, uint8List);
      
      // Get public URL
      final publicUrl = client.storage.from('avatar').getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      print('Error uploading avatar: $e');
      if (e.toString().contains('Bucket not found')) {
        print('⚠️ Storage bucket "avatar" does not exist.');
        print('Please create it in Supabase Dashboard:');
        print('1. Go to Storage section');
        print('2. Click "New bucket"');
        print('3. Name: "avatar"');
        print('4. Enable "Public bucket"');
        print('5. Click "Create bucket"');
      }
      return null;
    }
  }

  /// Upload recipe image to Supabase Storage
  static Future<String?> uploadRecipeImage(String userId, List<int> imageBytes, String fileExtension) async {
    if (userId.isEmpty) return null;
    
    try {
      final fileName = 'recipe-${DateTime.now().millisecondsSinceEpoch}.$fileExtension';
      
      // Convert List<int> to Uint8List
      final uint8List = Uint8List.fromList(imageBytes);
      
      // Check if bucket exists by trying to list it
      try {
        await client.storage.from('recipes').list();
      } catch (e) {
        print('Storage bucket "recipes" not found. Please create it in Supabase Dashboard.');
        print('Go to: Storage > New bucket > Name: "recipes" > Public: true');
        return null;
      }
      
      // Upload to Supabase Storage
      // Use user_id as folder to match RLS policy
      final filePath = '$userId/$fileName';
      await client.storage
          .from('recipes')
          .uploadBinary(
            filePath,
            uint8List,
            fileOptions: const FileOptions(upsert: true),
          );
      
      // Get public URL
      final publicUrl = client.storage.from('recipes').getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      print('Error uploading recipe image: $e');
      if (e.toString().contains('Bucket not found')) {
        print('⚠️ Storage bucket "recipes" does not exist.');
        print('Please create it in Supabase Dashboard:');
        print('1. Go to Storage section');
        print('2. Click "New bucket"');
        print('3. Name: "recipes"');
        print('4. Enable "Public bucket"');
        print('5. Click "Create bucket"');
      }
      return null;
    }
  }

  // TODO: Enable when OAuth is configured
  // /// Sign in with Google OAuth
  // static Future<AuthResult> signInWithGoogle() async {
  //   try {
  //     final response = await client.auth.signInWithOAuth(
  //       OAuthProvider.google,
  //       redirectTo: 'mealmate://login',
  //     );
  //     
  //     if (response) {
  //       return AuthResult(success: true);
  //     }
  //     return AuthResult(success: false, errorMessage: 'Google sign-in was cancelled.');
  //   } on AuthException catch (e) {
  //     return AuthResult(success: false, errorMessage: _getAuthErrorMessage(e));
  //   } catch (e) {
  //     return AuthResult(success: false, errorMessage: 'Failed to sign in with Google.');
  //   }
  // }

  // /// Sign in with Apple OAuth
  // static Future<AuthResult> signInWithApple() async {
  //   try {
  //     final response = await client.auth.signInWithOAuth(
  //       OAuthProvider.apple,
  //       redirectTo: 'mealmate://login',
  //     );
  //     
  //     if (response) {
  //       return AuthResult(success: true);
  //     }
  //     return AuthResult(success: false, errorMessage: 'Apple sign-in was cancelled.');
  //   } on AuthException catch (e) {
  //     return AuthResult(success: false, errorMessage: _getAuthErrorMessage(e));
  //   } catch (e) {
  //     return AuthResult(success: false, errorMessage: 'Failed to sign in with Apple.');
  //   }
  // }

  /// Get friendly error message from AuthException
  static String _getAuthErrorMessage(AuthException e) {
    final message = e.message.toLowerCase();
    
    if (message.contains('invalid login credentials') || 
        message.contains('invalid email or password')) {
      return 'Invalid email or password. Please try again.';
    }
    if (message.contains('email not confirmed')) {
      return 'Please verify your email address before signing in.';
    }
    if (message.contains('user already registered')) {
      return 'An account with this email already exists.';
    }
    if (message.contains('password')) {
      return 'Password must be at least 6 characters long.';
    }
    if (message.contains('email')) {
      return 'Please enter a valid email address.';
    }
    if (message.contains('rate limit') || message.contains('too many requests')) {
      return 'Too many attempts. Please try again later.';
    }
    
    return e.message;
  }
}
