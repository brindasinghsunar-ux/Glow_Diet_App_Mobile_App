import '../models/models.dart';
import 'api_client.dart';

class GlowApi {
  GlowApi(this.client);
  final ApiClient client;

  Future<({String token, UserProfile user})> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final json = await client.post('/auth/register', {
      'fullName': fullName,
      'email': email,
      'password': password,
    });
    return (
      token: json['token'] as String,
      user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Future<({String token, UserProfile user})> login({
    required String email,
    required String password,
  }) async {
    final json = await client.post('/auth/login', {
      'email': email,
      'password': password,
    });
    return (
      token: json['token'] as String,
      user: UserProfile.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  Future<UserProfile> me() async {
    final json = await client.get('/auth/me');
    return UserProfile.fromJson(json['user'] as Map<String, dynamic>);
  }

  Future<({String message, String? demoCode, String? demoNote})> forgotPassword(
    String email,
  ) async {
    final json = await client.post('/auth/forgot-password', {'email': email});
    return (
      message: json['message'] as String,
      demoCode: json['demoResetCode'] as String?,
      demoNote: json['demoNote'] as String?,
    );
  }

  Future<String> resetPassword({
    required String email,
    required String code,
    required String password,
  }) async {
    final json = await client.post('/auth/reset-password', {
      'email': email,
      'code': code,
      'password': password,
    });
    return json['message'] as String;
  }

  Future<Map<String, dynamic>> reference() => client.get('/reference');

  Future<UserProfile> updateProfile(Map<String, dynamic> body) async {
    final json = await client.put('/profile', body);
    return UserProfile.fromJson(json['profile'] as Map<String, dynamic>);
  }

  Future<UserSettings> updateSettings(Map<String, dynamic> body) async {
    final json = await client.put('/settings', body);
    return UserSettings.fromJson(json['settings'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> saveGoal(Map<String, dynamic> body, {int? id}) {
    if (id == null) return client.post('/goals', body);
    return client.put('/goals/$id', body);
  }

  Future<({List<FoodItem> meals, String note})> meals({
    String? mealType,
  }) async {
    final json = await client.get(
      '/meals',
      query: mealType == null ? null : {'mealType': mealType},
    );
    final meals = (json['meals'] as List<dynamic>)
        .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
        .toList();
    final note = (json['context'] as Map?)?['note']?.toString() ?? '';
    return (meals: meals, note: note);
  }

  Future<List<FoodItem>> foods({String query = '', String? mealType}) async {
    final params = <String, String>{'q': query};
    if (mealType != null) params['mealType'] = mealType;
    final json = await client.get('/foods', query: params);
    return (json['foods'] as List<dynamic>)
        .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MealLog> logMeal(Map<String, dynamic> body) async {
    final json = await client.post('/meal-logs', body);
    return MealLog.fromJson(json['log'] as Map<String, dynamic>);
  }

  Future<({List<MealLog> logs, Map<String, dynamic> totals})> mealLogs({
    String? date,
  }) async {
    final json = await client.get(
      '/meal-logs',
      query: date == null ? null : {'date': date},
    );
    final logs = (json['logs'] as List<dynamic>)
        .map((e) => MealLog.fromJson(e as Map<String, dynamic>))
        .toList();
    return (
      logs: logs,
      totals: Map<String, dynamic>.from(json['totals'] as Map),
    );
  }

  Future<void> deleteMealLog(int id) => client.delete('/meal-logs/$id');

  Future<({List<WorkoutItem> workouts, String notice})> workouts({
    String? category,
  }) async {
    final json = await client.get(
      '/workouts',
      query: category == null ? null : {'category': category},
    );
    final items = (json['workouts'] as List<dynamic>)
        .map((e) => WorkoutItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return (workouts: items, notice: (json['notice'] ?? '') as String);
  }

  Future<WorkoutItem> workout(int id) async {
    final json = await client.get('/workouts/$id');
    return WorkoutItem.fromJson(json['workout'] as Map<String, dynamic>);
  }

  Future<void> logWorkout({
    required int workoutId,
    required int durationMin,
  }) async {
    await client.post('/workout-logs', {
      'workoutId': workoutId,
      'durationMin': durationMin,
    });
  }

  Future<DashboardData> dashboard() async =>
      DashboardData.fromJson(await client.get('/dashboard'));

  Future<ProgressSnapshot> progress() async =>
      ProgressSnapshot.fromJson(await client.get('/progress'));

  Future<void> logWeight(double weightKg, String loggedOn) async {
    await client.post('/weight-logs', {
      'weightKg': weightKg,
      'loggedOn': loggedOn,
    });
  }

  Future<void> logSteps(int steps, String loggedOn) async {
    await client.post('/step-logs', {'steps': steps, 'loggedOn': loggedOn});
  }

  Future<({SubscriptionInfo subscription, Pricing pricing})>
  subscription() async {
    final json = await client.get('/subscription');
    return (
      subscription: SubscriptionInfo.fromJson(
        json['subscription'] as Map<String, dynamic>?,
      ),
      pricing: Pricing.fromJson(json['pricing'] as Map<String, dynamic>?),
    );
  }

  Future<({String message, SubscriptionInfo subscription})> demoCheckout({
    required String plan,
    String? paymentMethod,
  }) async {
    final json = await client.post('/subscription/demo-checkout', {
      'plan': plan,
      'paymentMethod': ?paymentMethod,
    });
    return (
      message: json['message'] as String,
      subscription: SubscriptionInfo.fromJson(
        json['subscription'] as Map<String, dynamic>?,
      ),
    );
  }

  Future<({List<CoachMessage> messages, String limitation, String mode})>
  coachHistory() async {
    final json = await client.get('/coach/messages');
    final messages = (json['messages'] as List<dynamic>)
        .map((e) => CoachMessage.fromJson(e as Map<String, dynamic>))
        .toList();
    return (
      messages: messages,
      limitation: (json['limitation'] ?? '') as String,
      mode: (json['mode'] ?? 'rules') as String,
    );
  }

  Future<({String reply, String limitation, String source})> coachChat(
    String message,
  ) async {
    final json = await client.post('/coach/chat', {'message': message});
    return (
      reply: json['reply'] as String,
      limitation: (json['limitation'] ?? '') as String,
      source: (json['source'] ?? 'rules') as String,
    );
  }

  Future<({String message, bool demo, List<FoodItem> results})>
  scanDemo() async {
    final json = await client.post('/scanner/demo', {});
    final results = (json['results'] as List<dynamic>)
        .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return (
      message: json['message'] as String,
      demo: json['demo'] == true,
      results: results,
    );
  }
}
