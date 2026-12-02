const { all, get, run } = require('../db/database');
const { HttpError } = require('../utils/http');
const { nowIso, assertLogDate, isoDate } = require('../utils/dates');
const { loadProfile } = require('./profileService');

function dietAllows(tags, preference) {
  const set = new Set(String(tags || '').split(',').map((item) => item.trim()).filter(Boolean));
  if (preference === 'vegan') return set.has('vegan');
  if (preference === 'vegetarian') return set.has('vegan') || set.has('vegetarian');
  if (preference === 'eggetarian') return set.has('vegan') || set.has('vegetarian') || set.has('eggetarian');
  if (preference === 'pescatarian') return set.has('vegan') || set.has('vegetarian') || set.has('pescatarian');
  return true;
}

function blockedByAllergy(item, allergyCodes, otherText) {
  const allergens = new Set(String(item.allergens || '').split(',').map((code) => code.trim()).filter(Boolean));
  if (allergyCodes.some((code) => code !== 'other' && allergens.has(code))) return true;
  const extras = String(otherText || '')
    .split(',')
    .map((part) => part.trim().toLowerCase())
    .filter((part) => part.length > 2);
  const haystack = `${item.name} ${item.description}`.toLowerCase();
  return extras.some((extra) => haystack.includes(extra));
}

function userFoodContext(db, userId) {
  const bundle = loadProfile(db, userId);
  return {
    allergies: bundle.allergies.map((item) => item.code),
    otherAllergies: bundle.profile?.other_allergies || '',
    diet: bundle.profile?.dietary_preference || 'no_preference',
    budget: bundle.profile?.budget_preference || 'flexible',
    goalType: bundle.goal?.goal_type || 'wellness',
  };
}

function allowedFood(item, context) {
  if (!dietAllows(item.diet_tags, context.diet)) return false;
  if (blockedByAllergy(item, context.allergies, context.otherAllergies)) return false;
  return true;
}

function presentFood(row, context) {
  let score = 0;
  const goals = String(row.goal_tags || '');
  if (goals.includes(context.goalType)) score += 3;
  if (goals.includes('wellness')) score += 1;
  if (context.budget === 'low' && row.budget_level === 'low') score += 2;
  if (row.hostel_friendly) score += 1;
  return {
    id: row.id,
    mealId: row.meal_id || null,
    foodItemId: row.food_item_id || row.id,
    name: row.name,
    description: row.description,
    mealType: row.meal_type,
    calories: row.calories,
    proteinG: row.protein_g,
    carbsG: row.carbs_g,
    fiberG: row.fiber_g,
    allergens: String(row.allergens || '').split(',').filter(Boolean),
    dietTags: String(row.diet_tags || '').split(',').filter(Boolean),
    goalTags: goals.split(',').filter(Boolean),
    budgetLevel: row.budget_level,
    hostelFriendly: Boolean(row.hostel_friendly),
    serving: row.serving,
    imageKey: row.image_key,
    score,
  };
}

function recommendMeals(db, userId, mealType) {
  const context = userFoodContext(db, userId);
  const params = [];
  let sql = 'SELECT m.*, m.id AS meal_id, m.food_item_id FROM meals m';
  if (mealType) {
    sql += ' WHERE m.meal_type = ?';
    params.push(mealType);
  }
  const rows = all(db, sql, params)
    .filter((row) => allowedFood(row, context))
    .map((row) => presentFood(row, context))
    .sort((a, b) => b.score - a.score || a.name.localeCompare(b.name));
  return {
    meals: rows,
    context: {
      dietaryPreference: context.diet,
      allergies: context.allergies,
      budgetPreference: context.budget,
      note: 'Recommendations skip foods that match your saved allergies or dietary preference. Hostel-friendly, lower-cost plates are ranked higher when you choose a low budget.',
    },
  };
}

function searchFoods(db, userId, query, mealType) {
  const context = userFoodContext(db, userId);
  const params = [];
  let sql = 'SELECT * FROM food_items WHERE 1 = 1';
  if (mealType) {
    sql += ' AND meal_type = ?';
    params.push(mealType);
  }
  if (query) {
    sql += ' AND (name LIKE ? OR description LIKE ?)';
    params.push(`%${query}%`, `%${query}%`);
  }
  const foods = all(db, sql, params)
    .filter((row) => allowedFood(row, context))
    .map((row) => presentFood(row, context));
  return { foods, hiddenBecauseOfProfile: true };
}

