import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class GlowLogo extends StatelessWidget {
  const GlowLogo({super.key, this.size = 92});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: GlowColors.card,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: GlowColors.gold.withValues(alpha: 0.28),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: CustomPaint(painter: _MarkPainter()),
    );
  }
}

class GlowContent extends StatelessWidget {
  const GlowContent({super.key, required this.child, this.maxWidth = 960});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final sun = Paint()..color = GlowColors.pastel;
    canvas.drawCircle(center.translate(0, 2), size.width * 0.28, sun);
    final gold = Paint()
      ..color = GlowColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.035
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: size.width * 0.34),
      -0.6,
      2.4,
      false,
      gold,
    );
    final leaf = Path()
      ..moveTo(center.dx + size.width * 0.02, center.dy + size.height * 0.02)
      ..quadraticBezierTo(
        center.dx + size.width * 0.18,
        center.dy - size.height * 0.02,
        center.dx + size.width * 0.08,
        center.dy - size.height * 0.2,
      )
      ..quadraticBezierTo(
        center.dx - size.width * 0.02,
        center.dy - size.height * 0.02,
        center.dx + size.width * 0.02,
        center.dy + size.height * 0.02,
      );
    canvas.drawPath(leaf, Paint()..color = GlowColors.sage);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class GlowCard extends StatelessWidget {
  const GlowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
    this.margin = EdgeInsets.zero,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final EdgeInsets margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: Material(
        color: color ?? GlowColors.card,
        elevation: 3,
        shadowColor: const Color(0x14000000),
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding,
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

class GlowButton extends StatelessWidget {
  const GlowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.outlined = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool outlined;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: GlowColors.ink,
            ),
          )
        : Text(label);
    if (outlined) {
      return SizedBox(
        width: fullWidth ? double.infinity : null,
        height: 54,
        child: OutlinedButton(
          onPressed: loading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: GlowColors.ink,
            side: const BorderSide(color: GlowColors.gold, width: 1.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            textStyle: Theme.of(context).textTheme.labelLarge,
          ),
          child: child,
        ),
      );
    }
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 54,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: GlowColors.pastel,
          foregroundColor: GlowColors.ink,
          disabledBackgroundColor: GlowColors.pastel.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: Theme.of(context).textTheme.labelLarge,
        ),
        child: child,
      ),
    );
  }
}

class GlowField extends StatelessWidget {
  const GlowField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.suffix,
    this.validator,
    this.maxLines = 1,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          maxLines: obscure ? 1 : maxLines,
          onChanged: onChanged,
          validator: validator,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: GlowColors.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: GlowColors.muted),
            filled: true,
            fillColor: GlowColors.ivory,
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: GlowColors.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: GlowColors.gold, width: 1.4),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: GlowColors.clay),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: GlowColors.clay),
            ),
          ),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.headlineSmall),
        ),
        ?trailing,
      ],
    );
  }
}

class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.title,
    required this.message,
    this.action,
    this.loading = false,
  });
  final String title;
  final String message;
  final Widget? action;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(color: GlowColors.goldDeep),
      );
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const GlowLogo(size: 72),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}

class ChoiceChips extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.multi = false,
  });

  final List<({String code, String name})> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final bool multi;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(option.name),
            selected: selected.contains(option.code),
            showCheckmark: false,
            selectedColor: GlowColors.pastel,
            backgroundColor: GlowColors.card,
            side: BorderSide(
              color: selected.contains(option.code)
                  ? GlowColors.gold
                  : GlowColors.line,
            ),
            labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: GlowColors.ink,
              fontWeight: selected.contains(option.code)
                  ? FontWeight.w800
                  : FontWeight.w600,
            ),
            onSelected: (_) => onToggle(option.code),
          ),
      ],
    );
  }
}

class MacroBar extends StatelessWidget {
  const MacroBar({
    super.key,
    required this.label,
    required this.consumed,
    this.target,
    required this.color,
    this.unit = 'g',
  });
  final String label;
  final double consumed;
  final double? target;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final progress = target == null || target == 0
        ? 0.0
        : (consumed / target!).clamp(0.0, 1.0);
    final remaining = target == null
        ? null
        : (target! - consumed).clamp(0, target!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text(
                target == null
                    ? '${consumed.toStringAsFixed(0)} $unit logged'
                    : '${consumed.toStringAsFixed(0)} / ${target!.toStringAsFixed(0)} $unit',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: GlowColors.line,
              color: color,
            ),
          ),
          if (remaining != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${remaining.toStringAsFixed(0)} $unit remaining',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

class RingStat extends StatelessWidget {
  const RingStat({
    super.key,
    required this.progress,
    required this.child,
    this.size = 116,
  });
  final double progress;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(progress.clamp(0, 1)),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = size.width * 0.09;
    final arc = Rect.fromCircle(
      center: rect.center,
      radius: size.width / 2 - stroke,
    );
    final track = Paint()
      ..color = GlowColors.line
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final value = Paint()
      ..color = GlowColors.gold
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(arc, -1.5708, 6.2832, false, track);
    canvas.drawArc(arc, -1.5708, 6.2832 * progress, false, value);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    this.color = GlowColors.goldDeep,
  });
  final List<double> values;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      width: double.infinity,
      child: CustomPaint(painter: _SparkPainter(values, color)),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter(this.values, this.color);
  final List<double> values;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) {
      final paint = Paint()..color = color;
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), 5, paint);
      return;
    }
    final minV = values.reduce((a, b) => a < b ? a : b);
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final span = (maxV - minV).abs() < 0.01 ? 1.0 : maxV - minV;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y =
          size.height - 12 - ((values[i] - minV) / span) * (size.height - 24);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.12));
  }

  @override
  bool shouldRepaint(covariant _SparkPainter oldDelegate) =>
      oldDelegate.values != values;
}

class GlowNavBar extends StatelessWidget {
  const GlowNavBar({super.key, required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    (Icons.wb_sunny_outlined, 'Today'),
    (Icons.restaurant_outlined, 'Nutrition'),
    (Icons.self_improvement, 'Workouts'),
    (Icons.insights_outlined, 'Progress'),
    (Icons.person_outline, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: GlowColors.card,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++)
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: index == i ? GlowColors.pastel : Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _items[i].$1,
                        size: 22,
                        color: index == i ? GlowColors.ink : GlowColors.muted,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _items[i].$2,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 10.5,
                          fontWeight: index == i
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: index == i ? GlowColors.ink : GlowColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

void showGlowMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

Future<void> showSafetyDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? learnMore,
  bool canAcceptSafer = false,
  required VoidCallback onReview,
  VoidCallback? onAccept,
}) {
  return showDialog<void>(
    context: context,
    builder: (context) {
      return AlertDialog(
        backgroundColor: GlowColors.ivory,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: Theme.of(context).textTheme.headlineSmall),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: Theme.of(context).textTheme.bodyLarge),
              if (learnMore != null) ...[
                const SizedBox(height: 12),
                Text(learnMore, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onReview();
            },
            child: const Text('Review my goal'),
          ),
          if (canAcceptSafer && onAccept != null)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                onAccept();
              },
              child: const Text('Accept safer goal'),
            ),
        ],
      );
    },
  );
}
