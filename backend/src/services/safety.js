const LEARN_MORE =
  'A pace near 2.0–2.5 kg per month is a general planning range this app uses for many healthy adults. It is not a universally safe target. Age, starting weight, pregnancy, eating disorders, illness, and medication can make any weight goal inappropriate. Glow Diet does not diagnose, treat, or give medical advice.';

const BLOCK_PATTERN =
  /pregnan|eating disorder|anorexi|bulimi|disordered eating|binge|underweight|cancer|heart failure|kidney disease|renal failure/i;

const ACTIVITY = {
  sedentary: 1.2,
  light: 1.375,
  moderate: 1.55,
  active: 1.725,
  very_active: 1.9,
};

const STEP_TARGETS = {
  sedentary: 6000,
  light: 8000,
  moderate: 9000,
  active: 10000,
  very_active: 12000,
};

function round1(value) {
  return Math.round(value * 10) / 10;
}

function bmi(kg, cm) {
  const meters = Number(cm) / 100;
  if (!meters) return null;
  return kg / (meters * meters);
}

function restriction(profile) {
  const age = Number(profile.age);
  const conditions = profile.healthConditions || profile.health_conditions || '';
  const clinical = Boolean(profile.clinicalRestriction ?? profile.clinical_restriction);
  if (Number.isFinite(age) && age < 18) {
    return {
      code: 'minor',
      message:
        'Glow Diet does not set weight-loss or calorie targets for anyone under 18. Please involve a parent or guardian and a qualified health professional. You can still log meals, steps, and gentle activity.',
    };
  }
  if (clinical || BLOCK_PATTERN.test(conditions)) {
    return {
      code: 'clinical',
      message:
        'Because of the health information you shared, Glow Diet will not set a weight or calorie target. Please follow the clinician who knows your history. Food logging and injury-filtered movement lists stay available.',
    };
  }
  return null;
}

function emptyTargets(note) {
  return {
    calorieTarget: null,
    proteinTargetG: null,
    carbTargetG: null,
    fiberTargetG: null,
    fatTargetG: null,
    stepTarget: null,
    estimateNote: note,
  };
}

function buildTargets({ gender, age, heightCm, weightKg, activityLevel, goalType, weeklyRateKg }) {
  const floor = gender === 'male' ? 1700 : gender === 'female' ? 1400 : 1550;
  const base = 10 * weightKg + 6.25 * heightCm - 5 * age;
  const bmr = gender === 'male' ? base + 5 : gender === 'female' ? base - 161 : base - 78;
  const multiplier = ACTIVITY[activityLevel] || ACTIVITY.light;
  const tdee = bmr * multiplier;
  const noteParts = [
    'Calorie and macro figures are rough estimates for planning, not a prescription.',
    'They are not adjusted for pregnancy, illness, or sport training.',
  ];

  if (tdee < floor) {
    return emptyTargets(
      `${noteParts.join(' ')} Estimated needs sit below the lowest intake this app will suggest, so no calorie target is shown. A registered dietitian can help.`
    );
  }

  let calories = tdee;
  if (goalType === 'weight_loss') {
    const weekly = Math.min(Math.max(weeklyRateKg, 0), 2.5 / 4.345);
    const deficit = Math.min(650, (weekly * 7700) / 7);
    calories = Math.max(floor, tdee - deficit);
    if (calories <= floor + 30) {
      noteParts.push('The estimate stays at a cautious floor, so the scale may move more slowly than the timeline.');
    }
  } else if (goalType === 'muscle_gain') {
    calories = tdee + 250;
  }

  calories = Math.round(calories / 10) * 10;
  const proteinFactor = goalType === 'muscle_gain' ? 1.8 : goalType === 'weight_loss' ? 1.6 : goalType === 'wellness' ? 1.2 : 1.4;
  let proteinG = Math.round(Math.min(weightKg * proteinFactor, 180));
  let fatG = Math.round(weightKg * 0.8);
  let carbKcal = calories - proteinG * 4 - fatG * 9;
  if (carbKcal < 320) {
    fatG = Math.round(weightKg * 0.6);
    carbKcal = calories - proteinG * 4 - fatG * 9;
  }
  if (carbKcal < 280) {
    proteinG = Math.max(Math.round(weightKg * 1.2), Math.round((calories * 0.25) / 4));
    carbKcal = calories - proteinG * 4 - fatG * 9;
  }
  const carbG = Math.max(0, Math.round(carbKcal / 4));
  const fiberG = Math.max(21, Math.min(35, Math.round((calories / 1000) * 14)));

  return {
    calorieTarget: calories,
    proteinTargetG: proteinG,
    carbTargetG: carbG,
    fiberTargetG: fiberG,
    fatTargetG: fatG,
    stepTarget: STEP_TARGETS[activityLevel] || 8000,
    estimateNote: noteParts.join(' '),
  };
}

