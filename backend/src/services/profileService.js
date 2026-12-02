const { all, get, run, transaction } = require('../db/database');
const { HttpError } = require('../utils/http');
const { nowIso } = require('../utils/dates');

function listCodes(db, table) {
  return all(db, `SELECT code, name FROM ${table} ORDER BY id`);
}

function loadProfile(db, userId) {
  const user = get(db, 'SELECT id, email, full_name, created_at FROM users WHERE id = ?', [userId]);
  if (!user) throw new HttpError(404, 'Account not found.');
  const profile = get(db, 'SELECT * FROM health_profiles WHERE user_id = ?', [userId]);
  const allergies = all(
    db,
    `SELECT a.code, a.name FROM allergies a
     JOIN user_allergies ua ON ua.allergy_id = a.id
     WHERE ua.user_id = ? ORDER BY a.id`,
    [userId]
  );
  const injuries = all(
    db,
    `SELECT i.code, i.name FROM injuries i
     JOIN user_injuries ui ON ui.injury_id = i.id
     WHERE ui.user_id = ? ORDER BY i.id`,
    [userId]
  );
  const settings = get(db, 'SELECT * FROM user_settings WHERE user_id = ?', [userId]);
  const subscription = get(db, 'SELECT * FROM subscriptions WHERE user_id = ?', [userId]);
  const goal = get(db, 'SELECT * FROM goals WHERE user_id = ? ORDER BY id DESC LIMIT 1', [userId]);
  return { user, profile, allergies, injuries, settings, subscription, goal };
}

function presentProfile(bundle) {
  const profile = bundle.profile;
  return {
    id: bundle.user.id,
    email: bundle.user.email,
    fullName: bundle.user.full_name,
    createdAt: bundle.user.created_at,
    age: profile?.age ?? null,
    gender: profile?.gender ?? null,
    heightCm: profile?.height_cm ?? null,
    currentWeightKg: profile?.current_weight_kg ?? null,
    targetWeightKg: profile?.target_weight_kg ?? null,
    activityLevel: profile?.activity_level ?? null,
    dietaryPreference: profile?.dietary_preference ?? 'no_preference',
    budgetPreference: profile?.budget_preference ?? 'flexible',
    healthConditions: profile?.health_conditions ?? '',
    otherAllergies: profile?.other_allergies ?? '',
    otherInjuries: profile?.other_injuries ?? '',
    clinicalRestriction: Boolean(profile?.clinical_restriction),
    onboardingComplete: Boolean(profile?.onboarding_complete),
    allergies: bundle.allergies.map((item) => item.code),
    allergyLabels: bundle.allergies,
    injuries: bundle.injuries.map((item) => item.code),
    injuryLabels: bundle.injuries,
    settings: bundle.settings
      ? {
          notifyMeals: Boolean(bundle.settings.notify_meals),
          notifyWorkouts: Boolean(bundle.settings.notify_workouts),
          notifyMotivation: Boolean(bundle.settings.notify_motivation),
          shareAnalytics: Boolean(bundle.settings.share_analytics),
        }
      : null,
    subscription: presentSubscription(bundle.subscription),
    goal: bundle.goal ? presentGoal(bundle.goal) : null,
  };
}

function presentGoal(goal) {
  if (!goal) return null;
  return {
    id: goal.id,
    goalType: goal.goal_type,
    currentWeightKg: goal.current_weight_kg,
    targetWeightKg: goal.target_weight_kg,
    timelineWeeks: goal.timeline_weeks,
    requestedTimelineWeeks: goal.requested_timeline_weeks,
    requestedTargetWeightKg: goal.requested_target_weight_kg,
    changeKg: goal.change_kg,
    rateKgPerMonth: goal.rate_kg_per_month,
    safetyStatus: goal.safety_status,
    safetyMessage: goal.safety_message,
    acceptedSaferGoal: Boolean(goal.accepted_safer_goal),
    calorieTarget: goal.calorie_target,
    proteinTargetG: goal.protein_target_g,
    carbTargetG: goal.carb_target_g,
    fiberTargetG: goal.fiber_target_g,
    fatTargetG: goal.fat_target_g,
    stepTarget: goal.step_target,
    estimateNote: goal.estimate_note,
    updatedAt: goal.updated_at,
  };
}

function presentSubscription(row) {
  if (!row) {
    return { active: false, plan: null, status: 'none', isDemo: true, price: null, expiresAt: null };
  }
  const active = row.status === 'active' && (!row.expires_at || row.expires_at >= new Date().toISOString());
  return {
    active,
    plan: row.plan,
    status: active ? 'active' : 'expired',
    isDemo: Boolean(row.is_demo),
    price: row.price,
    paymentMethod: row.payment_method,
    startedAt: row.started_at,
    expiresAt: row.expires_at,
  };
}

