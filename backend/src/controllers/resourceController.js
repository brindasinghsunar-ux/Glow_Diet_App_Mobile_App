const { env } = require('../config/env');
const { HttpError } = require('../utils/http');
const { nowIso } = require('../utils/dates');
const { get, run } = require('../db/database');
const { listCodes, presentProfile, loadProfile, saveProfile, updateSettings } = require('../services/profileService');
const { createGoal, updateGoal, latestGoal } = require('../services/goalService');
const { recommendMeals, searchFoods, logMeal, listMealLogs, deleteMealLog } = require('../services/nutritionService');
const { listWorkouts, getWorkout, logWorkout, listWorkoutLogs } = require('../services/workoutService');
const { progress, addWeight, listWeights, addSteps } = require('../services/progressService');
const { getDashboard } = require('../services/dashboardService');
const { listMessages, chat } = require('../services/coachService');
const { presentSubscription } = require('../services/profileService');

function reference(req, res) {
  const db = req.app.get('db');
  res.json({
    allergies: listCodes(db, 'allergies'),
    injuries: listCodes(db, 'injuries'),
    goals: [
      { code: 'weight_loss', name: 'Safe weight loss' },
      { code: 'muscle_gain', name: 'Muscle gain' },
      { code: 'maintenance', name: 'Weight maintenance' },
      { code: 'wellness', name: 'General wellness' },
    ],
    activityLevels: [
      { code: 'sedentary', name: 'Mostly seated' },
      { code: 'light', name: 'Light movement' },
      { code: 'moderate', name: 'Active most days' },
      { code: 'active', name: 'Hard training' },
      { code: 'very_active', name: 'Very hard training' },
    ],
    diets: [
      { code: 'no_preference', name: 'No preference' },
      { code: 'vegetarian', name: 'Vegetarian' },
      { code: 'vegan', name: 'Vegan' },
      { code: 'eggetarian', name: 'Eggetarian' },
      { code: 'pescatarian', name: 'Pescatarian' },
    ],
    budgets: [
      { code: 'low', name: 'Hostel / low budget' },
      { code: 'medium', name: 'Moderate' },
      { code: 'flexible', name: 'Flexible' },
    ],
    pricing: {
      monthly: env().monthlyPrice,
      trialDays: env().trialDays,
      currency: 'USD',
    },
  });
}

function profile(req, res) {
  res.json({ profile: presentProfile(loadProfile(req.app.get('db'), req.userId)) });
}

function updateProfile(req, res) {
  res.json({ profile: saveProfile(req.app.get('db'), req.userId, req.body || {}) });
}

function settings(req, res) {
  res.json({ settings: updateSettings(req.app.get('db'), req.userId, req.body || {}) });
}

function goals(req, res) {
  res.json({ goal: latestGoal(req.app.get('db'), req.userId) });
}

function postGoal(req, res) {
  const result = createGoal(req.app.get('db'), req.userId, req.body || {});
  res.status(result.needsReview ? 200 : 201).json(result);
}

function putGoal(req, res) {
  const result = updateGoal(req.app.get('db'), req.userId, Number(req.params.id), req.body || {});
  res.json(result);
}

function meals(req, res) {
  res.json(recommendMeals(req.app.get('db'), req.userId, req.query.mealType || null));
}

function foods(req, res) {
  res.json(searchFoods(req.app.get('db'), req.userId, String(req.query.q || '').trim(), req.query.mealType || null));
}

function postMealLog(req, res) {
  res.status(201).json({ log: logMeal(req.app.get('db'), req.userId, req.body || {}) });
}

function mealLogs(req, res) {
  res.json(listMealLogs(req.app.get('db'), req.userId, req.query.date || null));
}

function removeMealLog(req, res) {
  deleteMealLog(req.app.get('db'), req.userId, Number(req.params.id));
  res.json({ ok: true });
}

function workouts(req, res) {
  res.json(listWorkouts(req.app.get('db'), req.userId, req.query.category || null));
}

function workout(req, res) {
  res.json({ workout: getWorkout(req.app.get('db'), req.userId, Number(req.params.id)) });
}

