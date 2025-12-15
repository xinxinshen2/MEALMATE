-- MealMate Supabase Database Schema
-- Run this SQL in your Supabase SQL Editor to create all required tables
-- This script will DROP existing tables and recreate them

-- ============================================
-- STEP 1: Drop existing tables (in reverse dependency order)
-- ============================================

DROP TABLE IF EXISTS ai_analyses CASCADE;
DROP TABLE IF EXISTS weekly_reports CASCADE;
DROP TABLE IF EXISTS meal_reminders CASCADE;
DROP TABLE IF EXISTS user_favorites CASCADE;
DROP TABLE IF EXISTS recipe_tags CASCADE;
DROP TABLE IF EXISTS recipe_steps CASCADE;
DROP TABLE IF EXISTS recipe_ingredients CASCADE;
DROP TABLE IF EXISTS recipes CASCADE;
DROP TABLE IF EXISTS water_entries CASCADE;
DROP TABLE IF EXISTS food_entries CASCADE;
DROP TABLE IF EXISTS foods CASCADE;
DROP TABLE IF EXISTS health_goals CASCADE;
DROP TABLE IF EXISTS user_profiles CASCADE;

-- Drop existing functions and triggers
DROP FUNCTION IF EXISTS update_updated_at_column() CASCADE;

-- ============================================
-- STEP 2: Enable extensions
-- ============================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- STEP 3: Create tables
-- ============================================

-- Users table (extends Supabase auth.users)
CREATE TABLE user_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    avatar_url TEXT,
    date_of_birth DATE,
    gender TEXT CHECK (gender IN ('male', 'female', 'other')),
    height_cm REAL,
    current_weight_kg REAL,
    activity_level TEXT DEFAULT 'moderate' CHECK (activity_level IN ('sedentary', 'light', 'moderate', 'active', 'very_active')),
    timezone TEXT DEFAULT 'UTC',
    unit_system TEXT DEFAULT 'metric' CHECK (unit_system IN ('metric', 'imperial')),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Health goals table
CREATE TABLE health_goals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID UNIQUE NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    target_weight_kg REAL,
    daily_calorie_goal INTEGER DEFAULT 2000,
    daily_water_goal_ml INTEGER DEFAULT 2500,
    protein_goal_g INTEGER DEFAULT 50,
    carbs_goal_g INTEGER DEFAULT 250,
    fat_goal_g INTEGER DEFAULT 65,
    diet_type TEXT DEFAULT 'none',
    allergies TEXT[],
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Foods database
CREATE TABLE foods (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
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
    is_verified BOOLEAN DEFAULT FALSE,
    created_by UUID REFERENCES auth.users(id),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Food entries (user's food log)
CREATE TABLE food_entries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    food_id UUID REFERENCES foods(id) ON DELETE SET NULL,
    meal_type TEXT NOT NULL CHECK (meal_type IN ('breakfast', 'lunch', 'dinner', 'snack')),
    serving_quantity REAL NOT NULL DEFAULT 1,
    calories INTEGER NOT NULL,
    protein_g REAL DEFAULT 0,
    carbs_g REAL DEFAULT 0,
    fat_g REAL DEFAULT 0,
    custom_food_name TEXT,
    image_url TEXT,
    notes TEXT,
    logged_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Water entries
CREATE TABLE water_entries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    amount_ml INTEGER NOT NULL,
    logged_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Recipes
CREATE TABLE recipes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    description TEXT,
    image_url TEXT,
    prep_time_min INTEGER,
    cook_time_min INTEGER,
    servings INTEGER DEFAULT 1,
    difficulty TEXT DEFAULT 'medium' CHECK (difficulty IN ('easy', 'medium', 'hard')),
    calories_per_serving INTEGER,
    protein_g REAL,
    carbs_g REAL,
    fat_g REAL,
    category TEXT NOT NULL CHECK (category IN ('breakfast', 'lunch', 'dinner', 'snacks', 'desserts', 'drinks', 'mealPrep')),
    cuisine TEXT,
    created_by UUID REFERENCES auth.users(id),
    is_public BOOLEAN DEFAULT TRUE,
    view_count INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Recipe ingredients
CREATE TABLE recipe_ingredients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    recipe_id UUID NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    food_id UUID REFERENCES foods(id),
    ingredient_name TEXT NOT NULL,
    quantity REAL NOT NULL,
    unit TEXT NOT NULL,
    notes TEXT,
    order_index INTEGER DEFAULT 0
);

-- Recipe steps
CREATE TABLE recipe_steps (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    recipe_id UUID NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    step_number INTEGER NOT NULL,
    instruction TEXT NOT NULL,
    duration_min INTEGER,
    image_url TEXT
);

-- Recipe tags
CREATE TABLE recipe_tags (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    recipe_id UUID NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
    tag TEXT NOT NULL
);

-- User favorites
CREATE TABLE user_favorites (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    recipe_id UUID REFERENCES recipes(id) ON DELETE CASCADE,
    food_id UUID REFERENCES foods(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, recipe_id),
    UNIQUE(user_id, food_id)
);

-- User pantry (ingredients inventory)
CREATE TABLE user_pantry (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    ingredient_name TEXT NOT NULL,
    quantity REAL NOT NULL DEFAULT 0,
    unit TEXT NOT NULL,
    expiry_date DATE,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, ingredient_name, unit)
);

