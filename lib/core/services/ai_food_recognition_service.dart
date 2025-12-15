import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// AI Food Recognition Service Provider
final aiFoodRecognitionProvider = Provider((ref) => AIFoodRecognitionService());

/// Recognized food item with estimated nutrition
class RecognizedFood {
  final String name;
  final double confidence;
  final int estimatedCalories;
  final int estimatedProtein;
  final int estimatedCarbs;
  final int estimatedFat;
  final int estimatedServingG;

  RecognizedFood({
    required this.name,
    required this.confidence,
    required this.estimatedCalories,
    required this.estimatedProtein,
    required this.estimatedCarbs,
    required this.estimatedFat,
    required this.estimatedServingG,
  });
}

/// AI Food Recognition Service using Google ML Kit (Free, On-Device)
class AIFoodRecognitionService {
  final ImageLabeler _imageLabeler = ImageLabeler(
    options: ImageLabelerOptions(confidenceThreshold: 0.5),
  );

  /// Food nutrition database (estimated values per 100g)
  /// In production, use a real food database API like USDA or Nutritionix
  static const Map<String, Map<String, int>> _foodNutritionDb = {
    // Fruits
    'apple': {'calories': 52, 'protein': 0, 'carbs': 14, 'fat': 0, 'serving': 150},
    'banana': {'calories': 89, 'protein': 1, 'carbs': 23, 'fat': 0, 'serving': 120},
    'orange': {'calories': 47, 'protein': 1, 'carbs': 12, 'fat': 0, 'serving': 130},
    'strawberry': {'calories': 32, 'protein': 1, 'carbs': 8, 'fat': 0, 'serving': 100},
    'grapes': {'calories': 69, 'protein': 1, 'carbs': 18, 'fat': 0, 'serving': 100},
    'watermelon': {'calories': 30, 'protein': 1, 'carbs': 8, 'fat': 0, 'serving': 150},
    'mango': {'calories': 60, 'protein': 1, 'carbs': 15, 'fat': 0, 'serving': 150},
    
    // Vegetables
    'broccoli': {'calories': 34, 'protein': 3, 'carbs': 7, 'fat': 0, 'serving': 100},
    'carrot': {'calories': 41, 'protein': 1, 'carbs': 10, 'fat': 0, 'serving': 80},
    'tomato': {'calories': 18, 'protein': 1, 'carbs': 4, 'fat': 0, 'serving': 100},
    'lettuce': {'calories': 15, 'protein': 1, 'carbs': 3, 'fat': 0, 'serving': 50},
    'cucumber': {'calories': 16, 'protein': 1, 'carbs': 4, 'fat': 0, 'serving': 100},
    'spinach': {'calories': 23, 'protein': 3, 'carbs': 4, 'fat': 0, 'serving': 50},
    
    // Proteins
    'chicken': {'calories': 165, 'protein': 31, 'carbs': 0, 'fat': 4, 'serving': 100},
    'beef': {'calories': 250, 'protein': 26, 'carbs': 0, 'fat': 15, 'serving': 100},
    'fish': {'calories': 206, 'protein': 22, 'carbs': 0, 'fat': 12, 'serving': 100},
    'salmon': {'calories': 208, 'protein': 20, 'carbs': 0, 'fat': 13, 'serving': 100},
    'egg': {'calories': 155, 'protein': 13, 'carbs': 1, 'fat': 11, 'serving': 50},
    'tofu': {'calories': 76, 'protein': 8, 'carbs': 2, 'fat': 5, 'serving': 100},
    
    // Grains & Carbs
    'rice': {'calories': 130, 'protein': 3, 'carbs': 28, 'fat': 0, 'serving': 150},
    'bread': {'calories': 265, 'protein': 9, 'carbs': 49, 'fat': 3, 'serving': 30},
    'pasta': {'calories': 131, 'protein': 5, 'carbs': 25, 'fat': 1, 'serving': 150},
    'noodle': {'calories': 138, 'protein': 5, 'carbs': 25, 'fat': 2, 'serving': 150},
    'pizza': {'calories': 266, 'protein': 11, 'carbs': 33, 'fat': 10, 'serving': 100},
    'sandwich': {'calories': 250, 'protein': 10, 'carbs': 30, 'fat': 10, 'serving': 150},
    
    // Dairy
    'milk': {'calories': 42, 'protein': 3, 'carbs': 5, 'fat': 1, 'serving': 250},
    'cheese': {'calories': 402, 'protein': 25, 'carbs': 1, 'fat': 33, 'serving': 30},
    'yogurt': {'calories': 59, 'protein': 10, 'carbs': 4, 'fat': 0, 'serving': 150},
    'ice cream': {'calories': 207, 'protein': 4, 'carbs': 24, 'fat': 11, 'serving': 100},
    
    // Drinks
    'coffee': {'calories': 2, 'protein': 0, 'carbs': 0, 'fat': 0, 'serving': 250},
    'juice': {'calories': 45, 'protein': 1, 'carbs': 10, 'fat': 0, 'serving': 250},
    'smoothie': {'calories': 120, 'protein': 3, 'carbs': 25, 'fat': 2, 'serving': 300},
    
    // Snacks & Desserts
    'cookie': {'calories': 502, 'protein': 5, 'carbs': 64, 'fat': 25, 'serving': 30},
    'cake': {'calories': 257, 'protein': 4, 'carbs': 38, 'fat': 10, 'serving': 80},
    'chocolate': {'calories': 546, 'protein': 5, 'carbs': 60, 'fat': 31, 'serving': 40},
    'chips': {'calories': 536, 'protein': 7, 'carbs': 53, 'fat': 35, 'serving': 30},
    'popcorn': {'calories': 387, 'protein': 13, 'carbs': 78, 'fat': 5, 'serving': 30},
    
    // Fast Food
    'burger': {'calories': 295, 'protein': 17, 'carbs': 24, 'fat': 14, 'serving': 150},
    'fries': {'calories': 312, 'protein': 3, 'carbs': 41, 'fat': 15, 'serving': 100},
    'hot dog': {'calories': 290, 'protein': 10, 'carbs': 24, 'fat': 18, 'serving': 100},
    'taco': {'calories': 226, 'protein': 9, 'carbs': 20, 'fat': 13, 'serving': 80},
    
    // Asian Food
    'sushi': {'calories': 150, 'protein': 6, 'carbs': 22, 'fat': 4, 'serving': 100},
    'ramen': {'calories': 190, 'protein': 8, 'carbs': 26, 'fat': 7, 'serving': 400},
    'fried rice': {'calories': 163, 'protein': 4, 'carbs': 20, 'fat': 8, 'serving': 200},
    'dumpling': {'calories': 80, 'protein': 4, 'carbs': 10, 'fat': 3, 'serving': 50},
    
    // Salads
    'salad': {'calories': 20, 'protein': 2, 'carbs': 4, 'fat': 0, 'serving': 150},
    'caesar salad': {'calories': 190, 'protein': 8, 'carbs': 8, 'fat': 16, 'serving': 200},
    
    // Default for unknown food
    'food': {'calories': 150, 'protein': 5, 'carbs': 20, 'fat': 5, 'serving': 100},
    'meal': {'calories': 400, 'protein': 20, 'carbs': 40, 'fat': 15, 'serving': 300},
    'dish': {'calories': 300, 'protein': 15, 'carbs': 30, 'fat': 12, 'serving': 250},
  };

