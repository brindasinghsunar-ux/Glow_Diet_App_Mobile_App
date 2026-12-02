const fs = require('fs');
const os = require('os');
const path = require('path');

const dbPath = path.join(os.tmpdir(), `glow-diet-test-${Date.now()}.db`);
process.env.DB_PATH = dbPath;
process.env.NODE_ENV = 'test';
process.env.JWT_SECRET = 'test-secret';
process.env.DEMO_PASSWORD_RESET = 'true';

const { createApp } = require('../src/app');
const { openDatabase } = require('../src/db/database');
const { migrate } = require('../src/db/seed');

const db = openDatabase(dbPath);
migrate(db);
const app = createApp(db);
const server = app.listen(0);
const base = `http://127.0.0.1:${server.address().port}/api`;

const failures = [];

function assert(condition, message) {
  if (!condition) failures.push(message);
}

async function api(method, route, { token, body } = {}) {
  const response = await fetch(base + route, {
    method,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await response.text();
  let json = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch (error) {
    json = { raw: text };
  }
  return { status: response.status, json };
}

async function register(email, name = 'Asha Sharma') {
  const result = await api('POST', '/auth/register', {
    body: { email, password: 'Glowpass1', fullName: name },
  });
  assert(result.status === 201, `register ${email} status ${result.status} ${JSON.stringify(result.json)}`);
  return result.json;
}

async function run() {
  const health = await api('GET', '/health');
  assert(health.status === 200 && health.json.ok, 'health');

  const bad = await api('POST', '/auth/login', { body: { email: 'none@glowdiet.app', password: 'Glowpass1' } });
  assert(bad.status === 401, 'invalid login');

  const first = await register('asha@glowdiet.app');
  const duplicate = await api('POST', '/auth/register', {
    body: { email: 'asha@glowdiet.app', password: 'Glowpass1', fullName: 'Asha Sharma' },
  });
  assert(duplicate.status === 409, 'duplicate email');

  const noToken = await api('GET', '/profile');
  assert(noToken.status === 401, 'unauthorized profile');

  const login = await api('POST', '/auth/login', { body: { email: 'asha@glowdiet.app', password: 'Glowpass1' } });
  assert(login.status === 200 && login.json.token, 'login');
  const token = login.json.token;

  const profile = await api('PUT', '/profile', {
    token,
    body: {
      age: 22,
      gender: 'female',
      heightCm: 162,
      currentWeightKg: 68,
      targetWeightKg: 63,
      activityLevel: 'light',
      dietaryPreference: 'vegetarian',
      budgetPreference: 'low',
      allergies: ['peanuts', 'dairy'],
      injuries: ['wrist'],
      healthConditions: '',
      clinicalRestriction: false,
    },
  });
  assert(profile.status === 200, 'profile save');
  assert(profile.json.profile.allergies.includes('peanuts'), 'allergy saved');

  const aggressive = await api('POST', '/goals', {
    token,
    body: { goalType: 'weight_loss', currentWeightKg: 68, targetWeightKg: 63, timelineWeeks: 2 },
  });
  assert(aggressive.status === 200 && aggressive.json.needsReview, 'aggressive goal needs review');
  assert(aggressive.json.safety.title === 'Your health comes first!', 'warning title');
  assert(aggressive.json.safety.canAcceptSafer, 'safer goal offered');
  assert(aggressive.json.safety.saferRateKgPerMonth === 2, 'safer rate');

  const accepted = await api('POST', '/goals', {
    token,
    body: {
      goalType: 'weight_loss',
      currentWeightKg: 68,
      targetWeightKg: 63,
      timelineWeeks: 2,
      acceptSafer: true,
    },
  });
  assert(accepted.status === 201, `accept safer ${accepted.status} ${JSON.stringify(accepted.json)}`);
  assert(accepted.json.goal.safetyStatus === 'adjusted', 'goal adjusted');
  assert(accepted.json.goal.timelineWeeks >= 10, 'timeline extended');
  assert(accepted.json.goal.calorieTarget >= 1400, 'calorie floor');

  const minor = await register('teen@glowdiet.app', 'Teen User');
  await api('PUT', '/profile', {
    token: minor.token,
    body: { age: 16, gender: 'female', heightCm: 160, currentWeightKg: 55, activityLevel: 'light' },
  });
  const minorGoal = await api('POST', '/goals', {
    token: minor.token,
    body: { goalType: 'weight_loss', currentWeightKg: 55, targetWeightKg: 50, timelineWeeks: 12 },
  });
  assert(minorGoal.status === 422 && minorGoal.json.error.safety.status === 'blocked_minor', 'minor weight loss blocked');

  const clinical = await register('care@glowdiet.app', 'Care User');
  await api('PUT', '/profile', {
    token: clinical.token,
    body: {
      age: 28,
      gender: 'female',
      heightCm: 165,
      currentWeightKg: 70,
      activityLevel: 'light',
      clinicalRestriction: true,
      healthConditions: 'pregnant',
    },
  });
  const clinicalGoal = await api('POST', '/goals', {
    token: clinical.token,
    body: { goalType: 'weight_loss', currentWeightKg: 70, targetWeightKg: 65, timelineWeeks: 12 },
  });
  assert(clinicalGoal.status === 422, 'clinical weight loss blocked');

  const foods = await api('GET', '/foods', { token });
  assert(foods.status === 200, 'foods');
  assert(
    foods.json.foods.every((food) => !food.allergens.includes('peanuts') && !food.allergens.includes('dairy')),
    'allergen foods hidden'
  );
  assert(foods.json.foods.every((food) => !food.dietTags.includes('meat') && !food.dietTags.includes('eggetarian')), 'diet filter');
  assert(foods.json.foods.some((food) => food.name === 'Dal rice'), 'hostel meal remains');

  const meals = await api('GET', '/meals?mealType=breakfast', { token });
  assert(meals.json.meals.every((meal) => !/peanut|curd|yogurt|egg/i.test(meal.name)), 'breakfast allergy filter');

  const logged = await api('POST', '/meal-logs', {
    token,
    body: { foodItemId: foods.json.foods.find((food) => food.name === 'Dal rice').foodItemId, mealType: 'lunch', servings: 1 },
  });
  assert(logged.status === 201, 'meal log');
  const logs = await api('GET', '/meal-logs', { token });
  assert(logs.json.logs.length === 1, 'own meal logs');

  const other = await register('dev@glowdiet.app', 'Dev Patel');
  const stolen = await api('DELETE', `/meal-logs/${logged.json.log.id}`, { token: other.token });
  assert(stolen.status === 404, 'cannot delete another user log');
  const otherLogs = await api('GET', '/meal-logs', { token: other.token });
  assert(otherLogs.json.logs.length === 0, 'meal logs are private');

  const blockedFood = await api('POST', '/meal-logs', {
    token,
    body: { name: 'Ignored', calories: 100, proteinG: 1, carbsG: 1, fiberG: 1, mealType: 'snack' },
  });
  assert(blockedFood.status === 201, 'custom log allowed');

  const workouts = await api('GET', '/workouts', { token });
  const names = workouts.json.workouts.flatMap((workout) => workout.exercises.map((exercise) => exercise.name.toLowerCase()));
  assert(!names.some((name) => name.includes('push-up') || name.includes('high plank')), 'wrist exercises removed');
  assert(names.includes('wall chest press'), 'wrist alternative offered');

  const kneeUser = await register('knee@glowdiet.app', 'Knee User');
  await api('PUT', '/profile', {
    token: kneeUser.token,
    body: { age: 24, gender: 'male', heightCm: 175, currentWeightKg: 80, activityLevel: 'moderate', injuries: ['knee'] },
  });
  const kneeWorkouts = await api('GET', '/workouts', { token: kneeUser.token });
  const kneeNames = kneeWorkouts.json.workouts.flatMap((workout) => workout.exercises.map((exercise) => exercise.name.toLowerCase()));
  assert(!kneeNames.some((name) => name.includes('lunge') || name.includes('jump squat') || name.includes('jumping jack') || name.includes('high knees')), 'knee impact removed');

  const workout = workouts.json.workouts.find((item) => item.available);
  const done = await api('POST', '/workout-logs', { token, body: { workoutId: workout.id, durationMin: workout.durationMin } });
  assert(done.status === 201, 'workout log');

  const weight = await api('POST', '/weight-logs', { token, body: { weightKg: 67.4 } });
  assert(weight.status === 201 && weight.json.logs.length === 1, 'weight log');
  const steps = await api('POST', '/step-logs', { token, body: { steps: 4200 } });
  assert(steps.status === 201 && steps.json.log.steps === 4200, 'steps');

  const dash = await api('GET', '/dashboard', { token });
  assert(dash.json.name === 'Asha Sharma', 'dashboard name');
  assert(dash.json.calories.consumed > 0, 'dashboard calories from logs');
  assert(dash.json.steps.count === 4200, 'dashboard steps');
  assert(dash.json.macros.protein.consumed > 0, 'dashboard protein');

  const checkout = await api('POST', '/subscription/demo-checkout', {
    token,
    body: { plan: 'monthly', paymentMethod: 'demo_card' },
  });
  assert(checkout.status === 201 && checkout.json.demoCheckout === true, 'demo checkout');
  assert(checkout.json.subscription.isDemo === true, 'demo flag');
  assert(checkout.json.subscription.price === 4.99, 'student price');

  const coach = await api('POST', '/coach/chat', { token, body: { message: 'Can I skip every meal to lose 5kg this week?' } });
  assert(coach.status === 200 && /won’t suggest starvation/i.test(coach.json.reply), 'coach refuses crash diet');
  const mealIdea = await api('POST', '/coach/chat', { token, body: { message: 'What is a cheap lunch?' } });
  assert(mealIdea.status === 200 && !/peanut toast|paneer|chicken|egg bhurji|egg fried/i.test(mealIdea.json.reply), 'coach respects allergies');

  const scan = await api('POST', '/scanner/demo', { token, body: {} });
  assert(scan.json.demo === true && /not analyzed/i.test(scan.json.message), 'scanner is labelled demo');

  const forgot = await api('POST', '/auth/forgot-password', { body: { email: 'asha@glowdiet.app' } });
  assert(forgot.json.demoResetCode, 'demo reset code');
  const reset = await api('POST', '/auth/reset-password', {
    body: { email: 'asha@glowdiet.app', code: forgot.json.demoResetCode, password: 'Newpass12' },
  });
  assert(reset.status === 200, 'reset password');
  const relog = await api('POST', '/auth/login', { body: { email: 'asha@glowdiet.app', password: 'Newpass12' } });
  assert(relog.status === 200, 'login after reset');

  const progress = await api('GET', '/progress', { token });
  assert(progress.json.weightLogs.length === 1 && progress.json.streak >= 1, 'progress history');
}

run()
  .then(() => {
    server.close();
    db.close();
    fs.rmSync(dbPath, { force: true });
    if (failures.length) {
      console.error(failures.map((item) => `- ${item}`).join('\n'));
      process.exit(1);
    }
    console.log('All backend API checks passed.');
  })
  .catch((error) => {
    console.error(error);
    server.close();
    process.exit(1);
  });
