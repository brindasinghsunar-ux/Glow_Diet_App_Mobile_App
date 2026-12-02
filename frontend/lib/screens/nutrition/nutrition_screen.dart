import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../models/models.dart';
import '../../providers/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  String _mealType = 'lunch';
  List<FoodItem> _meals = [];
  List<FoodItem> _foods = [];
  bool _loading = true;
  String _search = '';
  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final api = context.read<Session>().api;
    try {
      final result = await api.meals(mealType: _mealType);
      final foods = await api.foods(query: _search, mealType: _mealType);
      if (mounted) {
        setState(() {
          _meals = result.meals;
          _foods = foods;
          _loading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _loading = false);
      if (mounted) showGlowMessage(context, e.message);
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _logFood(FoodItem food) async {
    try {
      await context.read<Session>().api.logMeal({
        'foodItemId': food.foodItemId ?? food.id,
        'mealType': _mealType,
        'servings': 1,
      });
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

    return Scaffold(
      appBar: AppBar(title: const Text('Nutrition')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          GlowCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose a meal',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final mealType in [
                      'breakfast',
                      'lunch',
                      'dinner',
                      'snack',
                    ])
                      FilterChip(
                        label: Text(mealLabel(mealType)),
                        selected: _mealType == mealType,
                        onSelected: (_) {
                          setState(() => _mealType = mealType);
                          _load();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GlowCard(
            padding: const EdgeInsets.all(14),
            child: GlowField(
              controller: _searchController,
              label: 'Search foods',
              hint: 'Search by name...',
              onChanged: (value) {
                _search = value;
                _searchDebounce?.cancel();
                _searchDebounce = Timer(
                  const Duration(milliseconds: 300),
                  _load,
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          SectionTitle('Recommended for ${mealLabel(_mealType).toLowerCase()}'),
          const SizedBox(height: 12),
          if (_meals.isEmpty)
            const StatusView(
              title: 'No recommendations',
              message: 'No meals match your current dietary preferences and allergies.',
            )
          else
            ..._meals.map(_foodRow),
          const SizedBox(height: 24),
          SectionTitle('All foods'),
          const SizedBox(height: 12),
          if (_foods.isEmpty)
            StatusView(
              title: 'No foods found',
              message: _search.isEmpty
                  ? 'There are no foods available right now.'
                  : 'Try another food name or clear your search.',
            )
          else
            ..._foods.map(_foodRow),
        ],
      ),
    );
  }

  Widget _foodRow(FoodItem food) {
    return GlowCard(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  food.description,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: GlowColors.muted),
                ),
                const SizedBox(height: 8),
                Text(
                  '${food.calories.toStringAsFixed(0)} kcal · ${food.proteinG.toStringAsFixed(1)} g protein · '
                  '${food.carbsG.toStringAsFixed(1)} g carbs · ${food.fiberG.toStringAsFixed(1)} g fiber',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: GlowColors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GlowButton(
            label: 'Log',
            outlined: true,
            fullWidth: false,
            onPressed: () => _logFood(food),
          ),
        ],
      ),
    );
  }
}
