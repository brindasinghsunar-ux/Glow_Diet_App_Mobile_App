double _d(dynamic value, [double fallback = 0]) {
  if (value == null) return fallback;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? fallback;
}

double? _dn(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int? _in(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.round();
  return int.tryParse(value.toString());
}

bool _b(dynamic value) => value == true || value == 1;

class ReferenceOption {
  ReferenceOption({required this.code, required this.name});
  final String code;
  final String name;

  factory ReferenceOption.fromJson(Map<String, dynamic> json) {
    return ReferenceOption(
      code: json['code'] as String,
      name: json['name'] as String,
    );
  }
}

class UserSettings {
  UserSettings({
    required this.notifyMeals,
    required this.notifyWorkouts,
    required this.notifyMotivation,
    required this.shareAnalytics,
  });

  final bool notifyMeals;
  final bool notifyWorkouts;
  final bool notifyMotivation;
  final bool shareAnalytics;

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      notifyMeals: _b(json['notifyMeals']),
      notifyWorkouts: _b(json['notifyWorkouts']),
      notifyMotivation: _b(json['notifyMotivation']),
      shareAnalytics: _b(json['shareAnalytics']),
    );
  }

  Map<String, dynamic> toJson() => {
    'notifyMeals': notifyMeals,
    'notifyWorkouts': notifyWorkouts,
    'notifyMotivation': notifyMotivation,
    'shareAnalytics': shareAnalytics,
  };
}

class SubscriptionInfo {
  SubscriptionInfo({
    required this.active,
    this.plan,
    required this.status,
    required this.isDemo,
    this.price,
    this.paymentMethod,
    this.expiresAt,
  });

  final bool active;
  final String? plan;
  final String status;
  final bool isDemo;
  final double? price;
  final String? paymentMethod;
  final String? expiresAt;

  factory SubscriptionInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return SubscriptionInfo(active: false, status: 'none', isDemo: true);
    }
    return SubscriptionInfo(
      active: _b(json['active']),
      plan: json['plan'] as String?,
      status: (json['status'] ?? 'none') as String,
      isDemo: json['isDemo'] == null ? true : _b(json['isDemo']),
      price: _dn(json['price']),
      paymentMethod: json['paymentMethod'] as String?,
      expiresAt: json['expiresAt'] as String?,
    );
  }
}

class GoalPlan {
  GoalPlan({
    required this.id,
    required this.goalType,
    this.currentWeightKg,
    this.targetWeightKg,
    this.timelineWeeks,
    this.changeKg,
    this.rateKgPerMonth,
    required this.safetyStatus,
    this.safetyMessage,
    required this.acceptedSaferGoal,
    this.calorieTarget,
    this.proteinTargetG,
    this.carbTargetG,
    this.fiberTargetG,
    this.stepTarget,
    this.estimateNote,
  });

  final int id;
  final String goalType;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final int? timelineWeeks;
  final double? changeKg;
  final double? rateKgPerMonth;
  final String safetyStatus;
  final String? safetyMessage;
  final bool acceptedSaferGoal;
  final int? calorieTarget;
  final int? proteinTargetG;
  final int? carbTargetG;
  final int? fiberTargetG;
  final int? stepTarget;
  final String? estimateNote;

  factory GoalPlan.fromJson(Map<String, dynamic> json) {
    return GoalPlan(
      id: (json['id'] as num).toInt(),
      goalType: json['goalType'] as String,
      currentWeightKg: _dn(json['currentWeightKg']),
      targetWeightKg: _dn(json['targetWeightKg']),
      timelineWeeks: _in(json['timelineWeeks']),
      changeKg: _dn(json['changeKg']),
      rateKgPerMonth: _dn(json['rateKgPerMonth']),
      safetyStatus: (json['safetyStatus'] ?? '') as String,
      safetyMessage: json['safetyMessage'] as String?,
      acceptedSaferGoal: _b(json['acceptedSaferGoal']),
      calorieTarget: _in(json['calorieTarget']),
      proteinTargetG: _in(json['proteinTargetG']),
      carbTargetG: _in(json['carbTargetG']),
      fiberTargetG: _in(json['fiberTargetG']),
      stepTarget: _in(json['stepTarget']),
      estimateNote: json['estimateNote'] as String?,
    );
  }
}

