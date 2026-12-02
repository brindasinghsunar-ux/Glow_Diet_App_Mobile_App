const { all, get, run } = require('../db/database');
const { HttpError } = require('../utils/http');
const { nowIso, isoDate } = require('../utils/dates');
const { loadProfile } = require('./profileService');
const { touchHabit } = require('./nutritionService');

const NOTICE =
  'Injury filters are conservative software rules, not medical clearance. If nothing suitable is left, Glow Diet shows a warning instead of inventing an exercise.';

function injuryCodes(db, userId) {
  const bundle = loadProfile(db, userId);
  return {
    codes: bundle.injuries.map((item) => item.code).filter((code) => code !== 'other'),
    other: bundle.profile?.other_injuries || '',
    goalType: bundle.goal?.goal_type || 'wellness',
  };
}

function hits(contraindications, codes) {
  const blocked = String(contraindications || '')
    .split(',')
    .map((item) => item.trim())
    .filter(Boolean);
  return blocked.some((code) => codes.includes(code));
}

function shapeExercise(row, codes) {
  const blocked = hits(row.contraindications, codes);
  if (!blocked) {
    return {
      id: row.id,
      name: row.name,
      instructions: row.instructions,
      durationSec: row.duration_sec,
      restSec: row.rest_sec,
      substituted: false,
    };
  }
  if (row.alternative_name && !hits(row.alternative_contraindications, codes)) {
    return {
      id: row.id,
      name: row.alternative_name,
      instructions: row.alternative_instructions,
      durationSec: row.duration_sec,
      restSec: row.rest_sec,
      substituted: true,
      replaced: row.name,
    };
  }
  return null;
}

function presentWorkout(db, workout, codes) {
  const exercises = all(
    db,
    'SELECT * FROM workout_exercises WHERE workout_id = ? ORDER BY sort_order',
    [workout.id]
  )
    .map((row) => shapeExercise(row, codes))
    .filter(Boolean);
  const available = exercises.length >= 2;
  return {
    id: workout.id,
    name: workout.name,
    category: workout.category,
    durationMin: workout.duration_min,
    difficulty: workout.difficulty,
    description: workout.description,
    imageKey: workout.image_key,
    available,
    warning: available
      ? null
      : 'We could not confirm a safe version of this workout for the injuries on your profile. A short walk or rest may be more appropriate. This is not medical clearance.',
    safetyNote: workout.safety_note || NOTICE,
    otherInjuryNote: null,
    exercises: available ? exercises : [],
  };
}

function listWorkouts(db, userId, category) {
  const context = injuryCodes(db, userId);
  const params = [];
  let sql = 'SELECT * FROM workouts';
  if (category) {
    sql += ' WHERE category = ?';
    params.push(category);
  }
  sql += ' ORDER BY id';
  const workouts = all(db, sql, params).map((row) => presentWorkout(db, row, context.codes));
  return {
    workouts,
    injuries: context.codes,
    otherInjuries: context.other,
    notice: context.other
      ? `${NOTICE} You also wrote "${context.other}". The catalog cannot automatically judge that restriction, so skip anything that aggravates it.`
      : NOTICE,
  };
}

function getWorkout(db, userId, id) {
  const workout = get(db, 'SELECT * FROM workouts WHERE id = ?', [id]);
  if (!workout) throw new HttpError(404, 'Workout not found.');
  const context = injuryCodes(db, userId);
  const presented = presentWorkout(db, workout, context.codes);
  presented.otherInjuryNote = context.other
    ? `Your other restriction (“${context.other}”) is not automatically filtered. Skip anything that does not feel right.`
    : null;
  return presented;
}

function recommendWorkout(db, userId) {
  const context = injuryCodes(db, userId);
  const preferred = {
    weight_loss: ['fat_loss', 'quick', 'full_body'],
    muscle_gain: ['full_body', 'lower_body', 'upper_body'],
    maintenance: ['full_body', 'mobility', 'quick'],
    wellness: ['mobility', 'quick', 'full_body'],
  }[context.goalType] || ['mobility', 'quick'];
  const workouts = all(db, 'SELECT * FROM workouts ORDER BY id').map((row) => presentWorkout(db, row, context.codes));
  const available = workouts.filter((item) => item.available);
  const match = preferred
    .map((category) => available.find((item) => item.category === category))
    .find(Boolean);
  return match || available[0] || null;
}

function logWorkout(db, userId, body) {
  const workout = getWorkout(db, userId, Number(body.workoutId));
  if (!workout.available) {
    throw new HttpError(422, workout.warning);
  }
  const duration = Number(body.durationMin || workout.durationMin);
  if (!Number.isFinite(duration) || duration < 1 || duration > 180) {
    throw new HttpError(400, 'Enter a duration between 1 and 180 minutes.');
  }
  const notes = String(body.notes || '').slice(0, 300);
  const completed = nowIso();
  const inserted = run(
    db,
    `INSERT INTO workout_logs (user_id, workout_id, duration_min, notes, completed_at)
     VALUES (?, ?, ?, ?, ?)`,
    [userId, workout.id, duration, notes, completed]
  );
  touchHabit(db, userId, isoDate(), 'workout_done');
  return get(db, 'SELECT id, workout_id, duration_min, notes, completed_at FROM workout_logs WHERE id = ? AND user_id = ?', [
    inserted.id,
    userId,
  ]);
}

function listWorkoutLogs(db, userId) {
  const rows = all(
    db,
    `SELECT l.id, l.workout_id AS workoutId, w.name, w.category, l.duration_min AS durationMin,
            l.notes, l.completed_at AS completedAt
     FROM workout_logs l
     JOIN workouts w ON w.id = l.workout_id
     WHERE l.user_id = ?
     ORDER BY l.completed_at DESC
     LIMIT 60`,
    [userId]
  );
  return { logs: rows };
}

module.exports = { listWorkouts, getWorkout, recommendWorkout, logWorkout, listWorkoutLogs };
