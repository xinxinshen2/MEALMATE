/// User Pantry (Ingredients Inventory) Model
class PantryItem {
  final String id;
  final String userId;
  final String ingredientName;
  final double quantity;
  final String unit;
  final DateTime? expiryDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PantryItem({
    required this.id,
    required this.userId,
    required this.ingredientName,
    required this.quantity,
    required this.unit,
    this.expiryDate,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'ingredient_name': ingredientName,
      'quantity': quantity,
      'unit': unit,
      'expiry_date': expiryDate?.toIso8601String().split('T')[0],
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory PantryItem.fromJson(Map<String, dynamic> json) {
    return PantryItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      ingredientName: json['ingredient_name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      expiryDate: json['expiry_date'] != null
          ? DateTime.parse(json['expiry_date'] as String)
          : null,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  PantryItem copyWith({
    String? id,
    String? userId,
    String? ingredientName,
    double? quantity,
    String? unit,
    DateTime? expiryDate,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PantryItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      ingredientName: ingredientName ?? this.ingredientName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      expiryDate: expiryDate ?? this.expiryDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get displayText {
    final quantityStr = quantity == quantity.roundToDouble()
        ? quantity.round().toString()
        : quantity.toString();
    return '$quantityStr $unit $ingredientName';
  }
}

/// Shopping List Item Model
class ShoppingListItem {
  final String id;
  final String userId;
  final String ingredientName;
  final double quantity;
  final String unit;
  final String? recipeId;
  final bool isCompleted;
  final int priority; // 0: normal, 1: high, 2: urgent
  final String? notes;
  final DateTime createdAt;
  final DateTime? completedAt;

  const ShoppingListItem({
    required this.id,
    required this.userId,
    required this.ingredientName,
    required this.quantity,
    required this.unit,
    this.recipeId,
    this.isCompleted = false,
    this.priority = 0,
    this.notes,
    required this.createdAt,
    this.completedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'ingredient_name': ingredientName,
      'quantity': quantity,
      'unit': unit,
      'recipe_id': recipeId,
      'is_completed': isCompleted,
      'priority': priority,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  factory ShoppingListItem.fromJson(Map<String, dynamic> json) {
    return ShoppingListItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      ingredientName: json['ingredient_name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      recipeId: json['recipe_id'] as String?,
      isCompleted: json['is_completed'] as bool? ?? false,
      priority: json['priority'] as int? ?? 0,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
    );
  }

  ShoppingListItem copyWith({
    String? id,
    String? userId,
    String? ingredientName,
    double? quantity,
    String? unit,
    String? recipeId,
    bool? isCompleted,
    int? priority,
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return ShoppingListItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      ingredientName: ingredientName ?? this.ingredientName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      recipeId: recipeId ?? this.recipeId,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  String get displayText {
    final quantityStr = quantity == quantity.roundToDouble()
        ? quantity.round().toString()
        : quantity.toString();
    return '$quantityStr $unit $ingredientName';
  }

  String get priorityLabel {
    switch (priority) {
      case 2:
        return 'Urgent';
      case 1:
        return 'High';
      default:
        return 'Normal';
    }
  }
}

