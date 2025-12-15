/// Unit conversion utilities for Metric and Imperial systems
class UnitConverter {
  // Conversion constants
  static const double kgToLb = 2.20462;
  static const double lbToKg = 1 / kgToLb;
  static const double cmToInch = 0.393701;
  static const double inchToCm = 1 / cmToInch;
  static const double mlToOz = 0.033814;
  static const double ozToMl = 1 / mlToOz;
  static const double inchToFeet = 1 / 12.0;
  static const double feetToInch = 12.0;

  /// Convert weight from kg to lb
  static double kgToPounds(double kg) => kg * kgToLb;

  /// Convert weight from lb to kg
  static double poundsToKg(double lb) => lb * lbToKg;

  /// Convert height from cm to feet and inches
  static Map<String, int> cmToFeetInches(double cm) {
    final totalInches = cm * cmToInch;
    final feet = (totalInches / 12).floor();
    final inches = (totalInches % 12).round();
    return {'feet': feet, 'inches': inches};
  }

  /// Convert height from feet and inches to cm
  static double feetInchesToCm(int feet, int inches) {
    final totalInches = (feet * 12) + inches;
    return totalInches * inchToCm;
  }

  /// Convert volume from ml to oz
  static double mlToOunces(double ml) => ml * mlToOz;

  /// Convert volume from oz to ml
  static double ouncesToMl(double oz) => oz * ozToMl;

  /// Format weight for display
  static String formatWeight(double kg, String unitSystem) {
    if (unitSystem == 'Imperial') {
      final lb = kgToPounds(kg);
      return '${lb.toStringAsFixed(1)} lb';
    }
    return '${kg.toStringAsFixed(1)} kg';
  }

  /// Format height for display
  static String formatHeight(double cm, String unitSystem) {
    if (unitSystem == 'Imperial') {
      final feetInches = cmToFeetInches(cm);
      return '${feetInches['feet']}\'${feetInches['inches']}"';
    }
    return '${cm.toStringAsFixed(0)} cm';
  }

  /// Format volume for display
  static String formatVolume(int ml, String unitSystem) {
    if (unitSystem == 'Imperial') {
      final oz = mlToOunces(ml.toDouble());
      return '${oz.toStringAsFixed(1)} oz';
    }
    return '$ml ml';
  }

  /// Format volume for display (with decimal)
  static String formatVolumeDecimal(double ml, String unitSystem) {
    if (unitSystem == 'Imperial') {
      final oz = mlToOunces(ml);
      return '${oz.toStringAsFixed(1)} oz';
    }
    return '${ml.toStringAsFixed(0)} ml';
  }

  /// Parse weight input (handles both kg and lb)
  static double parseWeight(String input, String unitSystem) {
    final value = double.tryParse(input) ?? 0.0;
    if (unitSystem == 'Imperial') {
      return poundsToKg(value);
    }
    return value;
  }

  /// Parse height input (handles both cm and feet/inches)
  static double parseHeight(String input, String unitSystem) {
    if (unitSystem == 'Imperial') {
      // Try to parse feet'inches" format (e.g., "5'10" or "5 10")
      final parts = input.replaceAll('"', '').split(RegExp(r"['\s]+"));
      if (parts.length == 2) {
        final feet = int.tryParse(parts[0]) ?? 0;
        final inches = int.tryParse(parts[1]) ?? 0;
        return feetInchesToCm(feet, inches);
      }
      // If single number, assume it's total inches
      final totalInches = double.tryParse(input) ?? 0.0;
      return totalInches * inchToCm;
    }
    return double.tryParse(input) ?? 0.0;
  }

  /// Parse volume input (handles both ml and oz)
  static double parseVolume(String input, String unitSystem) {
    final value = double.tryParse(input) ?? 0.0;
    if (unitSystem == 'Imperial') {
      return ouncesToMl(value);
    }
    return value;
  }

  /// Get weight unit label
  static String getWeightUnit(String unitSystem) {
    return unitSystem == 'Imperial' ? 'lb' : 'kg';
  }