function postWorkoutLog(req, res) {
  const row = logWorkout(req.app.get('db'), req.userId, req.body || {});
  res.status(201).json({
    log: {
      id: row.id,
      workoutId: row.workout_id,
      durationMin: row.duration_min,
      notes: row.notes,
      completedAt: row.completed_at,
    },
  });
}

function workoutLogs(req, res) {
  res.json(listWorkoutLogs(req.app.get('db'), req.userId));
}

function progressSummary(req, res) {
  res.json(progress(req.app.get('db'), req.userId));
}

function postWeight(req, res) {
  res.status(201).json(addWeight(req.app.get('db'), req.userId, req.body || {}));
}

function weights(req, res) {
  res.json(listWeights(req.app.get('db'), req.userId));
}

function postSteps(req, res) {
  res.status(201).json({ log: addSteps(req.app.get('db'), req.userId, req.body || {}) });
}

function subscription(req, res) {
  const bundle = loadProfile(req.app.get('db'), req.userId);
  res.json({
    subscription: presentSubscription(bundle.subscription),
    pricing: { monthly: env().monthlyPrice, trialDays: env().trialDays, currency: 'USD' },
    demo: true,
  });
}

function demoCheckout(req, res) {
  const db = req.app.get('db');
  const plan = req.body.plan;
  if (!['trial', 'monthly'].includes(plan)) {
    throw new HttpError(400, 'Choose the free trial or the monthly plan.');
  }
  const method = req.body.paymentMethod || (plan === 'trial' ? 'none' : '');
  if (plan === 'monthly' && !['demo_card', 'demo_wallet'].includes(method)) {
    throw new HttpError(400, 'Choose a demo payment method. No real payment is taken.');
  }
  const stamp = nowIso();
  const price = plan === 'monthly' ? env().monthlyPrice : 0;
  const expires = new Date(Date.now() + (plan === 'trial' ? env().trialDays : 30) * 86400000).toISOString();
  const existing = get(db, 'SELECT id FROM subscriptions WHERE user_id = ?', [req.userId]);
  if (existing) {
    run(
      db,
      `UPDATE subscriptions
       SET plan = ?, status = 'active', price = ?, payment_method = ?, is_demo = 1, started_at = ?, expires_at = ?, updated_at = ?
       WHERE user_id = ?`,
      [plan, price, method, stamp, expires, stamp, req.userId]
    );
  } else {
    run(
      db,
      `INSERT INTO subscriptions (user_id, plan, status, price, payment_method, is_demo, started_at, expires_at, updated_at)
       VALUES (?, ?, 'active', ?, ?, 1, ?, ?, ?)`,
      [req.userId, plan, price, method, stamp, expires, stamp]
    );
  }
  res.status(201).json({
    demoCheckout: true,
    message: 'Sandbox checkout complete. No real payment was taken and no bank was contacted.',
    subscription: presentSubscription(get(db, 'SELECT * FROM subscriptions WHERE user_id = ?', [req.userId])),
  });
}

function dashboard(req, res) {
  res.json(getDashboard(req.app.get('db'), req.userId));
}

function coachHistory(req, res) {
  res.json(listMessages(req.app.get('db'), req.userId));
}

function coachChat(req, res) {
  res.json(chat(req.app.get('db'), req.userId, req.body.message));
}

function scanDemo(req, res) {
  const configured = Boolean(env().foodVisionUrl && env().foodVisionKey);
  const { foods } = searchFoods(req.app.get('db'), req.userId, '', null);
  const samples = foods.slice(0, 3).map((food) => ({
    ...food,
    confidence: null,
    demo: true,
  }));
  res.json({
    demo: true,
    providerConnected: configured,
    message: configured
      ? 'A vision provider is configured, but this build still returns the labelled demo samples until that provider’s response format is mapped.'
      : 'Demo scan only. The photo was not analyzed by a food-recognition model. Pick a sample or edit the values before saving.',
    results: samples,
  });
}

module.exports = {
  reference, profile, updateProfile, settings, goals, postGoal, putGoal,
  meals, foods, postMealLog, mealLogs, removeMealLog,
  workouts, workout, postWorkoutLog, workoutLogs,
  progressSummary, postWeight, weights, postSteps,
  subscription, demoCheckout, dashboard, coachHistory, coachChat, scanDemo,
};
