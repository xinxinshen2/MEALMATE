import 'package:flutter/material.dart';

/// Modern, sophisticated color system for MealMate
/// Inspired by premium health & wellness apps
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF3E8A60);          
  static const Color primaryLight = Color(0xFF5AA876);     
  static const Color primaryDark = Color(0xFF2D6A4F);       

  static const Color accent = Color(0xFFE79C6C);           
  static const Color accentLight = Color(0xFFF4B88A);     


  static const Color calories = Color(0xFF3E8A60);       
  static const Color water = Color(0xFF5A9FB8);            
  static const Color waterLight = Color(0xFF7BB3C8);       
  static const Color protein = Color(0xFFD4A5B8);         
  static const Color carbs = Color(0xFFE5B896);            
  static const Color fat = Color(0xFFB8A8D4);             

 
  static const Color breakfastColor = Color(0xFFE79C6C);  
  static const Color lunchColor = Color(0xFF6BA8C4);       
  static const Color dinnerColor = Color(0xFF7A9A8A);       
  static const Color snackColor = Color(0xFFC89A7A);        

  static const Color success = Color(0xFF40916C);          
  static const Color warning = Color(0xFFE9B44C);         
  static const Color error = Color(0xFFD64045);            
  static const Color info = Color(0xFF457B9D);             

  static const Color secondary = water;
  static const Color waterColor = water;
  static const Color proteinColor = protein;
  static const Color carbsColor = carbs;
  static const Color fatColor = fat;

  static const Color background = Color(0xFFF6F3EE);      
  static const Color surface = Color(0xFFFAF8F4);          
  static const Color surfaceSecondary = Color(0xFFF5F2ED); 
  static const Color cardBackground = Color(0xFFFAF8F4);

  static const Color textPrimary = Color(0xFF2A2A2A);      
  static const Color textSecondary = Color(0xFF5A5A5A);    
  static const Color textTertiary = Color(0xFF7A7A7A);     
  static const Color textHint = Color(0xFF9A9A9A);        

  static const Color divider = Color(0xFFE4E0DA);          
  static const Color separator = Color(0xFFE4E0DA);

  static const Color inputBackground = Color(0xFFF5F2ED);  
  static const Color chipBackground = Color(0xFFF0ECE6);   

  static const Color darkBackground = Color(0xFF1A1A1D);   
  static const Color darkSurface = Color(0xFF252529);      
  static const Color darkSurfaceSecondary = Color(0xFF2F2F35);
  static const Color darkCardBackground = Color(0xFF252529);

  static const Color darkTextPrimary = Color(0xFFF8F8F8);  
  static const Color darkTextSecondary = Color(0xFFB8B8B8); 
  static const Color darkTextTertiary = Color(0xFF787878); 
  static const Color darkTextHint = Color(0xFF585858);

  static const Color darkDivider = Color(0xFF3D3D42);
  static const Color darkInputBackground = Color(0xFF2F2F35);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient waterGradient = LinearGradient(
    colors: [water, waterLight],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient warmGradient = LinearGradient(
    colors: [Color(0xFFE07A5F), Color(0xFFF4A259)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient calmGradient = LinearGradient(
    colors: [Color(0xFF2D6A4F), Color(0xFF52796F)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premiumDarkGradient = LinearGradient(
    colors: [Color(0xFF2D3436), Color(0xFF1A1A1D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color withOpacity(Color color, double opacity) {
    return color.withAlpha((opacity * 255).round());
  }

  static Color getMealColor(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return breakfastColor;
      case 'lunch':
        return lunchColor;
      case 'dinner':
        return dinnerColor;
      case 'snack':
        return snackColor;
      default:
        return primary;
    }
  }

  static Color get shadowLight => const Color(0xFF2D3436).withAlpha(8);
  static Color get shadowMedium => const Color(0xFF2D3436).withAlpha(15);
  static Color get shadowDark => const Color(0xFF000000).withAlpha(25);
}