  /// Get height unit label
  static String getHeightUnit(String unitSystem) {
    return unitSystem == 'Imperial' ? 'ft' : 'cm';
  }

  /// Get volume unit label
  static String getVolumeUnit(String unitSystem) {
    return unitSystem == 'Imperial' ? 'oz' : 'ml';
  }

  /// Check if a unit is metric
  static bool _isMetricUnit(String unit) {
    final lowerUnit = unit.toLowerCase().trim();
    return ['g', 'kg', 'ml', 'l', 'cm', 'm'].contains(lowerUnit);
  }

  /// Check if a unit is imperial
  static bool _isImperialUnit(String unit) {
    final lowerUnit = unit.toLowerCase().trim();
    return ['oz', 'lb', 'fl oz', 'cup', 'tbsp', 'tsp', 'inch', 'ft'].contains(lowerUnit);
  }

  /// Convert recipe ingredient quantity and unit based on unit system
  /// Returns a map with 'quantity' and 'unit' keys
  static Map<String, dynamic> convertRecipeIngredient(
    double quantity,
    String unit,
    String unitSystem,
  ) {
    final lowerUnit = unit.toLowerCase().trim();
    
    // Determine if the current unit is metric or imperial
    final isMetric = _isMetricUnit(unit);
    final isImperial = _isImperialUnit(unit);
    
    // If unit is neither metric nor imperial (e.g., cup, tbsp, tsp, piece), keep as is
    if (!isMetric && !isImperial) {
      return {'quantity': quantity, 'unit': unit};
    }
    
    // If target system matches current unit system, no conversion needed
    if (unitSystem == 'Metric' && isMetric) {
      return {'quantity': quantity, 'unit': unit};
    }
    if (unitSystem == 'Imperial' && isImperial) {
      return {'quantity': quantity, 'unit': unit};
    }
    
    // Need to convert: metric to imperial or imperial to metric
    
    // Convert weight units: g <-> oz, kg <-> lb
    if (lowerUnit == 'g' && unitSystem == 'Imperial') {
      return {'quantity': quantity * 0.035274, 'unit': 'oz'}; // g to oz
    } else if (lowerUnit == 'oz' && unitSystem == 'Metric') {
      return {'quantity': quantity * 28.3495, 'unit': 'g'}; // oz to g
    } else if (lowerUnit == 'kg' && unitSystem == 'Imperial') {
      return {'quantity': quantity * 2.20462, 'unit': 'lb'}; // kg to lb
    } else if (lowerUnit == 'lb' && unitSystem == 'Metric') {
      return {'quantity': quantity * 0.453592, 'unit': 'kg'}; // lb to kg
    }
    
    // Convert volume units: ml <-> fl oz, l <-> fl oz
    if (lowerUnit == 'ml' && unitSystem == 'Imperial') {
      return {'quantity': quantity * 0.033814, 'unit': 'fl oz'}; // ml to fl oz
    } else if (lowerUnit == 'fl oz' && unitSystem == 'Metric') {
      return {'quantity': quantity * 29.5735, 'unit': 'ml'}; // fl oz to ml
    } else if (lowerUnit == 'l' && unitSystem == 'Imperial') {
      return {'quantity': quantity * 33.814, 'unit': 'fl oz'}; // l to fl oz
    }
    
    // For other units that we can't convert, keep as is
    return {'quantity': quantity, 'unit': unit};
  }

  /// Format recipe ingredient for display
  static String formatRecipeIngredient(
    double quantity,
    String unit,
    String unitSystem,
  ) {
    final converted = convertRecipeIngredient(quantity, unit, unitSystem);
    final convertedQuantity = converted['quantity'] as double;
    final convertedUnit = converted['unit'] as String;
    
    // Format quantity (show decimals only if needed)
    final quantityStr = convertedQuantity == convertedQuantity.roundToDouble()
        ? convertedQuantity.round().toString()
        : convertedQuantity.toStringAsFixed(1);
    
    return '$quantityStr $convertedUnit';
  }
}