function assessGoal(input) {
  const goalType = input.goalType;
  const age = Number(input.age);
  const heightCm = Number(input.heightCm);
  const current = Number(input.currentWeightKg);
  const requestedTarget = Number(input.targetWeightKg);
  const requestedWeeks = Number(input.timelineWeeks);
  const acceptSafer = Boolean(input.acceptSafer);

  if (!['weight_loss', 'muscle_gain', 'maintenance', 'wellness'].includes(goalType)) {
    return invalid('Choose a fitness goal to continue.');
  }
  if (!Number.isFinite(age) || age < 13 || age > 100) {
    return invalid('Enter an age between 13 and 100.');
  }
  if (!Number.isFinite(heightCm) || heightCm < 120 || heightCm > 230) {
    return invalid('Enter a height between 120 and 230 cm.');
  }
  if (!Number.isFinite(current) || current < 30 || current > 300) {
    return invalid('Enter a current weight between 30 and 300 kg.');
  }

  const blocked = restriction(input);
  const base = {
    learnMore: LEARN_MORE,
    requestedTargetWeightKg: Number.isFinite(requestedTarget) ? requestedTarget : current,
    requestedTimelineWeeks: Number.isFinite(requestedWeeks) ? requestedWeeks : null,
    currentWeightKg: current,
  };

  if (goalType === 'wellness' || goalType === 'maintenance') {
    const targets = blocked
      ? emptyTargets(blocked.message)
      : buildTargets({
          gender: input.gender,
          age,
          heightCm,
          weightKg: current,
          activityLevel: input.activityLevel,
          goalType,
          weeklyRateKg: 0,
        });
    return {
      ok: true,
      needsReview: false,
      canAcceptSafer: false,
      status: 'safe',
      title: 'A steady plan',
      message: blocked
        ? blocked.message
        : 'This plan keeps weight steady and focuses on regular meals, daily movement, and recovery.',
      ...base,
      targetWeightKg: round1(current),
      timelineWeeks: null,
      changeKg: 0,
      rateKgPerMonth: 0,
      acceptedSaferGoal: false,
      ...targets,
    };
  }

  if (!Number.isFinite(requestedTarget) || requestedTarget < 30 || requestedTarget > 300) {
    return invalid('Enter a target weight between 30 and 300 kg.');
  }
  if (!Number.isFinite(requestedWeeks) || requestedWeeks < 1 || requestedWeeks > 104) {
    return invalid('Enter a timeline between 1 and 104 weeks.');
  }

  if (goalType === 'weight_loss' && requestedTarget >= current - 0.1) {
    return invalid('For safe weight loss, the target weight needs to be below your current weight.');
  }
  if (goalType === 'muscle_gain' && requestedTarget <= current + 0.1) {
    return invalid('For muscle gain, the target weight needs to be above your current weight.');
  }

  if (blocked) {
    return {
      ok: false,
      httpStatus: 422,
      needsReview: false,
      canAcceptSafer: false,
      status: blocked.code === 'minor' ? 'blocked_minor' : 'blocked_clinical',
      title: 'Your health comes first!',
      message: blocked.message,
      ...base,
      targetWeightKg: null,
      timelineWeeks: null,
    };
  }

  const currentBmi = bmi(current, heightCm);
  const targetBmi = bmi(requestedTarget, heightCm);
  const minWeight = round1(18.5 * (heightCm / 100) ** 2);

  if (goalType === 'weight_loss' && (currentBmi < 18.5 || targetBmi < 18.5)) {
    return {
      ok: false,
      httpStatus: 422,
      needsReview: false,
      canAcceptSafer: false,
      status: 'blocked_bmi',
      title: 'Your health comes first!',
      message: `This app will not plan a weight-loss target below a BMI of 18.5 (about ${minWeight} kg at the height you entered). That line is a general screening boundary, not personal medical advice. A maintenance or wellness goal is available, and a clinician can guide anything more specific.`,
      learnMore: LEARN_MORE,
      ...base,
      minimumWeightKg: minWeight,
    };
  }

  if (goalType === 'weight_loss') {
    const lossKg = current - requestedTarget;
    const rate = lossKg / (requestedWeeks / 4.345);
    if (rate > 2.5) {
      let saferWeeks = Math.ceil((lossKg / 2) * 4.345);
      let saferTarget = requestedTarget;
      let adjustedTarget = false;
      if (saferWeeks > 104) {
        saferWeeks = 104;
        const maxLoss = 2 * (104 / 4.345);
        saferTarget = round1(current - maxLoss);
        adjustedTarget = true;
      }
      const applied = acceptSafer;
      const weeks = applied ? saferWeeks : requestedWeeks;
      const target = applied ? saferTarget : requestedTarget;
      const appliedLoss = current - target;
      const targets = buildTargets({
        gender: input.gender,
        age,
        heightCm,
        weightKg: current,
        activityLevel: input.activityLevel,
        goalType,
        weeklyRateKg: applied ? appliedLoss / weeks : Math.min(rate, 2 / 4.345),
      });
      return {
        ok: true,
        needsReview: !applied,
        canAcceptSafer: true,
        status: applied ? 'adjusted' : 'aggressive',
        title: 'Your health comes first!',
        message: adjustedTarget
          ? 'Your selected weight-loss timeline may be too aggressive, and the total change is large. We recommend a nearer checkpoint at about 2.0 kg per month, for no longer than two years in this planner.'
          : 'Your selected weight-loss timeline may be too aggressive. We recommend choosing a gradual, sustainable approach.',
        learnMore: LEARN_MORE,
        ...base,
        requestedRateKgPerMonth: round1(rate),
        saferRateKgPerMonth: 2,
        saferTimelineWeeks: saferWeeks,
        saferTargetWeightKg: round1(saferTarget),
        targetWeightKg: round1(target),
        timelineWeeks: weeks,
        changeKg: round1(target - current),
        rateKgPerMonth: round1((current - target) / (weeks / 4.345)),
        acceptedSaferGoal: applied,
        ...(applied || !applied ? targets : {}),
      };
    }

    const targets = buildTargets({
      gender: input.gender,
      age,
      heightCm,
      weightKg: current,
      activityLevel: input.activityLevel,
      goalType,
      weeklyRateKg: lossKg / requestedWeeks,
    });
    return {
      ok: true,
      needsReview: false,
      canAcceptSafer: false,
      status: rate > 2 ? 'safe_upper' : 'safe',
      title: 'A gradual plan',
      message:
        rate > 2
          ? 'This sits toward the faster end of the 2.0–2.5 kg per month planning range. It is not automatically appropriate for every adult.'
          : 'This timeline fits a gradual pace. It is still a general estimate, not a promise or medical advice.',
      ...base,
      targetWeightKg: round1(requestedTarget),
      timelineWeeks: requestedWeeks,
      changeKg: round1(requestedTarget - current),
      rateKgPerMonth: round1(rate),
      acceptedSaferGoal: false,
      ...targets,
    };
  }

  const gainKg = requestedTarget - current;
  const gainRate = gainKg / (requestedWeeks / 4.345);
  if (gainRate > 2) {
    const saferWeeks = Math.min(104, Math.max(requestedWeeks, Math.ceil((gainKg / 1) * 4.345)));
    const applied = acceptSafer;
    const weeks = applied ? saferWeeks : requestedWeeks;
    const targets = buildTargets({
      gender: input.gender,
      age,
      heightCm,
      weightKg: current,
      activityLevel: input.activityLevel,
      goalType,
      weeklyRateKg: 0,
    });
    return {
      ok: true,
      needsReview: !applied,
      canAcceptSafer: true,
      status: applied ? 'adjusted' : 'aggressive_gain',
      title: 'Let’s keep muscle gain gradual',
      message:
        'Gaining faster than about 2 kg per month often includes more than muscle. A pace near 1 kg per month is the checkpoint this planner will use. It is not a guarantee of muscle gain.',
      learnMore: LEARN_MORE,
      ...base,
      requestedRateKgPerMonth: round1(gainRate),
      saferRateKgPerMonth: 1,
      saferTimelineWeeks: saferWeeks,
      saferTargetWeightKg: round1(requestedTarget),
      targetWeightKg: round1(requestedTarget),
      timelineWeeks: weeks,
      changeKg: round1(requestedTarget - current),
      rateKgPerMonth: round1(gainKg / (weeks / 4.345)),
      acceptedSaferGoal: applied,
      ...targets,
    };
  }

  const targets = buildTargets({
    gender: input.gender,
    age,
    heightCm,
    weightKg: current,
    activityLevel: input.activityLevel,
    goalType,
    weeklyRateKg: 0,
  });
  return {
    ok: true,
    needsReview: false,
    canAcceptSafer: false,
    status: 'safe',
    title: 'Muscle gain plan',
    message: 'A modest calorie surplus is used. Strength work, sleep, and enough food matter more than rushing the scale.',
    ...base,
    targetWeightKg: round1(requestedTarget),
    timelineWeeks: requestedWeeks,
    changeKg: round1(requestedTarget - current),
    rateKgPerMonth: round1(gainRate),
    acceptedSaferGoal: false,
    ...targets,
  };
}

function invalid(message) {
  return { ok: false, httpStatus: 400, status: 'invalid', title: 'Check your goal', message, canAcceptSafer: false };
}

module.exports = { assessGoal, restriction, LEARN_MORE };