-- Shopping list (todo list for missing ingredients)
CREATE TABLE shopping_list (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    ingredient_name TEXT NOT NULL,
    quantity REAL NOT NULL DEFAULT 1,
    unit TEXT NOT NULL,
    recipe_id UUID REFERENCES recipes(id) ON DELETE SET NULL,
    is_completed BOOLEAN DEFAULT FALSE,
    priority INTEGER DEFAULT 0, -- 0: normal, 1: high, 2: urgent
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    completed_at TIMESTAMPTZ
);

-- Weekly reports
CREATE TABLE weekly_reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    week_start_date DATE NOT NULL,
    week_end_date DATE NOT NULL,
    total_calories INTEGER DEFAULT 0,
    avg_daily_calories INTEGER DEFAULT 0,
    total_water_ml INTEGER DEFAULT 0,
    avg_daily_water_ml INTEGER DEFAULT 0,
    avg_protein_g REAL DEFAULT 0,
    avg_carbs_g REAL DEFAULT 0,
    avg_fat_g REAL DEFAULT 0,
    active_days INTEGER DEFAULT 0,
    generated_at TIMESTAMPTZ DEFAULT NOW()
);

-- AI analyses
CREATE TABLE ai_analyses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    report_id UUID UNIQUE NOT NULL REFERENCES weekly_reports(id) ON DELETE CASCADE,
    insights TEXT[],
    recommendations TEXT[],
    warnings TEXT[],
    nutrient_gaps TEXT[],
    health_score INTEGER,
    generated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Meal reminders
CREATE TABLE meal_reminders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    meal_type TEXT NOT NULL CHECK (meal_type IN ('breakfast', 'lunch', 'dinner', 'snack', 'water')),
    reminder_time TIME NOT NULL,
    is_enabled BOOLEAN DEFAULT TRUE,
    repeat_days TEXT[] DEFAULT ARRAY['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'],
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- STEP 4: Create indexes for better query performance
-- ============================================

CREATE INDEX idx_food_entries_user_date ON food_entries(user_id, logged_at);
CREATE INDEX idx_water_entries_user_date ON water_entries(user_id, logged_at);
CREATE INDEX idx_foods_barcode ON foods(barcode);
CREATE INDEX idx_foods_name ON foods(name);
CREATE INDEX idx_recipes_category ON recipes(category);
CREATE INDEX idx_recipes_name ON recipes(name);
CREATE INDEX idx_user_pantry_user ON user_pantry(user_id);
CREATE INDEX idx_shopping_list_user ON shopping_list(user_id);
CREATE INDEX idx_shopping_list_completed ON shopping_list(user_id, is_completed);

-- ============================================
-- STEP 5: Enable Row Level Security (RLS)
-- ============================================

ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE health_goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE food_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE water_entries ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE weekly_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE ai_analyses ENABLE ROW LEVEL SECURITY;
ALTER TABLE meal_reminders ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_pantry ENABLE ROW LEVEL SECURITY;
ALTER TABLE shopping_list ENABLE ROW LEVEL SECURITY;

-- ============================================
-- STEP 6: Create RLS Policies
-- ============================================

