const { all, run } = require('../db/database');
const { nowIso } = require('../utils/dates');
const { env } = require('../config/env');
const { loadProfile } = require('./profileService');
const { recommendMeals } = require('./nutritionService');
const { recommendWorkout } = require('./workoutService');

const LIMITATION =
  'I am a wellness guide inside Glow Diet, not a clinician. I can’t diagnose conditions, prescribe treatment, or tell you that a plan is medically safe.';

function listMessages(db, userId) {
  const messages = all(
    db,
    `SELECT id, role, content, source, created_at AS createdAt
     FROM coach_messages WHERE user_id = ? ORDER BY id ASC LIMIT 80`,
    [userId]
  );
  return {
    messages,
    mode: env().coachApiUrl && env().coachApiKey ? 'provider-ready' : 'rules',
    limitation: LIMITATION,
  };
}

function chat(db, userId, message) {
  const text = String(message || '').trim();
  if (text.length < 2) {
    const { HttpError } = require('../utils/http');
    throw new HttpError(400, 'Ask a question to start.');
  }
  if (text.length > 1000) {
    const { HttpError } = require('../utils/http');
    throw new HttpError(400, 'Please keep the message under 1000 characters.');
  }
  const reply = ruleReply(db, userId, text);
  const stamp = nowIso();
  run(db, 'INSERT INTO coach_messages (user_id, role, content, source, created_at) VALUES (?, ?, ?, ?, ?)', [
    userId, 'user', text, 'user', stamp,
  ]);
  const saved = run(
    db,
    'INSERT INTO coach_messages (user_id, role, content, source, created_at) VALUES (?, ?, ?, ?, ?)',
    [userId, 'coach', reply, 'rules', stamp]
  );
  return {
    id: saved.id,
    reply,
    source: 'rules',
    limitation: LIMITATION,
    mode: 'rules',
  };
}

function ruleReply(db, userId, message) {
  const bundle = loadProfile(db, userId);
  const name = bundle.user.full_name.split(' ')[0];
  const allergies = bundle.allergies.map((item) => item.name).filter((item) => item !== 'Other');
  const otherAllergy = bundle.profile?.other_allergies;
  const allergyText = [...allergies, otherAllergy].filter(Boolean).join(', ');
  const injuries = bundle.injuries.map((item) => item.name).filter((item) => item !== 'Other');
  const goal = bundle.goal;
  const text = message.toLowerCase();

  if (/starv|crash|eat nothing|skip (all |every )?meals?|fast for|500 calor|800 calor|very low calor|stop eating/.test(text)) {
    return `${name}, I won’t suggest starvation, skipped meals, or a crash diet. ${LIMITATION} A steadier approach is regular meals, enough protein, and a pace you can keep. If food feels out of control, a doctor or registered dietitian is the right next step.`;
  }
  if (/diagnos|do i have|prescription|medicine|medication|supplement dose|should i take/.test(text)) {
    return `${LIMITATION} I can explain general habits, like building a balanced plate or how this app filters workouts, but I can’t tell you what condition you have or what treatment to use.`;
  }

  const allergyLine = allergyText ? ` I’ll keep ${allergyText} out of suggestions.` : '';
  const injuryLine = injuries.length
    ? ` Your saved injury notes (${injuries.join(', ')}) are used to hide higher-risk exercises. That filter is not medical clearance.`
    : '';

  if (/breakfast|lunch|dinner|snack|meal|eat|recipe|hostel|cheap|budget/.test(text)) {
    const mealType = /breakfast/.test(text) ? 'breakfast' : /dinner/.test(text) ? 'dinner' : /snack/.test(text) ? 'snack' : 'lunch';
    const { meals } = recommendMeals(db, userId, mealType);
    const pick = meals[0];
    if (!pick) {
      return `${name}, I couldn’t find a catalog meal that fits the allergies and diet on your profile. You can log a meal you already know is safe.${allergyLine}`;
    }
    return `${name}, one ${mealType} that fits your profile is ${pick.name} (about ${pick.calories} kcal, ${pick.proteinG} g protein, ${pick.carbsG} g carbs, ${pick.fiberG} g fiber). ${pick.description}${allergyLine} This is a suggestion from the local food list, not a prescription.`;
  }

  if (/protein|carb|macro|fiber|calorie/.test(text)) {
    if (!goal || goal.calorie_target == null) {
      return `${name}, this account does not have a calorie target on purpose, so I won’t invent one. You can still see the protein, carbohydrate, and fiber in foods you log. ${LIMITATION}`;
    }
    return `${name}, your current plan estimates about ${goal.calorie_target} kcal, ${goal.protein_target_g} g protein, ${goal.carb_target_g} g carbohydrates, and ${goal.fiber_target_g} g fiber. Protein helps meals feel satisfying, carbohydrates fuel daily activity, and fiber comes from pulses, vegetables, and fruit. ${goal.estimate_note}${allergyLine}`;
  }

  if (/workout|exercise|injury|wrist|knee|back|shoulder|ankle|sore/.test(text)) {
    const workout = recommendWorkout(db, userId);
    if (!workout) {
      return `${name}, I don’t have a routine that stays inside the injury filters on your profile. That is a reason to pause, not to push through pain. A clinician or physiotherapist can clear activity.${injuryLine}`;
    }
    const moves = workout.exercises.map((item) => item.name).join(', ');
    return `${name}, a cautious option today is ${workout.name} (${workout.durationMin} min, ${workout.difficulty}). It includes: ${moves}. ${workout.safetyNote}${injuryLine}`;
  }

  if (/motivat|habit|streak|tired|busy|stress/.test(text)) {
    return `${name}, you do not need a perfect day. One logged meal, a short walk, or an early night still counts. Small repeats are what build a streak. ${LIMITATION}`;
  }

  if (/weight|lose|gain muscle|diet/.test(text)) {
    if (bundle.profile?.age != null && bundle.profile.age < 18) {
      return `${name}, I don’t set weight-loss targets for anyone under 18. Regular meals, sleep, and activity you enjoy are safer topics to focus on with a trusted adult and a health professional.`;
    }
    if (goal?.safety_message) {
      return `${name}, your saved plan says: ${goal.safety_message} ${LIMITATION}`;
    }
    return `${name}, choose a pace you could still follow next month. Glow Diet will warn you if a weight-loss timeline is faster than about 2.0–2.5 kg per month, and that range is not right for every adult. ${LIMITATION}`;
  }

  return `${name}, I can help with meal ideas, a plain explanation of your macros, a home workout that respects saved injuries, or a small habit for today.${allergyLine}${injuryLine} ${LIMITATION}`;
}

module.exports = { listMessages, chat };
