import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../models/models.dart';
import '../../providers/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  ProgressSnapshot? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await context.read<Session>().api.progress();
      if (mounted) {
        setState(() {
          _data = data;
          _loading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _loading = false);
      if (mounted) showGlowMessage(context, e.message);
    }
  }

  Future<void> _promptLog({required bool weight}) async {
    final controller = TextEditingController();
    try {
      final value = await showDialog<String>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(weight ? 'Log weight' : 'Log steps'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: weight ? 'Weight in kg' : 'Step count',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, controller.text.trim()),
              child: const Text('Save'),
            ),
          ],
        ),
      );
      if (value == null || !mounted) return;

      final api = context.read<Session>().api;
      if (weight) {
        final parsed = double.tryParse(value);
        if (parsed == null || parsed < 30 || parsed > 300) {
          showGlowMessage(context, 'Enter a weight between 30 and 300 kg.');
          return;
        }
        await api.logWeight(parsed, todayIso());
      } else {
        final parsed = int.tryParse(value);
        if (parsed == null || parsed < 0 || parsed > 100000) {
          showGlowMessage(context, 'Enter a step count between 0 and 100000.');
          return;
        }
        await api.logSteps(parsed, todayIso());
      }
      if (mounted) await _load();
    } on ApiException catch (error) {
      if (mounted) showGlowMessage(context, error.message);
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: GlowColors.goldDeep),
      );
    }
    if (_data == null) {
      return const Center(child: Text('Unable to load progress.'));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 8),
          SectionTitle('Weight'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GlowButton(
                  label: 'Log weight',
                  outlined: true,
                  onPressed: () => _promptLog(weight: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GlowButton(
                  label: 'Log steps',
                  outlined: true,
                  onPressed: () => _promptLog(weight: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth < 560
                  ? constraints.maxWidth
                  : (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: width,
                    child: _summaryCard(
                      title: 'Current weight',
                      value: _data!.latestWeightKg == null
                          ? 'Not logged yet'
                          : '${_data!.latestWeightKg!.toStringAsFixed(1)} kg',
                      detail: _data!.latestWeightKg == null
                          ? 'Log a measurement to start your trend.'
                          : 'Latest measurement',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _summaryCard(
                      title: 'Goal progress',
                      value: _data!.goal == null
                          ? 'Not set'
                          : goalLabel(_data!.goal!.goalType),
                      detail: 'Streak: ${_data!.streak} days',
                      progress: _data!.goalPercent?.toDouble(),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          SectionTitle('Weight history'),
          const SizedBox(height: 8),
          if (_data!.weightLogs.isEmpty)
            _historyEmpty(
              Icons.monitor_weight_outlined,
              'No weight entries yet.',
            )
          else
            GlowCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Sparkline(
                    values: _data!.weightLogs.map((w) => w.weightKg).toList(),
                  ),
                  const Divider(height: 20),
                  for (final weight in _data!.weightLogs.reversed)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.monitor_weight,
                        color: GlowColors.goldDeep,
                      ),
                      title: Text('${weight.weightKg.toStringAsFixed(1)} kg'),
                      subtitle: Text(weight.loggedOn),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          SectionTitle('Steps (last 30 days)'),
          const SizedBox(height: 8),
          if (_data!.steps.isEmpty)
            _historyEmpty(Icons.directions_walk, 'No step entries yet.')
          else
            GlowCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Sparkline(
                    values: _data!.steps
                        .map((s) => s.steps.toDouble())
                        .toList(),
                  ),
                  const Divider(height: 20),
                  for (final step in _data!.steps.reversed)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.directions_walk,
                        color: GlowColors.sage,
                      ),
                      title: Text('${step.steps} steps'),
                      subtitle: Text(step.loggedOn),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          SectionTitle('Nutrition (last 14 days)'),
          const SizedBox(height: 8),
          if (_data!.nutrition.isEmpty)
            _historyEmpty(
              Icons.restaurant_outlined,
              'No nutrition entries yet.',
            )
          else
            GlowCard(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  for (final entry in _data!.nutrition.reversed)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.restaurant,
                        color: GlowColors.clay,
                      ),
                      title: Text('${entry.calories.toStringAsFixed(0)} kcal'),
                      subtitle: Text(
                        '${entry.proteinG.toStringAsFixed(1)} g protein · ${entry.day}',
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required String detail,
    double? progress,
  }) {
    return GlowCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: GlowColors.muted),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          if (progress != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: (progress / 100).clamp(0, 1),
                minHeight: 6,
                backgroundColor: GlowColors.line,
                color: GlowColors.goldDeep,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            progress == null
                ? detail
                : '${progress.toStringAsFixed(0)}% · $detail',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _historyEmpty(IconData icon, String message) {
    return GlowCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: GlowColors.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