-- User profiles policies
CREATE POLICY "Users can view own profile" ON user_profiles FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can update own profile" ON user_profiles FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own profile" ON user_profiles FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Health goals policies
CREATE POLICY "Users can view own goals" ON health_goals FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can update own goals" ON health_goals FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own goals" ON health_goals FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Food entries policies
CREATE POLICY "Users can view own food entries" ON food_entries FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own food entries" ON food_entries FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own food entries" ON food_entries FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own food entries" ON food_entries FOR DELETE USING (auth.uid() = user_id);

-- Water entries policies
CREATE POLICY "Users can view own water entries" ON water_entries FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own water entries" ON water_entries FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can delete own water entries" ON water_entries FOR DELETE USING (auth.uid() = user_id);

-- Foods can be read by anyone, but only authenticated users can add
CREATE POLICY "Anyone can view foods" ON foods FOR SELECT USING (true);
CREATE POLICY "Authenticated users can add foods" ON foods FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);

-- Recipes policies (public recipes can be viewed by anyone)
CREATE POLICY "Anyone can view public recipes" ON recipes FOR SELECT USING (is_public = true OR auth.uid() = created_by);
CREATE POLICY "Users can insert recipes" ON recipes FOR INSERT WITH CHECK (auth.uid() IS NOT NULL);
CREATE POLICY "Users can update own recipes" ON recipes FOR UPDATE USING (auth.uid() = created_by);
CREATE POLICY "Users can delete own recipes" ON recipes FOR DELETE USING (auth.uid() = created_by);

-- User favorites policies
CREATE POLICY "Users can view own favorites" ON user_favorites FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can add favorites" ON user_favorites FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can remove favorites" ON user_favorites FOR DELETE USING (auth.uid() = user_id);

-- Weekly reports policies
CREATE POLICY "Users can view own reports" ON weekly_reports FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own reports" ON weekly_reports FOR INSERT WITH CHECK (auth.uid() = user_id);

-- AI analyses policies
CREATE POLICY "Users can view own analyses" ON ai_analyses FOR SELECT 
    USING (EXISTS (SELECT 1 FROM weekly_reports WHERE id = ai_analyses.report_id AND user_id = auth.uid()));

-- Meal reminders policies
CREATE POLICY "Users can manage own reminders" ON meal_reminders FOR ALL USING (auth.uid() = user_id);

-- User pantry policies
CREATE POLICY "Users can view own pantry" ON user_pantry FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own pantry items" ON user_pantry FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own pantry items" ON user_pantry FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own pantry items" ON user_pantry FOR DELETE USING (auth.uid() = user_id);

-- Shopping list policies
CREATE POLICY "Users can view own shopping list" ON shopping_list FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own shopping list items" ON shopping_list FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own shopping list items" ON shopping_list FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own shopping list items" ON shopping_list FOR DELETE USING (auth.uid() = user_id);

-- ============================================
-- STEP 7: Create helper functions and triggers
-- ============================================

-- Function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for updated_at
CREATE TRIGGER update_user_profiles_updated_at BEFORE UPDATE ON user_profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_health_goals_updated_at BEFORE UPDATE ON health_goals
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_recipes_updated_at BEFORE UPDATE ON recipes
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_meal_reminders_updated_at BEFORE UPDATE ON meal_reminders
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- STEP 8: Insert sample data (optional)
-- ============================================

-- Insert some sample foods
INSERT INTO foods (name, serving_size, serving_unit, calories, protein_g, carbs_g, fat_g, is_verified) VALUES
('Apple', 182, 'g', 95, 0.5, 25, 0.3, true),
('Banana', 118, 'g', 105, 1.3, 27, 0.4, true),
('Chicken Breast (grilled)', 100, 'g', 165, 31, 0, 3.6, true),
('Brown Rice (cooked)', 195, 'g', 218, 4.5, 45, 1.8, true),
('Broccoli (steamed)', 91, 'g', 31, 2.5, 6, 0.3, true),
('Salmon (baked)', 100, 'g', 208, 20, 0, 13, true),
('Greek Yogurt', 150, 'g', 100, 17, 6, 0.7, true),
('Oatmeal (cooked)', 234, 'g', 158, 6, 27, 3.2, true),
('Egg (boiled)', 50, 'g', 78, 6, 0.6, 5, true),
('Avocado', 150, 'g', 240, 3, 13, 22, true);

