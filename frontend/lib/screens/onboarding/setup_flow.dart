import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../models/models.dart';
import '../../providers/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class SetupFlow extends StatefulWidget {
  const SetupFlow({super.key, this.editing = false});
  final bool editing;

  @override
  State<SetupFlow> createState() => _SetupFlowState();
}

class _SetupFlowState extends State<SetupFlow> {
  final _page = PageController();
  int _step = 0;
  bool _saving = false;

  late final TextEditingController _name;
  late final TextEditingController _age;
  late final TextEditingController _height;
  late final TextEditingController _current;
  late final TextEditingController _target;
  late final TextEditingController _conditions;
  late final TextEditingController _otherAllergy;
  late final TextEditingController _otherInjury;
  late final TextEditingController _weeks;

  String? _gender;
  String _goal = 'wellness';
  String _activity = 'light';
  String _diet = 'no_preference';
  String _budget = 'low';
  bool _clinical = false;
  final _allergies = <String>{};
  final _injuries = <String>{};

  static const _goals = [
    (code: 'weight_loss', name: 'Safe weight loss'),
    (code: 'muscle_gain', name: 'Muscle gain'),
    (code: 'maintenance', name: 'Weight maintenance'),
    (code: 'wellness', name: 'General wellness'),
  ];
  static const _activities = [
    (code: 'sedentary', name: 'Mostly seated'),
    (code: 'light', name: 'Light movement'),
    (code: 'moderate', name: 'Active most days'),
    (code: 'active', name: 'Hard training'),
    (code: 'very_active', name: 'Very hard training'),
  ];
  static const _diets = [
    (code: 'no_preference', name: 'No preference'),
    (code: 'vegetarian', name: 'Vegetarian'),
    (code: 'vegan', name: 'Vegan'),
    (code: 'eggetarian', name: 'Eggetarian'),
    (code: 'pescatarian', name: 'Pescatarian'),
  ];
  static const _budgets = [
    (code: 'low', name: 'Hostel / low budget'),
    (code: 'medium', name: 'Moderate'),
    (code: 'flexible', name: 'Flexible'),
  ];
  static const _allergyOptions = [
    (code: 'dairy', name: 'Dairy'),
    (code: 'nuts', name: 'Nuts'),
    (code: 'peanuts', name: 'Peanuts'),
    (code: 'eggs', name: 'Eggs'),
    (code: 'gluten', name: 'Gluten'),
    (code: 'soy', name: 'Soy'),
    (code: 'other', name: 'Other'),
  ];
  static const _injuryOptions = [
    (code: 'wrist', name: 'Wrist'),
    (code: 'knee', name: 'Knee'),
    (code: 'back', name: 'Back'),
    (code: 'shoulder', name: 'Shoulder'),
    (code: 'ankle', name: 'Ankle'),
    (code: 'other', name: 'Other'),
  ];

  @override
  void initState() {
    super.initState();
    final user = context.read<Session>().user!;
    _name = TextEditingController(text: user.fullName);
    _age = TextEditingController(text: user.age?.toString() ?? '');
    _height = TextEditingController(text: user.heightCm?.toString() ?? '');
    _current = TextEditingController(
      text: user.currentWeightKg?.toString() ?? '',
    );
    _target = TextEditingController(
      text: user.targetWeightKg?.toString() ?? '',
    );
    _conditions = TextEditingController(text: user.healthConditions);
    _otherAllergy = TextEditingController(text: user.otherAllergies);
    _otherInjury = TextEditingController(text: user.otherInjuries);
    _weeks = TextEditingController(text: '8');
    _gender = user.gender;
    _goal = user.goal?.goalType ?? 'wellness';
    _activity = user.activityLevel ?? 'light';
    _diet = user.dietaryPreference;
    _budget = user.budgetPreference;
    _clinical = user.clinicalRestriction;
    _allergies.addAll(user.allergies);
    _injuries.addAll(user.injuries);
  }