function saveProfile(db, userId, body) {
  const stamp = nowIso();
  const current = get(db, 'SELECT * FROM health_profiles WHERE user_id = ?', [userId]);
  if (!current) throw new HttpError(404, 'Profile not found.');

  if (body.fullName) {
    const name = String(body.fullName).trim();
    if (name.length < 2 || name.length > 80) {
      throw new HttpError(400, 'Enter a name between 2 and 80 characters.');
    }
    run(db, 'UPDATE users SET full_name = ?, updated_at = ? WHERE id = ?', [name, stamp, userId]);
  }

  const next = {
    age: pick(body, 'age', current.age),
    gender: pick(body, 'gender', current.gender),
    heightCm: pick(body, 'heightCm', current.height_cm),
    currentWeightKg: pick(body, 'currentWeightKg', current.current_weight_kg),
    targetWeightKg: pick(body, 'targetWeightKg', current.target_weight_kg),
    activityLevel: pick(body, 'activityLevel', current.activity_level),
    dietaryPreference: pick(body, 'dietaryPreference', current.dietary_preference),
    budgetPreference: pick(body, 'budgetPreference', current.budget_preference),
    healthConditions: pick(body, 'healthConditions', current.health_conditions),
    otherAllergies: pick(body, 'otherAllergies', current.other_allergies),
    otherInjuries: pick(body, 'otherInjuries', current.other_injuries),
    clinicalRestriction: body.clinicalRestriction === undefined ? current.clinical_restriction : body.clinicalRestriction ? 1 : 0,
  };

  validateProfileNumbers(next);

  const allergyCodes = Array.isArray(body.allergies) ? body.allergies.map(String) : null;
  const injuryCodes = Array.isArray(body.injuries) ? body.injuries.map(String) : null;

  transaction(db, () => {
    run(
      db,
      `UPDATE health_profiles SET
        age = ?, gender = ?, height_cm = ?, current_weight_kg = ?, target_weight_kg = ?,
        activity_level = ?, dietary_preference = ?, budget_preference = ?, health_conditions = ?,
        other_allergies = ?, other_injuries = ?, clinical_restriction = ?, updated_at = ?
       WHERE user_id = ?`,
      [
        next.age, next.gender, next.heightCm, next.currentWeightKg, next.targetWeightKg,
        next.activityLevel, next.dietaryPreference, next.budgetPreference, next.healthConditions || '',
        next.otherAllergies || '', next.otherInjuries || '', next.clinicalRestriction, stamp, userId,
      ]
    );
    if (allergyCodes) replaceLinks(db, userId, 'user_allergies', 'allergy_id', 'allergies', allergyCodes);
    if (injuryCodes) replaceLinks(db, userId, 'user_injuries', 'injury_id', 'injuries', injuryCodes);
  });

  return presentProfile(loadProfile(db, userId));
}

function pick(body, key, fallback) {
  return body[key] === undefined ? fallback : body[key];
}

function validateProfileNumbers(next) {
  if (next.age != null && (Number(next.age) < 13 || Number(next.age) > 100)) {
    throw new HttpError(400, 'Enter an age between 13 and 100.');
  }
  if (next.heightCm != null && (Number(next.heightCm) < 120 || Number(next.heightCm) > 230)) {
    throw new HttpError(400, 'Enter a height between 120 and 230 cm.');
  }
  for (const key of ['currentWeightKg', 'targetWeightKg']) {
    if (next[key] != null && (Number(next[key]) < 30 || Number(next[key]) > 300)) {
      throw new HttpError(400, 'Enter a weight between 30 and 300 kg.');
    }
  }
  const diets = ['no_preference', 'vegetarian', 'vegan', 'eggetarian', 'pescatarian'];
  if (next.dietaryPreference && !diets.includes(next.dietaryPreference)) {
    throw new HttpError(400, 'Choose a dietary preference from the list.');
  }
  const activities = ['sedentary', 'light', 'moderate', 'active', 'very_active'];
  if (next.activityLevel && !activities.includes(next.activityLevel)) {
    throw new HttpError(400, 'Choose an activity level from the list.');
  }
}

function replaceLinks(db, userId, joinTable, joinColumn, refTable, codes) {
  const unique = [...new Set(codes.filter(Boolean))];
  run(db, `DELETE FROM ${joinTable} WHERE user_id = ?`, [userId]);
  for (const code of unique) {
    const row = get(db, `SELECT id FROM ${refTable} WHERE code = ?`, [code]);
    if (!row) throw new HttpError(400, `Unknown selection: ${code}.`);
    run(db, `INSERT INTO ${joinTable} (user_id, ${joinColumn}) VALUES (?, ?)`, [userId, row.id]);
  }
}

function updateSettings(db, userId, body) {
  const current = get(db, 'SELECT * FROM user_settings WHERE user_id = ?', [userId]);
  const stamp = nowIso();
  const next = {
    notifyMeals: flag(body.notifyMeals, current.notify_meals),
    notifyWorkouts: flag(body.notifyWorkouts, current.notify_workouts),
    notifyMotivation: flag(body.notifyMotivation, current.notify_motivation),
    shareAnalytics: flag(body.shareAnalytics, current.share_analytics),
  };
  run(
    db,
    `UPDATE user_settings SET notify_meals = ?, notify_workouts = ?, notify_motivation = ?, share_analytics = ?, updated_at = ?
     WHERE user_id = ?`,
    [next.notifyMeals, next.notifyWorkouts, next.notifyMotivation, next.shareAnalytics, stamp, userId]
  );
  return {
    notifyMeals: Boolean(next.notifyMeals),
    notifyWorkouts: Boolean(next.notifyWorkouts),
    notifyMotivation: Boolean(next.notifyMotivation),
    shareAnalytics: Boolean(next.shareAnalytics),
  };
}

function flag(value, fallback) {
  if (value === undefined) return fallback;
  return value ? 1 : 0;
}

function markOnboardingComplete(db, userId) {
  run(db, 'UPDATE health_profiles SET onboarding_complete = 1, updated_at = ? WHERE user_id = ?', [nowIso(), userId]);
}

module.exports = {
  listCodes,
  loadProfile,
  presentProfile,
  presentGoal,
  presentSubscription,
  saveProfile,
  updateSettings,
  markOnboardingComplete,
};