function logMeal(db, userId, body) {
  const mealType = body.mealType;
  if (!['breakfast', 'lunch', 'dinner', 'snack'].includes(mealType)) {
    throw new HttpError(400, 'Choose breakfast, lunch, dinner, or snack.');
  }
  const servings = Number(body.servings || 1);
  if (!Number.isFinite(servings) || servings <= 0 || servings > 6) {
    throw new HttpError(400, 'Servings must be between 0 and 6.');
  }
  const loggedOn = assertLogDate(body.loggedOn);
  let name;
  let calories;
  let protein;
  let carbs;
  let fiber;
  let foodItemId = body.foodItemId || null;
  let mealId = body.mealId || null;
  const source = ['manual', 'plan', 'scanner'].includes(body.source) ? body.source : 'manual';

  if (foodItemId) {
    const food = get(db, 'SELECT * FROM food_items WHERE id = ?', [foodItemId]);
    if (!food) throw new HttpError(404, 'That food is not in the catalog.');
    const context = userFoodContext(db, userId);
    if (!allowedFood(food, context)) {
      throw new HttpError(422, 'This food matches an allergy or dietary preference on your profile, so it was not logged.');
    }
    name = food.name;
    calories = food.calories * servings;
    protein = food.protein_g * servings;
    carbs = food.carbs_g * servings;
    fiber = food.fiber_g * servings;
  } else if (mealId) {
    const meal = get(db, 'SELECT * FROM meals WHERE id = ?', [mealId]);
    if (!meal) throw new HttpError(404, 'That meal is not available.');
    const context = userFoodContext(db, userId);
    if (!allowedFood(meal, context)) {
      throw new HttpError(422, 'This meal matches an allergy or dietary preference on your profile, so it was not logged.');
    }
    name = meal.name;
    calories = meal.calories * servings;
    protein = meal.protein_g * servings;
    carbs = meal.carbs_g * servings;
    fiber = meal.fiber_g * servings;
    foodItemId = meal.food_item_id;
  } else {
    name = String(body.name || '').trim();
    calories = Number(body.calories);
    protein = Number(body.proteinG);
    carbs = Number(body.carbsG);
    fiber = Number(body.fiberG);
    if (name.length < 2) throw new HttpError(400, 'Enter a food name.');
    for (const [label, value, max] of [
      ['calories', calories, 2500],
      ['protein', protein, 250],
      ['carbohydrates', carbs, 400],
      ['fiber', fiber, 80],
    ]) {
      if (!Number.isFinite(value) || value < 0 || value > max) {
        throw new HttpError(400, `Enter a realistic ${label} value.`);
      }
    }
    calories *= servings;
    protein *= servings;
    carbs *= servings;
    fiber *= servings;
  }

  const inserted = run(
    db,
    `INSERT INTO meal_logs (
      user_id, food_item_id, meal_id, meal_type, name, calories, protein_g, carbs_g, fiber_g,
      servings, logged_on, source, created_at
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [userId, foodItemId, mealId, mealType, name, round(calories), round(protein), round(carbs), round(fiber), servings, loggedOn, source, nowIso()]
  );
  touchHabit(db, userId, loggedOn, 'meals_logged');
  return getMealLog(db, userId, inserted.id);
}

function round(value) {
  return Math.round(value * 10) / 10;
}

function getMealLog(db, userId, id) {
  const row = get(db, 'SELECT * FROM meal_logs WHERE id = ? AND user_id = ?', [id, userId]);
  if (!row) throw new HttpError(404, 'Meal log not found.');
  return presentLog(row);
}

function listMealLogs(db, userId, loggedOn) {
  const params = [userId];
  let sql = 'SELECT * FROM meal_logs WHERE user_id = ?';
  if (loggedOn) {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(loggedOn)) throw new HttpError(400, 'Use a valid date.');
    sql += ' AND logged_on = ?';
    params.push(loggedOn);
  }
  sql += ' ORDER BY logged_on DESC, id DESC';
  const logs = all(db, sql, params).map(presentLog);
  const day = loggedOn || isoDate();
  const todays = logs.filter((log) => log.loggedOn === day);
  return { logs, totals: sumLogs(loggedOn ? logs : todays), date: day };
}

function presentLog(row) {
  return {
    id: row.id,
    foodItemId: row.food_item_id,
    mealId: row.meal_id,
    mealType: row.meal_type,
    name: row.name,
    calories: row.calories,
    proteinG: row.protein_g,
    carbsG: row.carbs_g,
    fiberG: row.fiber_g,
    servings: row.servings,
    loggedOn: row.logged_on,
    source: row.source,
    createdAt: row.created_at,
  };
}

function sumLogs(logs) {
  return logs.reduce(
    (sum, log) => ({
      calories: round(sum.calories + log.calories),
      proteinG: round(sum.proteinG + log.proteinG),
      carbsG: round(sum.carbsG + log.carbsG),
      fiberG: round(sum.fiberG + log.fiberG),
    }),
    { calories: 0, proteinG: 0, carbsG: 0, fiberG: 0 }
  );
}

function deleteMealLog(db, userId, id) {
  const existing = get(db, 'SELECT id FROM meal_logs WHERE id = ? AND user_id = ?', [id, userId]);
  if (!existing) throw new HttpError(404, 'Meal log not found.');
  run(db, 'DELETE FROM meal_logs WHERE id = ? AND user_id = ?', [id, userId]);
}

function touchHabit(db, userId, day, column) {
  run(
    db,
    `INSERT INTO habit_logs (user_id, habit_date, meals_logged, workout_done, steps_done, created_at)
     VALUES (?, ?, ?, ?, ?, ?)
     ON CONFLICT(user_id, habit_date) DO UPDATE SET ${column} = 1`,
    [userId, day, column === 'meals_logged' ? 1 : 0, column === 'workout_done' ? 1 : 0, column === 'steps_done' ? 1 : 0, nowIso()]
  );
}

function nutritionHistory(db, userId, days = 14) {
  const rows = all(
    db,
    `SELECT logged_on AS day,
            ROUND(SUM(calories), 1) AS calories,
            ROUND(SUM(protein_g), 1) AS proteinG,
            ROUND(SUM(carbs_g), 1) AS carbsG,
            ROUND(SUM(fiber_g), 1) AS fiberG
     FROM meal_logs
     WHERE user_id = ?
     GROUP BY logged_on
     ORDER BY logged_on DESC
     LIMIT ?`,
    [userId, days]
  );
  return rows.reverse();
}

module.exports = {
  recommendMeals,
  searchFoods,
  logMeal,
  listMealLogs,
  deleteMealLog,
  touchHabit,
  sumLogs,
  nutritionHistory,
  allowedFood,
  userFoodContext,
};
