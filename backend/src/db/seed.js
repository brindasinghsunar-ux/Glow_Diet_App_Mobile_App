const fs = require('fs');
const path = require('path');
const { all, get, run, transaction } = require('./database');
const { allergies, injuries, foods, workouts } = require('./catalog');
const { nowIso } = require('../utils/dates');

const SEED_VERSION = '1';

function migrate(db) {
  const schema = fs.readFileSync(path.join(__dirname, 'schema.sql'), 'utf8');
  db.exec(schema);
  const version = get(db, 'SELECT value FROM schema_meta WHERE key = ?', ['catalog_version']);
  if (!version) {
    transaction(db, () => seedCatalog(db));
  }
}

function seedCatalog(db) {
  const stamp = nowIso();
  for (const [code, name] of allergies) {
    run(db, 'INSERT OR IGNORE INTO allergies (code, name) VALUES (?, ?)', [code, name]);
  }
  for (const [code, name] of injuries) {
    run(db, 'INSERT OR IGNORE INTO injuries (code, name) VALUES (?, ?)', [code, name]);
  }
  for (const item of foods) {
    const inserted = run(
      db,
      `INSERT INTO food_items (
        name, description, meal_type, calories, protein_g, carbs_g, fiber_g,
        allergens, diet_tags, goal_tags, budget_level, hostel_friendly, serving, image_key
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        item.name, item.description, item.mealType, item.calories, item.protein, item.carbs, item.fiber,
        item.allergens, item.diet, item.goals, item.budget, item.hostel, item.serving, item.imageKey,
      ]
    );
    run(
      db,
      `INSERT INTO meals (
        food_item_id, name, meal_type, description, goal_tags, budget_level, hostel_friendly,
        calories, protein_g, carbs_g, fiber_g, allergens, diet_tags, serving, image_key, created_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        inserted.id, item.name, item.mealType, item.description, item.goals, item.budget, item.hostel,
        item.calories, item.protein, item.carbs, item.fiber, item.allergens, item.diet, item.serving,
        item.imageKey, stamp,
      ]
    );
  }
  for (const item of workouts) {
    const inserted = run(
      db,
      `INSERT INTO workouts (name, category, duration_min, difficulty, description, image_key, safety_note)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
      [
        item.name,
        item.category,
        item.duration,
        item.difficulty,
        item.description,
        item.imageKey,
        'Injury filters are conservative software rules, not medical clearance. Pain is a reason to stop. If a safe alternative is not available, the exercise is left out.',
      ]
    );
    item.exercises.forEach((exercise, index) => {
      run(
        db,
        `INSERT INTO workout_exercises (
          workout_id, sort_order, name, instructions, duration_sec, rest_sec, contraindications,
          alternative_name, alternative_instructions, alternative_contraindications
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          inserted.id,
          index + 1,
          exercise.name,
          exercise.instructions,
          exercise.duration,
          exercise.rest,
          exercise.contraindications,
          exercise.alternativeName,
          exercise.alternativeInstructions,
          exercise.alternativeContraindications,
        ]
      );
    });
  }
  run(db, 'INSERT INTO schema_meta (key, value) VALUES (?, ?)', ['catalog_version', SEED_VERSION]);
  const count = all(db, 'SELECT id FROM food_items').length;
  if (count !== foods.length) {
    throw new Error('Food catalog did not seed completely.');
  }
}

module.exports = { migrate };
