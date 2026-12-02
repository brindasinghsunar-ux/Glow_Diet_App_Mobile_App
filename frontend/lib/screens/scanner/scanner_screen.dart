import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api_exception.dart';
import '../../models/models.dart';
import '../../providers/session.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  List<FoodItem> _results = [];
  String _message = '';
  bool _loading = false;
  bool _scanned = false;
  final _picker = ImagePicker();
  Uint8List? _photoBytes;

  Future<void> _scan() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image == null) return;
      final photoBytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _loading = true;
        _photoBytes = photoBytes;
        _scanned = false;
      });
      final result = await context.read<Session>().api.scanDemo();
      if (mounted) {
        setState(() {
          _results = result.results;
          _message = result.message;
          _scanned = true;
          _loading = false;
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _loading = false);
      if (mounted) showGlowMessage(context, e.message);
    } on PlatformException catch (error) {
      if (mounted) setState(() => _loading = false);
      if (mounted) {
        showGlowMessage(
          context,
          error.message ?? 'Could not open the photo picker.',
        );
      }
    }
  }

  Future<void> _logFood(FoodItem food) async {
    try {
      await context.read<Session>().api.logMeal({
        'foodItemId': food.foodItemId ?? food.id,
        'mealType': 'snack',
        'servings': 1,
        'source': 'scanner',
      });
      if (mounted) {
        showGlowMessage(context, 'Logged ${food.name}');
        setState(() {
          _scanned = false;
          _results = [];
          _photoBytes = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) showGlowMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food Scanner')),
      body: GlowContent(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 8),
            const GlowLogo(size: 80),
            const SizedBox(height: 16),
            Text(
              'Demo scanner',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose a photo to see clearly labelled demo suggestions. The photo is not analyzed; verify a sample and its nutrition before logging.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: GlowColors.muted),
            ),
            if (_photoBytes != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.memory(
                    _photoBytes!,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            const SizedBox(height: 24),
            if (_loading)
              const Center(
                child: CircularProgressIndicator(color: GlowColors.goldDeep),
              ),
            if (!_loading)
              GlowButton(
                label: _scanned
                    ? 'Choose another photo'
                    : 'Choose photo (demo)',
                onPressed: _scan,
              ),
            if (!_loading && _message.isNotEmpty) _messageCard(),
            if (!_loading && _results.isNotEmpty)
              SectionTitle('Sample matches'),
            if (!_loading && _results.isNotEmpty) const SizedBox(height: 8),
            for (final food in _results) _foodCard(food),
            const SizedBox(height: 24),
            GlowCard(
              color: GlowColors.blush,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Note', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Demo only: no food-recognition model is connected, and the selected photo is not uploaded or analyzed. A provider adapter and privacy review are still required for real image recognition.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _foodCard(FoodItem food) {
    return GlowCard(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 10),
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
          const SizedBox(height: 10),
          GlowButton(
            label: 'Log as snack',
            outlined: true,
            onPressed: () => _logFood(food),
          ),
        ],
      ),
    );
  }

  Widget _messageCard() {
    return GlowCard(
      color: GlowColors.blush,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Result', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(_message, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
