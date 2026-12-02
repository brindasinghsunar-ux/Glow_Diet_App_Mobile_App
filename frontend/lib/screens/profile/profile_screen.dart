import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../models/models.dart';
import '../../providers/session.dart';
import '../onboarding/setup_flow.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _user;
  UserSettings? _settings;
  bool _loading = true;
  bool _savingSettings = false;
  bool _checkingOut = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final user = await context.read<Session>().api.me();
      if (mounted) {
        setState(() {
          _user = user;
          _settings = user.settings;
          _loading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _loading = false);
      if (mounted) showGlowMessage(context, e.message);
    }
  }

  Future<void> _updateSetting(String key, bool value) async {
    final settings = _settings;
    if (settings == null || _savingSettings) return;
    final body = settings.toJson()..[key] = value;
    setState(() => _savingSettings = true);
    try {
      final updated = await context.read<Session>().api.updateSettings(body);
      if (mounted) setState(() => _settings = updated);
    } on ApiException catch (error) {
      if (mounted) showGlowMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _savingSettings = false);
    }
  }

  Future<void> _checkout(String plan) async {
    setState(() => _checkingOut = true);
    try {
      final result = await context.read<Session>().api.demoCheckout(
        plan: plan,
        paymentMethod: plan == 'monthly' ? 'demo_card' : null,
      );
      if (!mounted) return;
      showGlowMessage(context, result.message);
      await _load();
    } on ApiException catch (error) {
      if (mounted) showGlowMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _checkingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: GlowColors.goldDeep),
      );
    }
    if (_user == null) {
      return const Center(child: Text('Unable to load profile.'));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 8),
          Center(
            child: Column(
              children: [
                const GlowLogo(size: 64),
                const SizedBox(height: 12),
                Text(
                  _user!.fullName,
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  _user!.email,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: GlowColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle('Account'),
          const SizedBox(height: 8),
          GlowCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _infoRow(
                  'Member since',
                  _user!.createdAt.isEmpty
                      ? 'Unknown'
                      : _user!.createdAt.split('T').first,
                ),
                _infoRow(
                  'Onboarding',
                  _user!.onboardingComplete ? 'Complete' : 'Not complete',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle('Health profile'),
          const SizedBox(height: 8),
          GlowCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (_user!.age != null) _infoRow('Age', '${_user!.age}'),
                if (_user!.gender != null) _infoRow('Gender', _user!.gender!),
                if (_user!.heightCm != null)
                  _infoRow('Height', '${_user!.heightCm} cm'),
                if (_user!.currentWeightKg != null)
                  _infoRow('Current weight', '${_user!.currentWeightKg} kg'),
                if (_user!.targetWeightKg != null)
                  _infoRow('Target weight', '${_user!.targetWeightKg} kg'),
                _infoRow('Activity level', _user!.activityLevel ?? 'Not set'),
                _infoRow('Dietary preference', _user!.dietaryPreference),
                _infoRow('Budget preference', _user!.budgetPreference),
                if (_user!.healthConditions.isNotEmpty)
                  _infoRow('Health conditions', _user!.healthConditions),
                if (_user!.otherAllergies.isNotEmpty)
                  _infoRow('Other allergies', _user!.otherAllergies),
                if (_user!.otherInjuries.isNotEmpty)
                  _infoRow('Other injuries', _user!.otherInjuries),
                if (_user!.allergies.isNotEmpty)
                  _infoRow('Allergies', _user!.allergies.join(', ')),
                if (_user!.injuries.isNotEmpty)
                  _infoRow('Injuries', _user!.injuries.join(', ')),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle('Preferences'),
          const SizedBox(height: 8),
          if (_settings != null)
            GlowCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Meal reminders'),
                    value: _settings!.notifyMeals,
                    onChanged: _savingSettings
                        ? null
                        : (value) => _updateSetting('notifyMeals', value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Workout reminders'),
                    value: _settings!.notifyWorkouts,
                    onChanged: _savingSettings
                        ? null
                        : (value) => _updateSetting('notifyWorkouts', value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Motivation reminders'),
                    value: _settings!.notifyMotivation,
                    onChanged: _savingSettings
                        ? null
                        : (value) => _updateSetting('notifyMotivation', value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Share anonymous analytics'),
                    value: _settings!.shareAnalytics,
                    onChanged: _savingSettings
                        ? null
                        : (value) => _updateSetting('shareAnalytics', value),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          SectionTitle('Subscription'),
          const SizedBox(height: 8),
          GlowCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Plan',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: GlowColors.muted),
                    ),
                    Text(
                      _user!.subscription.plan ?? 'None',
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Status',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: GlowColors.muted),
                    ),
                    Text(
                      _user!.subscription.status,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Demo',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: GlowColors.muted),
                    ),
                    Text(
                      _user!.subscription.isDemo ? 'Yes' : 'No',
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Checkout is a demo only. No payment is taken.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          GlowButton(
            label: 'Start demo free trial',
            outlined: true,
            loading: _checkingOut,
            onPressed: _checkingOut ? null : () => _checkout('trial'),
          ),
          const SizedBox(height: 8),
          GlowButton(
            label: 'Test demo monthly checkout',
            outlined: true,
            loading: _checkingOut,
            onPressed: _checkingOut ? null : () => _checkout('monthly'),
          ),
          const SizedBox(height: 24),
          GlowButton(
            label: 'Update profile & goal',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SetupFlow(editing: true),
                ),
              );
              if (mounted) await _load();
            },
          ),
          const SizedBox(height: 12),
          GlowButton(
            label: 'Log out',
            outlined: true,
            onPressed: () async {
              await context.read<Session>().logout();
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            '$label:',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: GlowColors.muted),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
