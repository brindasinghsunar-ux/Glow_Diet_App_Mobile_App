import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../models/models.dart';
import '../../providers/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class WorkoutsScreen extends StatefulWidget {
  const WorkoutsScreen({super.key});

  @override
  State<WorkoutsScreen> createState() => _WorkoutsScreenState();
}

class _WorkoutsScreenState extends State<WorkoutsScreen> {
  List<WorkoutItem> _workouts = [];
  List<WorkoutLogItem> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = context.read<Session>().api;
    try {
      final result = await api.workouts();
      final logs = await api.progress();
      if (mounted) {
        setState(() {
          _workouts = result.workouts;
          _logs = logs.workouts;
          _loading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _loading = false);
      if (mounted) showGlowMessage(context, e.message);
    }
  }

  Future<void> _logWorkout(WorkoutItem w) async {
    try {
      await context.read<Session>().api.logWorkout(
        workoutId: w.id,
        durationMin: w.durationMin,
      );
      if (mounted) _load();
    } on ApiException catch (e) {
      if (mounted) showGlowMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: GlowColors.goldDeep),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Workouts'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Routines'),
              Tab(text: 'Log'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 8),
                if (_workouts.isEmpty) ...[
                  const Center(child: Text('No workouts available.')),
                ] else
                  ..._workouts.map(
                    (w) => GlowCard(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 12),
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
                                      w.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${w.durationMin} min · ${w.difficulty} · ${categoryLabel(w.category)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(color: GlowColors.muted),
                                    ),
                                  ],
                                ),
                              ),
                              if (w.available && !_loggedToday(w))
                                GlowButton(
                                  label: 'Log',
                                  outlined: true,
                                  fullWidth: false,
                                  onPressed: () => _logWorkout(w),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            w.description,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          if (w.warning != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              w.warning!,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: GlowColors.clay),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final e in w.exercises)
                                Chip(
                                  label: Text(
                                    e.substituted
                                        ? '${e.name} (adapted)'
                                        : e.name,
                                  ),
                                  labelStyle: Theme.of(context)
                                      .textTheme
                                      .bodySmall,
                                ),
                            ],
                          ),
                          if (w.exercises.isNotEmpty)
                            ExpansionTile(
                              tilePadding: EdgeInsets.zero,
                              title: const Text('Exercise instructions'),
                              children: [
                                for (final exercise in w.exercises)
                                  ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(exercise.name),
                                    subtitle: Text(
                                      '${exercise.instructions}\n${exercise.durationSec}s work · ${exercise.restSec}s rest',
                                    ),
                                  ),
                              ],
                            ),
                          if (!w.available) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Not available for your injury profile.',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: GlowColors.clay),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 8),
                SectionTitle('Recent workouts'),
                const SizedBox(height: 12),
                if (_logs.isEmpty) ...[
                  const Center(child: Text('No workouts logged yet.')),
                ] else
                  ..._logs.map(
                    (l) => ListTile(
                      leading: const Icon(
                        Icons.fitness_center,
                        color: GlowColors.goldDeep,
                      ),
                      title: Text(l.name),
                      subtitle: Text('${l.durationMin} min · ${l.completedAt}'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool _loggedToday(WorkoutItem workout) {
    final today = todayIso();
    return _logs.any(
      (log) => log.name == workout.name && log.completedAt.startsWith(today),
    );
  }
}
