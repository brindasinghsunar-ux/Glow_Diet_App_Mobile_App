import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../models/models.dart';
import '../../providers/session.dart';
import '../coach/coach_screen.dart';
import '../scanner/scanner_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardData? _data;
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_data == null && mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final data = await context.read<Session>().api.dashboard();
      if (mounted) {
        setState(() {
          _data = data;
          _loading = false;
          _loadError = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = e.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: GlowColors.goldDeep),
            const SizedBox(height: 12),
            Text(
              'Loading today’s dashboard...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }
    if (_data == null) {
      return StatusView(
        title: 'Dashboard unavailable',
        message: _loadError ?? 'Your dashboard could not be loaded.',
        action: GlowButton(label: 'Try again', onPressed: _load),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_data!.greeting}, ${_data!.name.trim().split(RegExp(r'\s+')).first}',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _data!.date,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: GlowColors.muted),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Open coach',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CoachScreen()),
                ),
                icon: const Icon(Icons.chat_bubble_outline),
              ),
              IconButton(
                tooltip: 'Open food scanner',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ScannerScreen()),
                ),
                icon: const Icon(Icons.document_scanner_outlined),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GlowCard(
            padding: const EdgeInsets.all(18),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 420;
                final progress = _data!.stepPercent == null
                    ? 0.0
                    : _data!.stepPercent! / 100;
                final ring = RingStat(
                  progress: progress,
                  size: compact ? 104 : 116,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _data!.steps.toString(),
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'steps',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                );
                final details = Column(
                  crossAxisAlignment: compact
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily movement',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _data!.stepTarget == null
                          ? 'Steps logged today'
                          : 'Goal: ${_data!.stepTarget} steps',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: GlowColors.muted),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: GlowColors.line,
                        color: GlowColors.goldDeep,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _data!.stepTarget == null
                          ? 'Set a step goal in your profile to track progress.'
                          : '${(_data!.stepTarget! - _data!.steps).clamp(0, _data!.stepTarget!)} steps to go',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: compact ? TextAlign.center : TextAlign.start,
                    ),
                  ],
                );
                if (compact) {
                  return Column(
                    children: [ring, const SizedBox(height: 14), details],
                  );
                }
                return Row(
                  children: [
                    ring,
                    const SizedBox(width: 20),
                    Expanded(child: details),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle("Today's meals"),
          if (_data!.meals.values.every((logs) => logs.isEmpty))
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: GlowCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.restaurant_outlined,
                      color: GlowColors.goldDeep,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No meals logged today yet. Add a meal in Nutrition to see your daily summary here.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ...['breakfast', 'lunch', 'dinner', 'snack'].map((mealType) {
            final logs = _data!.meals[mealType] ?? [];
            if (logs.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  mealLabel(mealType),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...logs.map((log) => _mealTile(log)),
              ],
            );
          }),
          const SizedBox(height: 24),
          SectionTitle('Recommended workout'),
          if (_data!.workout != null) ...[
            const SizedBox(height: 8),
            GlowCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _data!.workout!.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_data!.workout!.durationMin} min · ${_data!.workout!.difficulty}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: GlowColors.muted),
                            ),
                          ],
                        ),
                      ),
                      if (!_data!.workoutDone)
                        GlowButton(
                          label: 'Log workout',
                          outlined: true,
                          fullWidth: false,
                          onPressed: () async {
                            try {
                              await context.read<Session>().api.logWorkout(
                                workoutId: _data!.workout!.id,
                                durationMin: _data!.workout!.durationMin,
                              );
                              if (mounted) await _load();
                            } on ApiException catch (error) {
                              if (!context.mounted) return;
                              showGlowMessage(context, error.message);
                            }
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _data!.workout!.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (_data!.workout!.warning != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _data!.workout!.warning!,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: GlowColors.clay),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: _data!.workout!.exercises
                        .map(
                          (ex) => Chip(
                            label: Text(
                              ex.substituted
                                  ? '${ex.name} (replaces ${ex.replaced ?? 'exercise'})'
                                  : ex.name,
                            ),
                            labelStyle: Theme.of(context).textTheme.bodySmall,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ] else ...[
            const StatusView(
              title: 'No workout available',
              message: 'Try logging your profile first so we can recommend a safe workout.',
            ),
          ],
          if (_data!.workoutDone)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Workout logged today ✓',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: GlowColors.sage),
              ),
            ),
          const SizedBox(height: 24),
          SectionTitle('Macros'),
          const SizedBox(height: 8),
          GlowCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(
              children: [
                MacroBar(
                  label: 'Calories',
                  consumed: _data!.calories.consumed,
                  target: _data!.calories.target,
                  color: GlowColors.clay,
                  unit: 'kcal',
                ),
                MacroBar(
                  label: 'Protein',
                  consumed: _data!.protein.consumed,
                  target: _data!.protein.target,
                  color: GlowColors.sage,
                ),
                MacroBar(
                  label: 'Carbs',
                  consumed: _data!.carbs.consumed,
                  target: _data!.carbs.target,
                  color: GlowColors.goldDeep,
                ),
                MacroBar(
                  label: 'Fiber',
                  consumed: _data!.fiber.consumed,
                  target: _data!.fiber.target,
                  color: GlowColors.gold,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle('Streak & motivation'),
          const SizedBox(height: 8),
          GlowCard(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: GlowColors.pastel,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _data!.streak.toString(),
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'day streak',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _data!.motivation,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (_data!.reminders.isNotEmpty) ...[
            SectionTitle('Reminders'),
            const SizedBox(height: 8),
            for (final reminder in _data!.reminders)
              GlowCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.notifications_outlined,
                      size: 20,
                      color: GlowColors.muted,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            reminder['title'] ?? '',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            reminder['body'] ?? '',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _mealTile(MealLog log) {
    return GlowCard(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.name,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  '${log.calories.toStringAsFixed(0)} kcal · ${log.proteinG.toStringAsFixed(1)} g protein · '
                  '${log.carbsG.toStringAsFixed(1)} g carbs · ${log.fiberG.toStringAsFixed(1)} g fiber',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: GlowColors.muted),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: GlowColors.clay),
            onPressed: () async {
              try {
                await context.read<Session>().api.deleteMealLog(log.id);
                if (mounted) await _load();
              } on ApiException catch (error) {
                if (mounted) showGlowMessage(context, error.message);
              }
            },
          ),
        ],
      ),
    );
  }
}
