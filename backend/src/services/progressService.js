const { all, get, run } = require('../db/database');
const { HttpError } = require('../utils/http');
const { nowIso, assertLogDate } = require('../utils/dates');
const { touchHabit, nutritionHistory } = require('./nutritionService');
const { listWorkoutLogs } = require('./workoutService');
const { streak } = require('./dashboardService');
const { loadProfile, presentGoal } = require('./profileService');

function progress(db, userId) {
  const bundle = loadProfile(db, userId);
  const weights = listWeights(db, userId).logs;
  const steps = all(
    db,
    `SELECT logged_on AS loggedOn, steps, calories_estimate AS caloriesEstimate
     FROM step_logs WHERE user_id = ? ORDER BY logged_on ASC LIMIT 30`,
    [userId]
  );
  const latest = weights.length ? weights[weights.length - 1].weightKg : bundle.profile?.current_weight_kg;
  const goal = presentGoal(bundle.goal);
  let goalPercent = null;
  if (goal && goal.targetWeightKg != null && goal.currentWeightKg != null && latest != null) {
    const span = goal.targetWeightKg - goal.currentWeightKg;
    if (Math.abs(span) < 0.1) goalPercent = 100;
    else {
      const moved = latest - goal.currentWeightKg;
      goalPercent = Math.max(0, Math.min(100, Math.round((moved / span) * 100)));
    }
  }
  return {
    weightLogs: weights,
    latestWeightKg: latest,
    goal,
    goalPercent,
    steps,
    nutrition: nutritionHistory(db, userId, 14),
    workouts: listWorkoutLogs(db, userId).logs,
    streak: streak(db, userId),
  };
}

function addWeight(db, userId, body) {
  const weight = Number(body.weightKg);
  if (!Number.isFinite(weight) || weight < 30 || weight > 300) {
    throw new HttpError(400, 'Enter a weight between 30 and 300 kg.');
  }
  const loggedOn = assertLogDate(body.loggedOn);
  const stamp = nowIso();
  run(
    db,
    `INSERT INTO weight_logs (user_id, weight_kg, logged_on, created_at)
     VALUES (?, ?, ?, ?)
     ON CONFLICT(user_id, logged_on) DO UPDATE SET weight_kg = excluded.weight_kg, created_at = excluded.created_at`,
    [userId, Math.round(weight * 10) / 10, loggedOn, stamp]
  );
  run(db, 'UPDATE health_profiles SET current_weight_kg = ?, updated_at = ? WHERE user_id = ?', [
    Math.round(weight * 10) / 10,
    stamp,
    userId,
  ]);
  return listWeights(db, userId);
}

function listWeights(db, userId) {
  const logs = all(
    db,
    `SELECT id, weight_kg AS weightKg, logged_on AS loggedOn, created_at AS createdAt
     FROM weight_logs WHERE user_id = ? ORDER BY logged_on ASC`,
    [userId]
  );
  return { logs };
}

function addSteps(db, userId, body) {
  const steps = Number(body.steps);
  if (!Number.isInteger(steps) || steps < 0 || steps > 100000) {
    throw new HttpError(400, 'Enter a step count between 0 and 100000.');
  }
  const loggedOn = assertLogDate(body.loggedOn);
  const estimate = Math.round(steps * 0.04);
  run(
    db,
    `INSERT INTO step_logs (user_id, steps, calories_estimate, logged_on, created_at)
     VALUES (?, ?, ?, ?, ?)
     ON CONFLICT(user_id, logged_on) DO UPDATE SET
       steps = excluded.steps,
       calories_estimate = excluded.calories_estimate,
       created_at = excluded.created_at`,
    [userId, steps, estimate, loggedOn, nowIso()]
  );
  if (steps > 0) touchHabit(db, userId, loggedOn, 'steps_done');
  const row = get(
    db,
    `SELECT logged_on AS loggedOn, steps, calories_estimate AS caloriesEstimate
     FROM step_logs WHERE user_id = ? AND logged_on = ?`,
    [userId, loggedOn]
  );
  return { ...row, estimateLabel: 'Rough estimate from steps, not a measured burn.' };
}

module.exports = { progress, addWeight, listWeights, addSteps };
