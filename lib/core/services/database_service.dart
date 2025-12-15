import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:mealmate/core/constants/app_constants.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  static Database? _database;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT,
        is_active INTEGER DEFAULT 1,
        is_verified INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        last_login_at TEXT
      )
    ''');

    // User profiles table
    await db.execute('''
      CREATE TABLE user_profiles (
        id TEXT PRIMARY KEY,
        user_id TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        avatar_url TEXT,
        date_of_birth TEXT,
        gender TEXT,
        height_cm REAL,
        current_weight_kg REAL,
        activity_level TEXT DEFAULT 'moderate',
        timezone TEXT DEFAULT 'UTC',
        unit_system TEXT DEFAULT 'metric',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Health goals table
    await db.execute('''
      CREATE TABLE health_goals (
        id TEXT PRIMARY KEY,
        user_id TEXT UNIQUE NOT NULL,
        target_weight_kg REAL,
        daily_calorie_goal INTEGER DEFAULT 2000,
        daily_water_goal_ml INTEGER DEFAULT 2500,
        protein_goal_g INTEGER,
        carbs_goal_g INTEGER,
        fat_goal_g INTEGER,
        diet_type TEXT DEFAULT 'none',
        allergies TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Foods table
    await db.execute('''
      CREATE TABLE foods (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        brand TEXT,
        serving_size REAL NOT NULL,
        serving_unit TEXT NOT NULL,
        calories INTEGER NOT NULL,
        protein_g REAL DEFAULT 0,
        carbs_g REAL DEFAULT 0,
        fat_g REAL DEFAULT 0,
        fiber_g REAL,
        sugar_g REAL,
        sodium_mg REAL,
        barcode TEXT,
        image_url TEXT,
        is_verified INTEGER DEFAULT 0,
        created_by TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Food entries table
    await db.execute('''
      CREATE TABLE food_entries (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        food_id TEXT,
        meal_type TEXT NOT NULL,
        serving_quantity REAL NOT NULL,
        calories INTEGER NOT NULL,
        protein_g REAL DEFAULT 0,
        carbs_g REAL DEFAULT 0,
        fat_g REAL DEFAULT 0,
        custom_food_name TEXT,
        image_url TEXT,
        notes TEXT,
        logged_at TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        FOREIGN KEY (food_id) REFERENCES foods(id) ON DELETE SET NULL
      )
    ''');

    // Water entries table
    await db.execute('''
      CREATE TABLE water_entries (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        amount_ml INTEGER NOT NULL,
        logged_at TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Recipes table
    await db.execute('''
      CREATE TABLE recipes (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        image_url TEXT,
        prep_time_min INTEGER,
        cook_time_min INTEGER,
        servings INTEGER DEFAULT 1,
        difficulty TEXT DEFAULT 'medium',
        calories_per_serving INTEGER,
        protein_g REAL,
        carbs_g REAL,
        fat_g REAL,
        category TEXT NOT NULL,
        cuisine TEXT,
        created_by TEXT,
        is_public INTEGER DEFAULT 1,
        view_count INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Recipe ingredients table
    await db.execute('''
      CREATE TABLE recipe_ingredients (
        id TEXT PRIMARY KEY,
        recipe_id TEXT NOT NULL,
        food_id TEXT,
        ingredient_name TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        notes TEXT,
        order_index INTEGER DEFAULT 0,
        FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
      )
    ''');

    // Recipe steps table
    await db.execute('''
      CREATE TABLE recipe_steps (
        id TEXT PRIMARY KEY,
        recipe_id TEXT NOT NULL,
        step_number INTEGER NOT NULL,
        instruction TEXT NOT NULL,
        duration_min INTEGER,
        image_url TEXT,
        FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
      )
    ''');

    // Recipe tags table
    await db.execute('''
      CREATE TABLE recipe_tags (
        id TEXT PRIMARY KEY,
        recipe_id TEXT NOT NULL,
        tag TEXT NOT NULL,
        FOREIGN KEY (recipe_id) REFERENCES recipes(id) ON DELETE CASCADE
      )
    ''');

    // User favorites table
    await db.execute('''
      CREATE TABLE user_favorites (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        recipe_id TEXT,
        food_id TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Weekly reports table
    await db.execute('''
      CREATE TABLE weekly_reports (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        week_start_date TEXT NOT NULL,
        week_end_date TEXT NOT NULL,
        total_calories INTEGER DEFAULT 0,
        avg_daily_calories INTEGER DEFAULT 0,
        total_water_ml INTEGER DEFAULT 0,
        avg_daily_water_ml INTEGER DEFAULT 0,
        avg_protein_g REAL DEFAULT 0,
        avg_carbs_g REAL DEFAULT 0,
        avg_fat_g REAL DEFAULT 0,
        active_days INTEGER DEFAULT 0,
        generated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // AI analyses table
    await db.execute('''
      CREATE TABLE ai_analyses (
        id TEXT PRIMARY KEY,
        report_id TEXT UNIQUE NOT NULL,
        insights TEXT,
        recommendations TEXT,
        warnings TEXT,
        nutrient_gaps TEXT,
        health_score INTEGER,
        generated_at TEXT NOT NULL,
        FOREIGN KEY (report_id) REFERENCES weekly_reports(id) ON DELETE CASCADE
      )
    ''');

    // Meal reminders table
    await db.execute('''
      CREATE TABLE meal_reminders (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        reminder_time TEXT NOT NULL,
        is_enabled INTEGER DEFAULT 1,
        repeat_days TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    // Create indexes
    await db.execute('CREATE INDEX idx_food_entries_user_date ON food_entries(user_id, logged_at)');
    await db.execute('CREATE INDEX idx_water_entries_user_date ON water_entries(user_id, logged_at)');
    await db.execute('CREATE INDEX idx_foods_barcode ON foods(barcode)');
    await db.execute('CREATE INDEX idx_recipes_category ON recipes(category)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database migrations here
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}

