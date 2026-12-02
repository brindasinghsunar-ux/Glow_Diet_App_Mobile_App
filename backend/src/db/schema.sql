PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY,
  email TEXT NOT NULL UNIQUE COLLATE NOCASE,
  password_hash TEXT NOT NULL,
  full_name TEXT NOT NULL,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS health_profiles (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  age INTEGER,
  gender TEXT,
  height_cm REAL,
  current_weight_kg REAL,
  target_weight_kg REAL,
  activity_level TEXT,
  dietary_preference TEXT,
  budget_preference TEXT,
  health_conditions TEXT,
  other_allergies TEXT,
  other_injuries TEXT,
  clinical_restriction INTEGER NOT NULL DEFAULT 0,
  onboarding_complete INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS goals (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  goal_type TEXT NOT NULL,
  current_weight_kg REAL,
  target_weight_kg REAL,
  timeline_weeks INTEGER,
  requested_timeline_weeks INTEGER,
  requested_target_weight_kg REAL,
  change_kg REAL,
  rate_kg_per_month REAL,
  safety_status TEXT NOT NULL,
  safety_message TEXT,
  accepted_safer_goal INTEGER NOT NULL DEFAULT 0,
  calorie_target INTEGER,
  protein_target_g INTEGER,
  carb_target_g INTEGER,
  fiber_target_g INTEGER,
  fat_target_g INTEGER,
  step_target INTEGER,
  estimate_note TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS allergies (
  id INTEGER PRIMARY KEY,
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS user_allergies (
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  allergy_id INTEGER NOT NULL REFERENCES allergies(id),
  PRIMARY KEY (user_id, allergy_id)
);

CREATE TABLE IF NOT EXISTS injuries (
  id INTEGER PRIMARY KEY,
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS user_injuries (
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  injury_id INTEGER NOT NULL REFERENCES injuries(id),
  PRIMARY KEY (user_id, injury_id)
);

CREATE TABLE IF NOT EXISTS food_items (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  meal_type TEXT NOT NULL,
  calories REAL NOT NULL,
  protein_g REAL NOT NULL,
  carbs_g REAL NOT NULL,
  fiber_g REAL NOT NULL,
  allergens TEXT NOT NULL DEFAULT '',
  diet_tags TEXT NOT NULL DEFAULT '',
  goal_tags TEXT NOT NULL DEFAULT '',
  budget_level TEXT NOT NULL,
  hostel_friendly INTEGER NOT NULL DEFAULT 0,
  serving TEXT NOT NULL,
  image_key TEXT NOT NULL DEFAULT 'bowl'
);

CREATE TABLE IF NOT EXISTS meals (
  id INTEGER PRIMARY KEY,
  food_item_id INTEGER REFERENCES food_items(id),
  name TEXT NOT NULL,
  meal_type TEXT NOT NULL,
  description TEXT,
  goal_tags TEXT,
  budget_level TEXT,
  hostel_friendly INTEGER NOT NULL DEFAULT 0,
  calories REAL NOT NULL,
  protein_g REAL NOT NULL,
  carbs_g REAL NOT NULL,
  fiber_g REAL NOT NULL,
  allergens TEXT NOT NULL DEFAULT '',
  diet_tags TEXT NOT NULL DEFAULT '',
  serving TEXT,
  image_key TEXT NOT NULL DEFAULT 'bowl',
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS meal_logs (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  food_item_id INTEGER REFERENCES food_items(id),
  meal_id INTEGER REFERENCES meals(id),
  meal_type TEXT NOT NULL,
  name TEXT NOT NULL,
  calories REAL NOT NULL,
  protein_g REAL NOT NULL,
  carbs_g REAL NOT NULL,
  fiber_g REAL NOT NULL,
  servings REAL NOT NULL DEFAULT 1,
  logged_on TEXT NOT NULL,
  source TEXT NOT NULL DEFAULT 'manual',
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS workouts (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  duration_min INTEGER NOT NULL,
  difficulty TEXT NOT NULL,
  description TEXT NOT NULL,
  image_key TEXT NOT NULL DEFAULT 'move',
  safety_note TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS workout_exercises (
  id INTEGER PRIMARY KEY,
  workout_id INTEGER NOT NULL REFERENCES workouts(id) ON DELETE CASCADE,
  sort_order INTEGER NOT NULL,
  name TEXT NOT NULL,
  instructions TEXT NOT NULL,
  duration_sec INTEGER NOT NULL,
  rest_sec INTEGER NOT NULL,
  contraindications TEXT NOT NULL DEFAULT '',
  alternative_name TEXT,
  alternative_instructions TEXT,
  alternative_contraindications TEXT NOT NULL DEFAULT ''
);

CREATE TABLE IF NOT EXISTS workout_logs (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  workout_id INTEGER NOT NULL REFERENCES workouts(id),
  duration_min INTEGER,
  notes TEXT,
  completed_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS weight_logs (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  weight_kg REAL NOT NULL,
  logged_on TEXT NOT NULL,
  created_at TEXT NOT NULL,
  UNIQUE (user_id, logged_on)
);

CREATE TABLE IF NOT EXISTS step_logs (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  steps INTEGER NOT NULL,
  calories_estimate REAL,
  logged_on TEXT NOT NULL,
  created_at TEXT NOT NULL,
  UNIQUE (user_id, logged_on)
);

CREATE TABLE IF NOT EXISTS subscriptions (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL UNIQUE REFERENCES users(id) ON DELETE CASCADE,
  plan TEXT NOT NULL,
  status TEXT NOT NULL,
  price REAL NOT NULL,
  payment_method TEXT,
  is_demo INTEGER NOT NULL DEFAULT 1,
  started_at TEXT NOT NULL,
  expires_at TEXT,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS habit_logs (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  habit_date TEXT NOT NULL,
  meals_logged INTEGER NOT NULL DEFAULT 0,
  workout_done INTEGER NOT NULL DEFAULT 0,
  steps_done INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  UNIQUE (user_id, habit_date)
);

CREATE TABLE IF NOT EXISTS user_settings (
  user_id INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  notify_meals INTEGER NOT NULL DEFAULT 1,
  notify_workouts INTEGER NOT NULL DEFAULT 1,
  notify_motivation INTEGER NOT NULL DEFAULT 1,
  share_analytics INTEGER NOT NULL DEFAULT 0,
  updated_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS password_resets (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash TEXT NOT NULL,
  expires_at TEXT NOT NULL,
  used INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS coach_messages (
  id INTEGER PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role TEXT NOT NULL,
  content TEXT NOT NULL,
  source TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS schema_meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_meal_logs_user_day ON meal_logs(user_id, logged_on);
CREATE INDEX IF NOT EXISTS idx_workout_logs_user ON workout_logs(user_id, completed_at);
CREATE INDEX IF NOT EXISTS idx_goals_user ON goals(user_id, id);
CREATE INDEX IF NOT EXISTS idx_coach_user ON coach_messages(user_id, id);
