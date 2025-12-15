enum Difficulty { easy, medium, hard }

enum RecipeCategory {
  breakfast,
  lunch,
  dinner,
  snacks,
  desserts,
  drinks,
  mealPrep,
}

extension DifficultExtension on Difficulty {
  String get displayName {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
    }
  }
}

extension RecipeCategoryExtension on RecipeCategory {
  String get displayName {
    switch (this) {
      case RecipeCategory.breakfast:
        return 'Breakfast';
      case RecipeCategory.lunch:
        return 'Lunch';
      case RecipeCategory.dinner:
        return 'Dinner';
      case RecipeCategory.snacks:
        return 'Snacks';
      case RecipeCategory.desserts:
        return 'Desserts';
      case RecipeCategory.drinks:
        return 'Drinks';
      case RecipeCategory.mealPrep:
        return 'Meal Prep';
    }
  }

  String get emoji {
    switch (this) {
      case RecipeCategory.breakfast:
        return '🌅';
      case RecipeCategory.lunch:
        return '🥗';
      case RecipeCategory.dinner:
        return '🍽️';
      case RecipeCategory.snacks:
        return '🍿';
      case RecipeCategory.desserts:
        return '🍰';
      case RecipeCategory.drinks:
        return '🥤';
      case RecipeCategory.mealPrep:
        return '📦';
    }
  }
}

class Recipe {
  final String id;
  final String name;
  final String? description;
  final String? imageUrl;
  final int? prepTimeMin;
  final int? cookTimeMin;
  final int servings;
  final Difficulty difficulty;
  final int? caloriesPerServing;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final RecipeCategory category;
  final String? cuisine;
  final String? createdBy;
  final bool isPublic;
  final int viewCount;
  final List<String> tags;
  final List<RecipeIngredient> ingredients;
  final List<RecipeStep> steps;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFavorite;

  const Recipe({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    this.prepTimeMin,
    this.cookTimeMin,
    this.servings = 1,
    this.difficulty = Difficulty.medium,
    this.caloriesPerServing,
    this.proteinG,
    this.carbsG,
    this.fatG,
    required this.category,
    this.cuisine,
    this.createdBy,
    this.isPublic = true,
    this.viewCount = 0,
    this.tags = const [],
    this.ingredients = const [],
    this.steps = const [],
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
  });

  int get totalTimeMin => (prepTimeMin ?? 0) + (cookTimeMin ?? 0);

  Recipe copyWith({
    String? id,
    String? name,
    String? description,
    String? imageUrl,
    int? prepTimeMin,
    int? cookTimeMin,
    int? servings,
    Difficulty? difficulty,
    int? caloriesPerServing,
    double? proteinG,
    double? carbsG,
    double? fatG,
    RecipeCategory? category,
    String? cuisine,
    String? createdBy,
    bool? isPublic,
    int? viewCount,
    List<String>? tags,
    List<RecipeIngredient>? ingredients,
    List<RecipeStep>? steps,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFavorite,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      prepTimeMin: prepTimeMin ?? this.prepTimeMin,
      cookTimeMin: cookTimeMin ?? this.cookTimeMin,
      servings: servings ?? this.servings,
      difficulty: difficulty ?? this.difficulty,
      caloriesPerServing: caloriesPerServing ?? this.caloriesPerServing,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      category: category ?? this.category,
      cuisine: cuisine ?? this.cuisine,
      createdBy: createdBy ?? this.createdBy,
      isPublic: isPublic ?? this.isPublic,
      viewCount: viewCount ?? this.viewCount,
      tags: tags ?? this.tags,
      ingredients: ingredients ?? this.ingredients,
      steps: steps ?? this.steps,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'prep_time_min': prepTimeMin,
      'cook_time_min': cookTimeMin,
      'servings': servings,
      'difficulty': difficulty.name,
      'calories_per_serving': caloriesPerServing,
      'protein_g': proteinG,
      'carbs_g': carbsG,
      'fat_g': fatG,
      'category': category.name,
      'cuisine': cuisine,
      'created_by': createdBy,
      'is_public': isPublic,
      'view_count': viewCount,
      'tags': tags,
      'ingredients': ingredients.map((e) => e.toJson()).toList(),
      'steps': steps.map((e) => e.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      prepTimeMin: json['prep_time_min'] as int?,
      cookTimeMin: json['cook_time_min'] as int?,
      servings: json['servings'] as int? ?? 1,
      difficulty: Difficulty.values.firstWhere(
        (e) => e.name == json['difficulty'],
        orElse: () => Difficulty.medium,
      ),
      caloriesPerServing: json['calories_per_serving'] as int?,
      proteinG: (json['protein_g'] as num?)?.toDouble(),
      carbsG: (json['carbs_g'] as num?)?.toDouble(),
      fatG: (json['fat_g'] as num?)?.toDouble(),
      category: RecipeCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => RecipeCategory.dinner,
      ),
      cuisine: json['cuisine'] as String?,
      createdBy: json['created_by'] as String?,
      isPublic: json['is_public'] as bool? ?? true,
      viewCount: json['view_count'] as int? ?? 0,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      ingredients: (json['ingredients'] as List<dynamic>?)
              ?.map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      steps: (json['steps'] as List<dynamic>?)
              ?.map((e) => RecipeStep.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      isFavorite: json['is_favorite'] as bool? ?? false,
    );
  }
}

class RecipeIngredient {
  final String id;
  final String recipeId;
  final String? foodId;
  final String ingredientName;
  final double quantity;
  final String unit;
  final String? notes;
  final int orderIndex;

  const RecipeIngredient({
    required this.id,
    required this.recipeId,
    this.foodId,
    required this.ingredientName,
    required this.quantity,
    required this.unit,
    this.notes,
    this.orderIndex = 0,
  });

  String get displayText {
    final quantityStr = quantity == quantity.roundToDouble()
        ? quantity.round().toString()
        : quantity.toString();
    final noteStr = notes != null ? ', $notes' : '';
    return '$quantityStr $unit $ingredientName$noteStr';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipe_id': recipeId,
      'food_id': foodId,
      'ingredient_name': ingredientName,
      'quantity': quantity,
      'unit': unit,
      'notes': notes,
      'order_index': orderIndex,
    };
  }

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      id: json['id'] as String,
      recipeId: json['recipe_id'] as String,
      foodId: json['food_id'] as String?,
      ingredientName: json['ingredient_name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      notes: json['notes'] as String?,
      orderIndex: json['order_index'] as int? ?? 0,
    );
  }
}

class RecipeStep {
  final String id;
  final String recipeId;
  final int stepNumber;
  final String instruction;
  final int? durationMin;
  final String? imageUrl;

  const RecipeStep({
    required this.id,
    required this.recipeId,
    required this.stepNumber,
    required this.instruction,
    this.durationMin,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipe_id': recipeId,
      'step_number': stepNumber,
      'instruction': instruction,
      'duration_min': durationMin,
      'image_url': imageUrl,
    };
  }

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(
      id: json['id'] as String,
      recipeId: json['recipe_id'] as String,
      stepNumber: json['step_number'] as int,
      instruction: json['instruction'] as String,
      durationMin: json['duration_min'] as int?,
      imageUrl: json['image_url'] as String?,
    );
  }

  RecipeStep copyWith({
    String? id,
    String? recipeId,
    int? stepNumber,
    String? instruction,
    int? durationMin,
    String? imageUrl,
  }) {
    return RecipeStep(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      stepNumber: stepNumber ?? this.stepNumber,
      instruction: instruction ?? this.instruction,
      durationMin: durationMin ?? this.durationMin,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}