  /// Pick image from camera
  Future<File?> pickImageFromCamera() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    return pickedFile != null ? File(pickedFile.path) : null;
  }

  /// Pick image from gallery
  Future<File?> pickImageFromGallery() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    return pickedFile != null ? File(pickedFile.path) : null;
  }

  /// Recognize food in image using Google ML Kit
  Future<List<RecognizedFood>> recognizeFood(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final labels = await _imageLabeler.processImage(inputImage);

      final recognizedFoods = <RecognizedFood>[];

      for (final label in labels) {
        final foodName = label.label.toLowerCase();
        final confidence = label.confidence;

        // Try to find nutrition data for recognized label
        final nutrition = _findNutritionData(foodName);

        if (nutrition != null) {
          recognizedFoods.add(RecognizedFood(
            name: _capitalizeWords(foodName),
            confidence: confidence,
            estimatedCalories: nutrition['calories']!,
            estimatedProtein: nutrition['protein']!,
            estimatedCarbs: nutrition['carbs']!,
            estimatedFat: nutrition['fat']!,
            estimatedServingG: nutrition['serving']!,
          ));
        }
      }

      // If no food recognized, return a generic food item
      if (recognizedFoods.isEmpty && labels.isNotEmpty) {
        recognizedFoods.add(RecognizedFood(
          name: 'Unknown Food',
          confidence: 0.5,
          estimatedCalories: 150,
          estimatedProtein: 5,
          estimatedCarbs: 20,
          estimatedFat: 5,
          estimatedServingG: 100,
        ));
      }

      return recognizedFoods;
    } catch (e) {
      debugPrint('Error recognizing food: $e');
      return [];
    }
  }

  /// Find nutrition data for a food name
  Map<String, int>? _findNutritionData(String label) {
    // Direct match
    if (_foodNutritionDb.containsKey(label)) {
      return _foodNutritionDb[label];
    }

    // Partial match
    for (final entry in _foodNutritionDb.entries) {
      if (label.contains(entry.key) || entry.key.contains(label)) {
        return entry.value;
      }
    }

    // Food-related keywords
    final foodKeywords = [
      'food', 'meal', 'dish', 'fruit', 'vegetable', 'meat', 
      'dessert', 'snack', 'drink', 'beverage'
    ];

    for (final keyword in foodKeywords) {
      if (label.contains(keyword)) {
        return _foodNutritionDb['food'];
      }
    }

    return null;
  }

  /// Capitalize first letter of each word
  String _capitalizeWords(String text) {
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1);
    }).join(' ');
  }

  /// Dispose resources
  void dispose() {
    _imageLabeler.close();
  }
}

/// Free AI Food Recognition Options:
/// 
/// 1. **Google ML Kit Image Labeling** (Current Implementation)
///    - Free, on-device processing
///    - No API costs
///    - Works offline
///    - General object recognition (not food-specific)
///    - Pros: Free, fast, private
///    - Cons: Not specifically trained for food
/// 
/// 2. **TensorFlow Lite with Food Model**
///    - Free, on-device
///    - Can use pre-trained food models like Food-101
///    - Requires more setup
///    - Better accuracy for food
/// 
/// 3. **Edamam Food Recognition API**
///    - Free tier: 100 requests/month
///    - Food-specific AI
///    - Includes nutrition data
///    - URL: https://developer.edamam.com/
/// 
/// 4. **Clarifai Food Model**
///    - Free tier: 1000 operations/month
///    - High accuracy for food
///    - URL: https://www.clarifai.com/
/// 
/// 5. **OpenFoodFacts API**
///    - Completely free and open source
///    - Barcode-based food database
///    - Includes nutrition info
///    - URL: https://world.openfoodfacts.org/
/// 
/// 6. **USDA FoodData Central API**
///    - Completely free
///    - Comprehensive nutrition database
///    - Search by food name
///    - URL: https://fdc.nal.usda.gov/api-guide.html
/// 
/// For best results, combine ML Kit for image recognition
/// with USDA API for accurate nutrition data.

