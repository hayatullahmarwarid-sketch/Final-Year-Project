import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../core/theme/app_theme.dart';
import '../data/models/app_models.dart';

class PublicFrame extends StatelessWidget {
  const PublicFrame({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 540) {
          return child;
        }

        final height = MediaQuery.of(context).size.height - 32;
        return ColoredBox(
          color: const Color(0xFFE9EFE9),
          child: Center(
            child: Container(
              width: 430,
              height: height.clamp(760, 980).toDouble(),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x16000000),
                    blurRadius: 40,
                    offset: Offset(0, 16),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null || trailing != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (title != null)
                          Text(title!, style: Theme.of(context).textTheme.titleMedium),
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              subtitle!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              const SizedBox(height: 16),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5ECE6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 16),
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );

    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: content,
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentRoute,
  });

  final String currentRoute;

  @override
  Widget build(BuildContext context) {
    const items = <(String route, String label, IconData icon)>[
      (AppRoutes.home, 'Home', Icons.home_rounded),
      (AppRoutes.decrees, 'Decrees', Icons.gavel_rounded),
      (AppRoutes.exams, 'Exams', Icons.fact_check_rounded),
      (AppRoutes.certificates, 'Certificates', Icons.workspace_premium_rounded),
      (AppRoutes.profile, 'Profile', Icons.person_rounded),
    ];

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE8EDE8))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((item) {
              final selected = currentRoute == item.$1;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    if (currentRoute == item.$1) return;
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      item.$1,
                      (route) => false,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.$3,
                          color: selected ? AppTheme.primary : const Color(0xFF92A094),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.$2,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: selected
                                    ? AppTheme.primary
                                    : const Color(0xFF92A094),
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.controller,
    required this.hintText,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  controller.clear();
                  onChanged?.call('');
                },
                icon: const Icon(Icons.close_rounded),
              ),
      ),
    );
  }
}

class ScoreRing extends StatelessWidget {
  const ScoreRing({
    super.key,
    required this.score,
    required this.color,
  });

  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 136,
      height: 136,
      child: CustomPaint(
        painter: _RingPainter(
          score: score / 100,
          color: color,
        ),
        child: Center(
          child: Text(
            '$score%',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color,
                ),
          ),
        ),
      ),
    );
  }
}

class SimpleLineChart extends StatelessWidget {
  const SimpleLineChart({
    super.key,
    required this.points,
    this.primary = AppTheme.primary,
    this.secondary = AppTheme.gold,
  });

  final List<ProgressPoint> points;
  final Color primary;
  final Color secondary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: CustomPaint(
        painter: _LineChartPainter(
          points: points,
          primary: primary,
          secondary: secondary,
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppTheme.primary.withOpacity(0.08),
              child: Icon(icon, color: AppTheme.primary),
            ),
            const SizedBox(height: 16),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

Color colorFromHex(String value) {
  final normalized = value.trim();
  if (normalized.startsWith('0x') || normalized.startsWith('0X')) {
    return Color(int.parse(normalized.substring(2), radix: 16));
  }
  if (normalized.startsWith('#')) {
    final hex = normalized.substring(1);
    return Color(int.parse(hex.length == 6 ? 'FF$hex' : hex, radix: 16));
  }
  return Color(int.parse(normalized));
}

IconData iconFromName(String name) {
  switch (name) {
    case 'visibility':
      return Icons.visibility_rounded;
    case 'school':
      return Icons.school_rounded;
    case 'workspace_premium':
      return Icons.workspace_premium_rounded;
    case 'bookmark':
      return Icons.bookmark_rounded;
    case 'description':
      return Icons.description_rounded;
    case 'rule':
      return Icons.rule_rounded;
    default:
      return Icons.circle_rounded;
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.score,
    required this.color,
  });

  final double score;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 10.0;
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    final backgroundPaint = Paint()
      ..color = const Color(0xFFE8EEE8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    final foregroundPaint = Paint()
      ..shader = LinearGradient(
        colors: [color.withOpacity(0.75), color],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * score,
      false,
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return score != oldDelegate.score || color != oldDelegate.color;
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.primary,
    required this.secondary,
  });

  final List<ProgressPoint> points;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    const padding = EdgeInsets.fromLTRB(12, 16, 12, 28);
    final chartRect = Rect.fromLTWH(
      padding.left,
      padding.top,
      size.width - padding.horizontal,
      size.height - padding.vertical,
    );

    final maxY = points
            .map((point) => math.max(point.primary, point.secondary))
            .fold<double>(0, math.max) +
        4;

    final gridPaint = Paint()
      ..color = const Color(0xFFE5ECE6)
      ..strokeWidth = 1;

    for (var step = 0; step < 4; step++) {
      final dy = chartRect.top + chartRect.height * (step / 3);
      canvas.drawLine(
        Offset(chartRect.left, dy),
        Offset(chartRect.right, dy),
        gridPaint,
      );
    }

    void drawSeries(Color color, double Function(ProgressPoint point) valueOf) {
      final path = Path();
      for (var index = 0; index < points.length; index++) {
        final x = chartRect.left + chartRect.width * index / (points.length - 1);
        final y = chartRect.bottom -
            (valueOf(points[index]) / maxY) * chartRect.height;
        if (index == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(path, paint);
    }

    drawSeries(primary, (point) => point.primary);
    drawSeries(secondary, (point) => point.secondary);

    const labelStyle = TextStyle(
      color: Color(0xFF7D897F),
      fontSize: 10,
    );
    for (var index = 0; index < points.length; index++) {
      final x = chartRect.left + chartRect.width * index / (points.length - 1);
      final painter = TextPainter(
        text: TextSpan(text: points[index].label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 30);
      painter.paint(
        canvas,
        Offset(x - painter.width / 2, size.height - painter.height - 4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary;
  }
}
