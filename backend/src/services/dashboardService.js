const { all, get } = require('../db/database');
const { isoDate } = require('../utils/dates');
const { loadProfile, presentGoal, presentSubscription } = require('./profileService');
const { listMealLogs } = require('./nutritionService');
const { recommendWorkout } = require('./workoutService');

const QUOTES = [
  'Nourish the day in front of you. Consistency is quieter than motivation, and it lasts longer.',
  'A balanced plate and a short walk can be enough. You do not have to earn your meals.',
  'Hostel kitchens and busy schedules still count. Simple food, repeated kindly, adds up.',
  'Strength is also sleep, protein, and stopping a workout that hurts.',
  'Progress is the next honest log, not a perfect week.',
  'Your pace can be gentle and still be serious.',
  'Care for the body you have today. Goals can wait while you eat lunch.',
];

function greeting(date = new Date()) {
  const hour = date.getHours();
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

function macro(consumed, target) {
  if (target == null) {
    return { consumed, target: null, remaining: null, percent: null };
  }
  const remaining = Math.max(0, Math.round((target - consumed) * 10) / 10);
  return {
    consumed,
    target,
    remaining,
    percent: target > 0 ? Math.min(100, Math.round((consumed / target) * 100)) : 0,
  };
}

function streak(db, userId) {
  const rows = all(
    db,
    `SELECT habit_date FROM habit_logs
     WHERE user_id = ? AND (meals_logged = 1 OR workout_done = 1 OR steps_done = 1)
     ORDER BY habit_date DESC`,
    [userId]
  );
  const days = new Set(rows.map((row) => row.habit_date));
  const cursor = new Date();
  if (!days.has(isoDate(cursor))) cursor.setDate(cursor.getDate() - 1);
  let count = 0;
  while (days.has(isoDate(cursor))) {
    count += 1;
    cursor.setDate(cursor.getDate() - 1);
  }
  return count;
}

function reminders(settings, snapshot) {
  if (!settings) return [];
  const items = [];
  if (settings.notify_meals && snapshot.calories.consumed === 0) {
    items.push({ id: 'meals', title: 'Log a meal', body: 'Add breakfast, lunch, dinner, or a snack when you eat it.' });
  }
  if (settings.notify_workouts && !snapshot.workoutDone) {
    items.push({ id: 'workout', title: 'Move a little', body: 'A short home session is enough. Skip anything that hurts.' });
  }
  if (settings.notify_motivation) {
    items.push({ id: 'motivation', title: 'Today’s note', body: snapshot.motivation });
  }
  return items;
}

function getDashboard(db, userId) {
  const bundle = loadProfile(db, userId);
  const goal = bundle.goal;
  const day = isoDate();
  const meals = listMealLogs(db, userId, day);
  const grouped = { breakfast: [], lunch: [], dinner: [], snack: [] };
  for (const log of meals.logs) {
    if (grouped[log.mealType]) grouped[log.mealType].push(log);
  }
  const stepsRow = get(db, 'SELECT steps, calories_estimate FROM step_logs WHERE user_id = ? AND logged_on = ?', [userId, day]);
  const steps = stepsRow ? stepsRow.steps : 0;
  const stepTarget = goal?.step_target || null;
  const quote = QUOTES[new Date().getDate() % QUOTES.length];
  const workoutDone = Boolean(
    get(db, 'SELECT id FROM workout_logs WHERE user_id = ? AND completed_at >= ?', [userId, `${day}T00:00:00.000Z`])
  );
  const targetsHidden = !goal || goal.calorie_target == null;
  const snapshot = {
    greeting: greeting(),
    name: bundle.user.full_name,
    date: day,
    steps: {
      count: steps,
      target: stepTarget,
      percent: stepTarget ? Math.min(100, Math.round((steps / stepTarget) * 100)) : null,
      caloriesEstimate: stepsRow?.calories_estimate ?? Math.round(steps * 0.04),
      estimateLabel: 'Rough estimate from steps, not a measured burn.',
    },
    calories: macro(meals.totals.calories, goal?.calorie_target ?? null),
    macros: {
      protein: macro(meals.totals.proteinG, goal?.protein_target_g ?? null),
      carbohydrates: macro(meals.totals.carbsG, goal?.carb_target_g ?? null),
      fiber: macro(meals.totals.fiberG, goal?.fiber_target_g ?? null),
    },
    meals: grouped,
    workout: recommendWorkout(db, userId),
    workoutDone,
    streak: streak(db, userId),
    motivation: quote,
    subscription: presentSubscription(bundle.subscription),
    goal: presentGoal(goal),
    targetsHidden,
    targetsNote: targetsHidden
      ? 'Calorie targets are hidden for this profile. You can still log food and see what you ate.'
      : goal?.estimate_note || null,
  };
  snapshot.reminders = reminders(bundle.settings, snapshot);
  return snapshot;
}

module.exports = { getDashboard, streak };