class UserProfile {
  UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    this.createdAt = '',
    this.age,
    this.gender,
    this.heightCm,
    this.currentWeightKg,
    this.targetWeightKg,
    this.activityLevel,
    required this.dietaryPreference,
    required this.budgetPreference,
    required this.healthConditions,
    required this.otherAllergies,
    required this.otherInjuries,
    required this.clinicalRestriction,
    required this.onboardingComplete,
    required this.allergies,
    required this.injuries,
    this.settings,
    required this.subscription,
    this.goal,
  });

  final int id;
  final String email;
  final String fullName;
  final String createdAt;
  final int? age;
  final String? gender;
  final double? heightCm;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final String? activityLevel;
  final String dietaryPreference;
  final String budgetPreference;
  final String healthConditions;
  final String otherAllergies;
  final String otherInjuries;
  final bool clinicalRestriction;
  final bool onboardingComplete;
  final List<String> allergies;
  final List<String> injuries;
  final UserSettings? settings;
  final SubscriptionInfo subscription;
  final GoalPlan? goal;

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isEmpty ? fullName : parts.first;
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] as num).toInt(),
      email: json['email'] as String,
      fullName: json['fullName'] as String,
      createdAt: (json['createdAt'] ?? '') as String,
      age: _in(json['age']),
      gender: json['gender'] as String?,
      heightCm: _dn(json['heightCm']),
      currentWeightKg: _dn(json['currentWeightKg']),
      targetWeightKg: _dn(json['targetWeightKg']),
      activityLevel: json['activityLevel'] as String?,
      dietaryPreference:
          (json['dietaryPreference'] ?? 'no_preference') as String,
      budgetPreference: (json['budgetPreference'] ?? 'flexible') as String,
      healthConditions: (json['healthConditions'] ?? '') as String,
      otherAllergies: (json['otherAllergies'] ?? '') as String,
      otherInjuries: (json['otherInjuries'] ?? '') as String,
      clinicalRestriction: _b(json['clinicalRestriction']),
      onboardingComplete: _b(json['onboardingComplete']),
      allergies: (json['allergies'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      injuries: (json['injuries'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      settings: json['settings'] == null
          ? null
          : UserSettings.fromJson(json['settings'] as Map<String, dynamic>),
      subscription: SubscriptionInfo.fromJson(
        json['subscription'] as Map<String, dynamic>?,
      ),
      goal: json['goal'] == null
          ? null
          : GoalPlan.fromJson(json['goal'] as Map<String, dynamic>),
    );
  }
}

class FoodItem {
  FoodItem({
    required this.id,
    this.mealId,
    this.foodItemId,
    required this.name,
    required this.description,
    required this.mealType,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fiberG,
    required this.budgetLevel,
    required this.hostelFriendly,
    required this.serving,
    required this.imageKey,
  });

  final int id;
  final int? mealId;
  final int? foodItemId;
  final String name;
  final String description;
  final String mealType;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fiberG;
  final String budgetLevel;
  final bool hostelFriendly;
  final String serving;
  final String imageKey;

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: (json['id'] as num).toInt(),
      mealId: _in(json['mealId']),
      foodItemId: _in(json['foodItemId']),
      name: json['name'] as String,
      description: (json['description'] ?? '') as String,
      mealType: json['mealType'] as String,
      calories: _d(json['calories']),
      proteinG: _d(json['proteinG']),
      carbsG: _d(json['carbsG']),
      fiberG: _d(json['fiberG']),
      budgetLevel: (json['budgetLevel'] ?? 'medium') as String,
      hostelFriendly: _b(json['hostelFriendly']),
      serving: (json['serving'] ?? '') as String,
      imageKey: (json['imageKey'] ?? 'bowl') as String,
    );
  }
}

class MealLog {
  MealLog({
    required this.id,
    required this.mealType,
    required this.name,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fiberG,
    required this.servings,
    required this.loggedOn,
    required this.source,
  });

  final int id;
  final String mealType;
  final String name;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fiberG;
  final double servings;
  final String loggedOn;
  final String source;

  factory MealLog.fromJson(Map<String, dynamic> json) {
    return MealLog(
      id: (json['id'] as num).toInt(),
      mealType: json['mealType'] as String,
      name: json['name'] as String,
      calories: _d(json['calories']),
      proteinG: _d(json['proteinG']),
      carbsG: _d(json['carbsG']),
      fiberG: _d(json['fiberG']),
      servings: _d(json['servings'], 1),
      loggedOn: json['loggedOn'] as String,
      source: (json['source'] ?? 'manual') as String,
    );
  }
}

class ExerciseItem {
  ExerciseItem({
    required this.id,
    required this.name,
    required this.instructions,
    required this.durationSec,
    required this.restSec,
    required this.substituted,
    this.replaced,
  });

  final int id;
  final String name;
  final String instructions;
  final int durationSec;
  final int restSec;
  final bool substituted;
  final String? replaced;

  factory ExerciseItem.fromJson(Map<String, dynamic> json) {
    return ExerciseItem(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      instructions: json['instructions'] as String,
      durationSec: _in(json['durationSec']) ?? 30,
      restSec: _in(json['restSec']) ?? 15,
      substituted: _b(json['substituted']),
      replaced: json['replaced'] as String?,
    );
  }
}