  @override
  void dispose() {
    _page.dispose();
    _name.dispose();
    _age.dispose();
    _height.dispose();
    _current.dispose();
    _target.dispose();
    _conditions.dispose();
    _otherAllergy.dispose();
    _otherInjury.dispose();
    _weeks.dispose();
    super.dispose();
  }

  Map<String, dynamic> _profileBody() {
    return {
      'fullName': _name.text.trim(),
      'age': int.tryParse(_age.text.trim()),
      'gender': _gender,
      'heightCm': double.tryParse(_height.text.trim()),
      'currentWeightKg': double.tryParse(_current.text.trim()),
      'targetWeightKg': double.tryParse(_target.text.trim()),
      'activityLevel': _activity,
      'dietaryPreference': _diet,
      'budgetPreference': _budget,
      'healthConditions': _conditions.text.trim(),
      'otherAllergies': _otherAllergy.text.trim(),
      'otherInjuries': _otherInjury.text.trim(),
      'clinicalRestriction': _clinical,
      'allergies': _allergies.toList(),
      'injuries': _injuries.toList(),
    };
  }

  bool _validateStep() {
    String? error;
    if (_step == 0 && _name.text.trim().length < 2) {
      error = 'Enter your name.';
    }
    if (_step == 1) {
      final age = int.tryParse(_age.text.trim());
      if (age == null || age < 13 || age > 100) {
        error = 'Enter an age between 13 and 100.';
      }
    }
    if (_step == 2) {
      final height = double.tryParse(_height.text.trim());
      final current = double.tryParse(_current.text.trim());
      if (height == null || height < 120 || height > 230) {
        error = 'Enter a height between 120 and 230 cm.';
      }
      if (current == null || current < 30 || current > 300) {
        error = 'Enter a current weight between 30 and 300 kg.';
      }
    }
    if (error != null) {
      showGlowMessage(context, error);
      return false;
    }
    return true;
  }

  Future<void> _next() async {
    if (!_validateStep()) return;
    if (_step < 6) {
      setState(() => _step += 1);
      await _page.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
      return;
    }
    if (widget.editing) {
      await _saveProfile(close: true);
      return;
    }
    await _saveProfileAndOpenGoal();
  }

