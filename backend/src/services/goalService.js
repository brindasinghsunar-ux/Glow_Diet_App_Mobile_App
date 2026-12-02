const { get, run } = require('../db/database');
const { HttpError } = require('../utils/http');
const { nowIso } = require('../utils/dates');
const { assessGoal } = require('./safety');
const { loadProfile, presentGoal, markOnboardingComplete } = require('./profileService');

function buildInput(db, userId, body) {
  const bundle = loadProfile(db, userId);
  const profile = bundle.profile;
  return {
    goalType: body.goalType || bundle.goal?.goal_type,
    age: body.age ?? profile.age,
    gender: body.gender ?? profile.gender,
    heightCm: body.heightCm ?? profile.height_cm,
    currentWeightKg: body.currentWeightKg ?? profile.current_weight_kg,
    targetWeightKg: body.targetWeightKg ?? profile.target_weight_kg,
    timelineWeeks: body.timelineWeeks,
    activityLevel: body.activityLevel ?? profile.activity_level ?? 'light',
    healthConditions: body.healthConditions ?? profile.health_conditions,
    clinicalRestriction:
      body.clinicalRestriction === undefined ? Boolean(profile.clinical_restriction) : Boolean(body.clinicalRestriction),
    acceptSafer: Boolean(body.acceptSafer),
  };
}

function safetyPayload(result) {
  return {
    status: result.status,
    title: result.title,
    message: result.message,
    learnMore: result.learnMore || null,
    canAcceptSafer: Boolean(result.canAcceptSafer),
    requestedRateKgPerMonth: result.requestedRateKgPerMonth ?? null,
    saferRateKgPerMonth: result.saferRateKgPerMonth ?? null,
    saferTimelineWeeks: result.saferTimelineWeeks ?? null,
    saferTargetWeightKg: result.saferTargetWeightKg ?? null,
    minimumWeightKg: result.minimumWeightKg ?? null,
  };
}

function createGoal(db, userId, body, existingId = null) {
  const input = buildInput(db, userId, body);
  const result = assessGoal(input);
  result.goalType = input.goalType;
  if (!result.ok) {
    throw new HttpError(result.httpStatus || 422, result.message, { safety: safetyPayload(result) });
  }
  if (result.needsReview) {
    return { needsReview: true, goal: null, safety: safetyPayload(result) };
  }
  return {
    needsReview: false,
    goal: persistGoal(db, userId, result, existingId),
    safety: safetyPayload(result),
  };
}

function updateGoal(db, userId, goalId, body) {
  const existing = get(db, 'SELECT id FROM goals WHERE id = ? AND user_id = ?', [goalId, userId]);
  if (!existing) throw new HttpError(404, 'Goal not found.');
  return createGoal(db, userId, body, goalId);
}

function persistGoal(db, userId, result, existingId) {
  const stamp = nowIso();
  run(
    db,
    `UPDATE health_profiles
     SET current_weight_kg = ?, target_weight_kg = ?, updated_at = ?
     WHERE user_id = ?`,
    [result.currentWeightKg, result.targetWeightKg, stamp, userId]
  );
  const values = [
    result.goalType,
    result.currentWeightKg,
    result.targetWeightKg,
    result.timelineWeeks,
    result.requestedTimelineWeeks,
    result.requestedTargetWeightKg,
    result.changeKg,
    result.rateKgPerMonth,
    result.status,
    result.message,
    result.acceptedSaferGoal ? 1 : 0,
    result.calorieTarget,
    result.proteinTargetG,
    result.carbTargetG,
    result.fiberTargetG,
    result.fatTargetG,
    result.stepTarget,
    result.estimateNote,
    stamp,
  ];
  let id = existingId;
  if (existingId) {
    run(
      db,
      `UPDATE goals SET
        goal_type = ?, current_weight_kg = ?, target_weight_kg = ?, timeline_weeks = ?,
        requested_timeline_weeks = ?, requested_target_weight_kg = ?, change_kg = ?, rate_kg_per_month = ?,
        safety_status = ?, safety_message = ?, accepted_safer_goal = ?, calorie_target = ?, protein_target_g = ?,
        carb_target_g = ?, fiber_target_g = ?, fat_target_g = ?, step_target = ?, estimate_note = ?, updated_at = ?
       WHERE id = ? AND user_id = ?`,
      [...values, existingId, userId]
    );
  } else {
    const inserted = run(
      db,
      `INSERT INTO goals (
        user_id, goal_type, current_weight_kg, target_weight_kg, timeline_weeks,
        requested_timeline_weeks, requested_target_weight_kg, change_kg, rate_kg_per_month,
        safety_status, safety_message, accepted_safer_goal, calorie_target, protein_target_g,
        carb_target_g, fiber_target_g, fat_target_g, step_target, estimate_note, created_at, updated_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [userId, ...values, stamp]
    );
    id = inserted.id;
  }
  markOnboardingComplete(db, userId);
  return presentGoal(get(db, 'SELECT * FROM goals WHERE id = ? AND user_id = ?', [id, userId]));
}

function latestGoal(db, userId) {
  const { presentGoal: present } = require('./profileService');
  const goal = get(db, 'SELECT * FROM goals WHERE user_id = ? ORDER BY id DESC LIMIT 1', [userId]);
  return present(goal);
}

module.exports = { createGoal, updateGoal, latestGoal, safetyPayload };