class WorkoutItem {
  WorkoutItem({
    required this.id,
    required this.name,
    required this.category,
    required this.durationMin,
    required this.difficulty,
    required this.description,
    required this.imageKey,
    required this.available,
    this.warning,
    required this.safetyNote,
    this.otherInjuryNote,
    required this.exercises,
  });

  final int id;
  final String name;
  final String category;
  final int durationMin;
  final String difficulty;
  final String description;
  final String imageKey;
  final bool available;
  final String? warning;
  final String safetyNote;
  final String? otherInjuryNote;
  final List<ExerciseItem> exercises;

  factory WorkoutItem.fromJson(Map<String, dynamic> json) {
    return WorkoutItem(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      category: json['category'] as String,
      durationMin: _in(json['durationMin']) ?? 0,
      difficulty: json['difficulty'] as String,
      description: json['description'] as String,
      imageKey: (json['imageKey'] ?? 'move') as String,
      available: _b(json['available']),
      warning: json['warning'] as String?,
      safetyNote: (json['safetyNote'] ?? '') as String,
      otherInjuryNote: json['otherInjuryNote'] as String?,
      exercises: (json['exercises'] as List<dynamic>? ?? [])
          .map((e) => ExerciseItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MacroStat {
  MacroStat({
    required this.consumed,
    this.target,
    this.remaining,
    this.percent,
  });
  final double consumed;
  final double? target;
  final double? remaining;
  final int? percent;

  factory MacroStat.fromJson(Map<String, dynamic> json) {
    return MacroStat(
      consumed: _d(json['consumed']),
      target: _dn(json['target']),
      remaining: _dn(json['remaining']),
      percent: _in(json['percent']),
    );
  }
}

class DashboardData {
  DashboardData({
    required this.greeting,
    required this.name,
    required this.date,
    required this.steps,
    required this.stepTarget,
    this.stepPercent,
    required this.stepCalories,
    required this.stepEstimateLabel,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fiber,
    required this.meals,
    this.workout,
    required this.workoutDone,
    required this.streak,
    required this.motivation,
    required this.targetsHidden,
    this.targetsNote,
    required this.reminders,
  });

  final String greeting;
  final String name;
  final String date;
  final int steps;
  final int? stepTarget;
  final int? stepPercent;
  final double stepCalories;
  final String stepEstimateLabel;
  final MacroStat calories;
  final MacroStat protein;
  final MacroStat carbs;
  final MacroStat fiber;
  final Map<String, List<MealLog>> meals;
  final WorkoutItem? workout;
  final bool workoutDone;
  final int streak;
  final String motivation;
  final bool targetsHidden;
  final String? targetsNote;
  final List<Map<String, String>> reminders;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    final steps = json['steps'] as Map<String, dynamic>? ?? {};
    final macros = json['macros'] as Map<String, dynamic>? ?? {};
    final mealMap = json['meals'] as Map<String, dynamic>? ?? {};
    List<MealLog> logs(String key) => (mealMap[key] as List<dynamic>? ?? [])
        .map((e) => MealLog.fromJson(e as Map<String, dynamic>))
        .toList();
    return DashboardData(
      greeting: json['greeting'] as String? ?? 'Hello',
      name: json['name'] as String? ?? '',
      date: json['date'] as String? ?? '',
      steps: _in(steps['count']) ?? 0,
      stepTarget: _in(steps['target']),
      stepPercent: _in(steps['percent']),
      stepCalories: _d(steps['caloriesEstimate']),
      stepEstimateLabel: (steps['estimateLabel'] ?? '') as String,
      calories: MacroStat.fromJson(
        json['calories'] as Map<String, dynamic>? ?? {},
      ),
      protein: MacroStat.fromJson(
        macros['protein'] as Map<String, dynamic>? ?? {},
      ),
      carbs: MacroStat.fromJson(
        macros['carbohydrates'] as Map<String, dynamic>? ?? {},
      ),
      fiber: MacroStat.fromJson(macros['fiber'] as Map<String, dynamic>? ?? {}),
      meals: {
        'breakfast': logs('breakfast'),
        'lunch': logs('lunch'),
        'dinner': logs('dinner'),
        'snack': logs('snack'),
      },
      workout: json['workout'] == null
          ? null
          : WorkoutItem.fromJson(json['workout'] as Map<String, dynamic>),
      workoutDone: _b(json['workoutDone']),
      streak: _in(json['streak']) ?? 0,
      motivation: (json['motivation'] ?? '') as String,
      targetsHidden: _b(json['targetsHidden']),
      targetsNote: json['targetsNote'] as String?,
      reminders: (json['reminders'] as List<dynamic>? ?? [])
          .map(
            (e) =>
                (e as Map).map((k, v) => MapEntry(k.toString(), v.toString())),
          )
          .toList(),
    );
  }
}

class WeightPoint {
  WeightPoint({required this.weightKg, required this.loggedOn});
  final double weightKg;
  final String loggedOn;
  factory WeightPoint.fromJson(Map<String, dynamic> json) => WeightPoint(
    weightKg: _d(json['weightKg']),
    loggedOn: json['loggedOn'] as String,
  );
}

class StepPoint {
  StepPoint({required this.loggedOn, required this.steps});
  final String loggedOn;
  final int steps;
  factory StepPoint.fromJson(Map<String, dynamic> json) => StepPoint(
    loggedOn: json['loggedOn'] as String,
    steps: _in(json['steps']) ?? 0,
  );
}

class NutritionDay {
  NutritionDay({
    required this.day,
    required this.calories,
    required this.proteinG,
  });
  final String day;
  final double calories;
  final double proteinG;
  factory NutritionDay.fromJson(Map<String, dynamic> json) => NutritionDay(
    day: json['day'] as String,
    calories: _d(json['calories']),
    proteinG: _d(json['proteinG']),
  );
}

class WorkoutLogItem {
  WorkoutLogItem({
    required this.name,
    required this.durationMin,
    required this.completedAt,
  });
  final String name;
  final int durationMin;
  final String completedAt;
  factory WorkoutLogItem.fromJson(Map<String, dynamic> json) => WorkoutLogItem(
    name: json['name'] as String? ?? 'Workout',
    durationMin: _in(json['durationMin']) ?? 0,
    completedAt: json['completedAt'] as String? ?? '',
  );
}

class ProgressSnapshot {
  ProgressSnapshot({
    required this.weightLogs,
    this.latestWeightKg,
    this.goalPercent,
    required this.steps,
    required this.nutrition,
    required this.workouts,
    required this.streak,
    this.goal,
  });

  final List<WeightPoint> weightLogs;
  final double? latestWeightKg;
  final int? goalPercent;
  final List<StepPoint> steps;
  final List<NutritionDay> nutrition;
  final List<WorkoutLogItem> workouts;
  final int streak;
  final GoalPlan? goal;

  factory ProgressSnapshot.fromJson(Map<String, dynamic> json) {
    return ProgressSnapshot(
      weightLogs: (json['weightLogs'] as List<dynamic>? ?? [])
          .map((e) => WeightPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      latestWeightKg: _dn(json['latestWeightKg']),
      goalPercent: _in(json['goalPercent']),
      steps: (json['steps'] as List<dynamic>? ?? [])
          .map((e) => StepPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
      nutrition: (json['nutrition'] as List<dynamic>? ?? [])
          .map((e) => NutritionDay.fromJson(e as Map<String, dynamic>))
          .toList(),
      workouts: (json['workouts'] as List<dynamic>? ?? [])
          .map((e) => WorkoutLogItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      streak: _in(json['streak']) ?? 0,
      goal: json['goal'] == null
          ? null
          : GoalPlan.fromJson(json['goal'] as Map<String, dynamic>),
    );
  }
}

class CoachMessage {
  CoachMessage({
    required this.role,
    required this.content,
    required this.source,
  });
  final String role;
  final String content;
  final String source;
  factory CoachMessage.fromJson(Map<String, dynamic> json) => CoachMessage(
    role: json['role'] as String,
    content: json['content'] as String,
    source: (json['source'] ?? '') as String,
  );
}

class Pricing {
  Pricing({required this.monthly, required this.trialDays});
  final double monthly;
  final int trialDays;
  factory Pricing.fromJson(Map<String, dynamic>? json) => Pricing(
    monthly: _d(json?['monthly'], 4.99),
    trialDays: _in(json?['trialDays']) ?? 14,
  );
}

String goalLabel(String code) {
  switch (code) {
    case 'weight_loss':
      return 'Safe weight loss';
    case 'muscle_gain':
      return 'Muscle gain';
    case 'maintenance':
      return 'Weight maintenance';
    case 'wellness':
      return 'General wellness';
    default:
      return code;
  }
}

String mealLabel(String code) {
  switch (code) {
    case 'breakfast':
      return 'Breakfast';
    case 'lunch':
      return 'Lunch';
    case 'dinner':
      return 'Dinner';
    case 'snack':
      return 'Snacks';
    default:
      return code;
  }
}

String categoryLabel(String code) {
  switch (code) {
    case 'fat_loss':
      return 'Fat loss & cardio';
    case 'full_body':
      return 'Full body';
    case 'core':
      return 'Core';
    case 'lower_body':
      return 'Lower body';
    case 'upper_body':
      return 'Upper body';
    case 'mobility':
      return 'Stretching & mobility';
    case 'quick':
      return 'Quick 10–15 min';
    default:
      return code;
  }
}

String todayIso() {
  final now = DateTime.now();
  final m = now.month.toString().padLeft(2, '0');
  final d = now.day.toString().padLeft(2, '0');
  return '${now.year}-$m-$d';
}