  Future<UserProfile?> _saveProfile({bool close = false}) async {
    setState(() => _saving = true);
    try {
      final profile = await context.read<Session>().api.updateProfile(
        _profileBody(),
      );
      if (!mounted) return profile;
      context.read<Session>().applyProfile(profile);
      if (close) Navigator.pop(context, true);
      return profile;
    } on ApiException catch (error) {
      if (mounted) showGlowMessage(context, error.message);
      return null;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveProfileAndOpenGoal() async {
    final profile = await _saveProfile();
    if (profile == null || !mounted) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => GoalPlanner(profile: profile)),
    );
    if (saved == true && mounted) {
      await context.read<Session>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      'What should we call you?',
      'A little about you',
      'Height and weight',
      'What are you working toward?',
      'How you eat and move',
      'Foods to leave out',
      'Injuries and health notes',
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text('Step ${_step + 1} of 7'),
        leading: _step == 0
            ? (widget.editing ? const BackButton() : null)
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () async {
                  setState(() => _step -= 1);
                  await _page.previousPage(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOut,
                  );
                },
              ),
      ),
      body: GlowContent(
        maxWidth: 760,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: (_step + 1) / 7,
                  minHeight: 6,
                  backgroundColor: GlowColors.line,
                  color: GlowColors.gold,
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _pageBody(titles[0], 'This is the name on your dashboard.', [
                    GlowField(controller: _name, label: 'Full name'),
                  ]),
                  _pageBody(
                    titles[1],
                    'Gender is optional and only used for rough calorie estimates.',
                    [
                      GlowField(
                        controller: _age,
                        label: 'Age',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Gender',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ChoiceChips(
                        options: const [
                          (code: 'female', name: 'Woman'),
                          (code: 'male', name: 'Man'),
                          (code: 'unspecified', name: 'Prefer not to say'),
                        ],
                        selected: {?_gender},
                        onToggle: (code) => setState(
                          () => _gender = _gender == code ? null : code,
                        ),
                      ),
                    ],
                  ),
                  _pageBody(
                    titles[2],
                    'These numbers shape meal targets later. You can edit them anytime.',
                    [
                      GlowField(
                        controller: _height,
                        label: 'Height (cm)',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 14),
                      GlowField(
                        controller: _current,
                        label: 'Current weight (kg)',
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 14),
                      GlowField(
                        controller: _target,
                        label: 'Target weight (kg)',
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                  _pageBody(
                    titles[3],
                    'Pick one direction. Aggressive timelines are checked before they are saved.',
                    [
                      ChoiceChips(
                        options: _goals,
                        selected: {_goal},
                        onToggle: (code) => setState(() => _goal = code),
                      ),
                    ],
                  ),
                  _pageBody(
                    titles[4],
                    'Hostel-friendly plates are ranked higher when budget is low.',
                    [
                      Text(
                        'Activity',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ChoiceChips(
                        options: _activities,
                        selected: {_activity},
                        onToggle: (code) => setState(() => _activity = code),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Diet',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ChoiceChips(
                        options: _diets,
                        selected: {_diet},
                        onToggle: (code) => setState(() => _diet = code),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Budget',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      ChoiceChips(
                        options: _budgets,
                        selected: {_budget},
                        onToggle: (code) => setState(() => _budget = code),
                      ),
                    ],
                  ),
                  _pageBody(
                    titles[5],
                    'Meals that contain a selected allergen are hidden.',
                    [
                      ChoiceChips(
                        multi: true,
                        options: _allergyOptions,
                        selected: _allergies,
                        onToggle: (code) => setState(
                          () => _allergies.contains(code)
                              ? _allergies.remove(code)
                              : _allergies.add(code),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlowField(
                        controller: _otherAllergy,
                        label: 'Other allergies',
                        hint: 'Comma-separated, if any',
                      ),
                    ],
                  ),
                  _pageBody(
                    titles[6],
                    'Injury filters are software rules, not medical clearance.',
                    [
                      ChoiceChips(
                        options: _injuryOptions,
                        selected: _injuries,
                        onToggle: (code) => setState(
                          () => _injuries.contains(code)
                              ? _injuries.remove(code)
                              : _injuries.add(code),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GlowField(
                        controller: _otherInjury,
                        label: 'Other restrictions',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 16),
                      GlowField(
                        controller: _conditions,
                        label: 'Health conditions',
                        hint: 'Optional. Include pregnancy if it applies.',
                        maxLines: 3,
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'A clinician is guiding my weight or nutrition',
                        ),
                        value: _clinical,
                        activeThumbColor: GlowColors.goldDeep,
                        onChanged: (value) => setState(() => _clinical = value),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
              child: Column(
                children: [
                  GlowButton(
                    label: _step == 6
                        ? (widget.editing
                              ? 'Save profile'
                              : 'Save and set my goal')
                        : 'Continue',
                    loading: _saving,
                    onPressed: _next,
                  ),
                  if (widget.editing && _step == 6)
                    TextButton(
                      onPressed: () async {
                        final profile = await _saveProfile();
                        if (profile != null && context.mounted) {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GoalPlanner(profile: profile),
                            ),
                          );
                        }
                      },
                      child: const Text('Update fitness goal'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pageBody(String title, String subtitle, List<Widget> children) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 22),
        ...children,
      ],
    );
  }
}

class GoalPlanner extends StatefulWidget {
  const GoalPlanner({super.key, required this.profile});
  final UserProfile profile;

  @override
  State<GoalPlanner> createState() => _GoalPlannerState();
}

class _GoalPlannerState extends State<GoalPlanner> {
  late final TextEditingController _current;
  late final TextEditingController _target;
  late final TextEditingController _weeks;
  late String _goal;
  bool _loading = false;

  bool get _needsScale => _goal == 'weight_loss' || _goal == 'muscle_gain';

  @override
  void initState() {
    super.initState();
    _goal = widget.profile.goal?.goalType ?? 'wellness';
    _current = TextEditingController(
      text: widget.profile.currentWeightKg?.toString() ?? '',
    );
    _target = TextEditingController(
      text: widget.profile.targetWeightKg?.toString() ?? '',
    );
    _weeks = TextEditingController(text: '8');
  }

  @override
  void dispose() {
    _current.dispose();
    _target.dispose();
    _weeks.dispose();
    super.dispose();
  }

  Map<String, dynamic> _body({bool acceptSafer = false}) {
    return {
      'goalType': _goal,
      'currentWeightKg': double.tryParse(_current.text.trim()),
      'targetWeightKg': double.tryParse(_target.text.trim()),
      'timelineWeeks': int.tryParse(_weeks.text.trim()),
      'acceptSafer': acceptSafer,
    };
  }

  Future<void> _submit({bool acceptSafer = false}) async {
    setState(() => _loading = true);
    try {
      final result = await context.read<Session>().api.saveGoal(
        _body(acceptSafer: acceptSafer),
      );
      if (!mounted) return;
      final safety = result['safety'] as Map<String, dynamic>?;
      if (result['needsReview'] == true && safety != null) {
        await showSafetyDialog(
          context,
          title: (safety['title'] ?? 'Your health comes first!') as String,
          message: (safety['message'] ?? '') as String,
          learnMore: safety['learnMore'] as String?,
          canAcceptSafer: safety['canAcceptSafer'] == true,
          onReview: () {},
          onAccept: () => _submit(acceptSafer: true),
        );
        return;
      }
      await context.read<Session>().refresh();
      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        Navigator.pop(context, true);
        messenger.showSnackBar(
          const SnackBar(content: Text('Goal saved. Your dashboard is ready.')),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      final safety = error.safety;
      if (safety != null) {
        await showSafetyDialog(
          context,
          title: (safety['title'] ?? 'Your health comes first!') as String,
          message: error.message,
          learnMore: safety['learnMore'] as String?,
          onReview: () {},
        );
        if (mounted && (_goal == 'weight_loss' || _goal == 'muscle_gain')) {
          final switchGoal = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: GlowColors.ivory,
              title: const Text('Continue without a weight target?'),
              content: const Text(
                'General wellness keeps meal logging and gentle movement available, without a calorie or weight-loss target.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Stay here'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Use wellness'),
                ),
              ],
            ),
          );
          if (switchGoal == true) {
            setState(() => _goal = 'wellness');
            await _submit();
          }
        }
      } else {
        showGlowMessage(context, error.message);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your goal')),
      body: GlowContent(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Text(
              'Smart goal check',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'A pace near 2.0–2.5 kg per month is only a planning range for many healthy adults. It is not a safe target for everyone.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 18),
            ChoiceChips(
              options: const [
                (code: 'weight_loss', name: 'Safe weight loss'),
                (code: 'muscle_gain', name: 'Muscle gain'),
                (code: 'maintenance', name: 'Maintenance'),
                (code: 'wellness', name: 'Wellness'),
              ],
              selected: {_goal},
              onToggle: (code) => setState(() => _goal = code),
            ),
            const SizedBox(height: 18),
            GlowField(
              controller: _current,
              label: 'Current weight (kg)',
              keyboardType: TextInputType.number,
            ),
            if (_needsScale) ...[
              const SizedBox(height: 14),
              GlowField(
                controller: _target,
                label: 'Target weight (kg)',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 14),
              GlowField(
                controller: _weeks,
                label: 'Timeline (weeks)',
                keyboardType: TextInputType.number,
              ),
            ],
            const SizedBox(height: 22),
            GlowButton(
              label: 'Check and save goal',
              loading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SetupFlow(editing: true);
  }
}