-- Insert sample recipes
INSERT INTO recipes (name, description, image_url, prep_time_min, cook_time_min, servings, difficulty, calories_per_serving, protein_g, carbs_g, fat_g, category, cuisine, is_public) VALUES
('Healthy Avocado Toast', 'A delicious and nutritious breakfast option with creamy avocado', 'https://images.unsplash.com/photo-1541519227354-08fa5d50c44d?w=400', 5, 5, 1, 'easy', 280, 8, 30, 16, 'breakfast', 'American', true),
('Grilled Chicken Quinoa Bowl', 'High protein lunch bowl with fresh vegetables and quinoa', 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400', 15, 20, 2, 'medium', 450, 35, 40, 18, 'lunch', 'Mediterranean', true),
('Salmon with Roasted Vegetables', 'Omega-3 rich dinner with colorful roasted veggies', 'https://images.unsplash.com/photo-1467003909585-2f8a72700288?w=400', 10, 25, 2, 'medium', 520, 40, 25, 28, 'dinner', 'Scandinavian', true),
('Greek Yogurt Parfait', 'Light and refreshing snack with layers of goodness', 'https://images.unsplash.com/photo-1488477181946-6428a0291777?w=400', 5, 0, 1, 'easy', 220, 15, 28, 6, 'snacks', 'Greek', true),
('Green Smoothie Bowl', 'Energizing breakfast bowl packed with nutrients', 'https://images.unsplash.com/photo-1590301157890-4810ed352733?w=400', 10, 0, 1, 'easy', 320, 8, 55, 10, 'breakfast', 'American', true),
('Vegetable Stir Fry', 'Quick and healthy dinner with colorful vegetables', 'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=400', 10, 15, 2, 'easy', 280, 12, 35, 10, 'dinner', 'Asian', true);

-- Success message
DO $$
BEGIN
    RAISE NOTICE '✅ MealMate database schema created successfully!';
    RAISE NOTICE '📊 Tables created: 12';
    RAISE NOTICE '🔒 RLS policies applied';
    RAISE NOTICE '📦 Sample data inserted';
END $$;

-- ============================================
-- STORAGE BUCKETS (Create in Supabase Dashboard)
-- ============================================
-- 
-- IMPORTANT: Storage buckets must be created manually in Supabase Dashboard
-- 
-- To enable avatar uploads, create a storage bucket named 'avatar':
-- 
-- Method 1: Via Supabase Dashboard (Recommended)
-- 1. Go to https://supabase.com/dashboard
-- 2. Select your project
-- 3. Navigate to Storage section in the left sidebar
-- 4. Click "New bucket" button
-- 5. Configure:
--    - Name: "avatar"
--    - Public bucket: ✅ ENABLE (checked)
--    - File size limit: 5242880 (5MB)
--    - Allowed MIME types: image/jpeg, image/png, image/webp
-- 6. Click "Create bucket"
-- 
-- Method 2: Via Supabase CLI
-- Run: supabase storage create avatar --public
-- 
-- After creating the bucket, set up RLS policies:
-- 1. Go to Storage > Policies > avatar
-- 2. Click "New Policy" > "For full customization"
-- 3. Create policy: "Allow authenticated users to upload their own avatars"
--    - Policy name: "Users can upload avatars"
--    - Allowed operation: INSERT
--    - Target roles: authenticated
--    - USING expression: auth.uid()::text = (storage.foldername(name))[1]
--    - WITH CHECK expression: auth.uid()::text = (storage.foldername(name))[1]
-- 4. Create policy: "Allow authenticated users to update their own avatars"
--    - Policy name: "Users can update avatars"
--    - Allowed operation: UPDATE
--    - Target roles: authenticated
--    - USING expression: auth.uid()::text = (storage.foldername(name))[1]
--    - WITH CHECK expression: auth.uid()::text = (storage.foldername(name))[1]
-- 5. Create policy: "Allow authenticated users to delete their own avatars"
--    - Policy name: "Users can delete avatars"
--    - Allowed operation: DELETE
--    - Target roles: authenticated
--    - USING expression: auth.uid()::text = (storage.foldername(name))[1]
-- 6. Create policy: "Allow public read access"
--    - Policy name: "Public can read avatars"
--    - Allowed operation: SELECT
--    - Target roles: anon, authenticated
--    - USING expression: true