class Food {
  final String id;
  final String name;
  final String? brand;
  final double servingSize;
  final String servingUnit;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double? fiberG;
  final double? sugarG;
  final double? sodiumMg;
  final String? barcode;
  final String? imageUrl;
  final bool isVerified;
  final String? createdBy;
  final DateTime createdAt;

  const Food({
    required this.id,
    required this.name,
    this.brand,
    required this.servingSize,
    required this.servingUnit,
    required this.calories,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.fiberG,
    this.sugarG,
    this.sodiumMg,
    this.barcode,
    this.imageUrl,
    this.isVerified = false,
    this.createdBy,
    required this.createdAt,
  });

  Food copyWith({
    String? id,
    String? name,
    String? brand,
    double? servingSize,
    String? servingUnit,
    int? calories,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? fiberG,
    double? sugarG,
    double? sodiumMg,
    String? barcode,
    String? imageUrl,
    bool? isVerified,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return Food(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      servingSize: servingSize ?? this.servingSize,
      servingUnit: servingUnit ?? this.servingUnit,
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fiberG: fiberG ?? this.fiberG,
      sugarG: sugarG ?? this.sugarG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      barcode: barcode ?? this.barcode,
      imageUrl: imageUrl ?? this.imageUrl,
      isVerified: isVerified ?? this.isVerified,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Scale nutrition by quantity
  Food scale(double quantity) {
    return copyWith(
      calories: (calories * quantity).round(),
      proteinG: proteinG * quantity,
      carbsG: carbsG * quantity,
      fatG: fatG * quantity,
      fiberG: fiberG != null ? fiberG! * quantity : null,
      sugarG: sugarG != null ? sugarG! * quantity : null,
      sodiumMg: sodiumMg != null ? sodiumMg! * quantity : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'serving_size': servingSize,
      'serving_unit': servingUnit,
      'calories': calories,
      'protein_g': proteinG,
      'carbs_g': carbsG,
      'fat_g': fatG,
      'fiber_g': fiberG,
      'sugar_g': sugarG,
      'sodium_mg': sodiumMg,
      'barcode': barcode,
      'image_url': imageUrl,
      'is_verified': isVerified,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String?,
      servingSize: (json['serving_size'] as num).toDouble(),
      servingUnit: json['serving_unit'] as String,
      calories: json['calories'] as int,
      proteinG: (json['protein_g'] as num?)?.toDouble() ?? 0,
      carbsG: (json['carbs_g'] as num?)?.toDouble() ?? 0,
      fatG: (json['fat_g'] as num?)?.toDouble() ?? 0,
      fiberG: (json['fiber_g'] as num?)?.toDouble(),
      sugarG: (json['sugar_g'] as num?)?.toDouble(),
      sodiumMg: (json['sodium_mg'] as num?)?.toDouble(),
      barcode: json['barcode'] as String?,
      imageUrl: json['image_url'] as String?,
      isVerified: json['is_verified'] as bool? ?? false,
      createdBy: json['created_by'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

enum MealType { breakfast, lunch, dinner, snack }

extension MealTypeExtension on MealType {
  String get displayName {
    switch (this) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }

  String get emoji {
    switch (this) {
      case MealType.breakfast:
        return '🌅';
      case MealType.lunch:
        return '🌞';
      case MealType.dinner:
        return '🌙';
      case MealType.snack:
        return '🍪';
    }
  }
}

class FoodEntry {
  final String id;
  final String userId;
  final String? foodId;
  final MealType mealType;
  final double servingQuantity;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final String? customFoodName;
  final String? imageUrl;
  final String? notes;
  final DateTime loggedAt;
  final DateTime createdAt;
  final Food? food; // Optional linked food object

  const FoodEntry({
    required this.id,
    required this.userId,
    this.foodId,
    required this.mealType,
    required this.servingQuantity,
    required this.calories,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.customFoodName,
    this.imageUrl,
    this.notes,
    required this.loggedAt,
    required this.createdAt,
    this.food,
  });

  String get displayName => customFoodName ?? food?.name ?? 'Unknown Food';

  FoodEntry copyWith({
    String? id,
    String? userId,
    String? foodId,
    MealType? mealType,
    double? servingQuantity,
    int? calories,
    double? proteinG,
    double? carbsG,
    double? fatG,
    String? customFoodName,
    String? imageUrl,
    String? notes,
    DateTime? loggedAt,
    DateTime? createdAt,
    Food? food,
  }) {
    return FoodEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      foodId: foodId ?? this.foodId,
      mealType: mealType ?? this.mealType,
      servingQuantity: servingQuantity ?? this.servingQuantity,
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      customFoodName: customFoodName ?? this.customFoodName,
      imageUrl: imageUrl ?? this.imageUrl,
      notes: notes ?? this.notes,
      loggedAt: loggedAt ?? this.loggedAt,
      createdAt: createdAt ?? this.createdAt,
      food: food ?? this.food,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'food_id': (foodId?.isEmpty ?? true) ? null : foodId, // Convert empty string to null
      'meal_type': mealType.toString().split('.').last, // Use toString().split('.').last for compatibility
      'serving_quantity': servingQuantity,
      'calories': calories,
      'protein_g': proteinG,
      'carbs_g': carbsG,
      'fat_g': fatG,
      'custom_food_name': customFoodName,
      'image_url': imageUrl,
      'notes': notes,
      'logged_at': loggedAt.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory FoodEntry.fromJson(Map<String, dynamic> json) {
    return FoodEntry(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      foodId: json['food_id'] as String?,
      mealType: MealType.values.firstWhere(
        (e) => e.name == json['meal_type'],
      ),
      servingQuantity: (json['serving_quantity'] as num).toDouble(),
      calories: json['calories'] as int,
      proteinG: (json['protein_g'] as num?)?.toDouble() ?? 0,
      carbsG: (json['carbs_g'] as num?)?.toDouble() ?? 0,
      fatG: (json['fat_g'] as num?)?.toDouble() ?? 0,
      customFoodName: json['custom_food_name'] as String?,
      imageUrl: json['image_url'] as String?,
      notes: json['notes'] as String?,
      loggedAt: DateTime.parse(json['logged_at'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

