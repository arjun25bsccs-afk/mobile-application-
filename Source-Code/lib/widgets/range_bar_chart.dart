import 'package:material_ui/material_ui.dart';

import '../models/market_stats.dart';
import '../services/formatters.dart';

/// P25 / P50 / P75 / P90 market range bar with the user's compensation marker.
class RangeBarChart extends StatelessWidget {
  const RangeBarChart({super.key, required this.stats});

  final MarketStats stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final low = stats.min;
    final high = stats.max;
    final span = (high - low).clamp(1.0, 10000.0);

    double pos(double value) => ((value - low) / span).clamp(0.0, 1.0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 96,
          child: CustomPaint(
            painter: _RangePainter(
              p25: pos(stats.p25),
              p50: pos(stats.median),
              p75: pos(stats.p75),
              p90: pos(stats.p90),
              user: pos(stats.userCompensation),
              primary: scheme.primary,
              primaryContainer: scheme.primaryContainer,
              outline: scheme.outlineVariant,
              surface: scheme.surface,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _Tick(label: 'Min', value: Formatters.lpa(stats.min)),
            _Tick(label: 'P25', value: Formatters.lpa(stats.p25)),
            _Tick(label: 'Median', value: Formatters.lpa(stats.median), strong: true),
            _Tick(label: 'P75', value: Formatters.lpa(stats.p75)),
            _Tick(label: 'P90', value: Formatters.lpa(stats.p90)),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(Icons.bookmark_rounded, size: 16, color: scheme.onPrimaryContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'You: ${Formatters.lpaFull(stats.userCompensation)} · ${Formatters.percentile(stats.userPercentile)} percentile',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tick extends StatelessWidget {
  const _Tick({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final color = strong
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 11,
                fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                color: color)),
        const SizedBox(height: 1),
        Text(label,
            style: TextStyle(
                fontSize: 9.5,
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }
}

class _RangePainter extends CustomPainter {
  _RangePainter({
    required this.p25,
    required this.p50,
    required this.p75,
    required this.p90,
    required this.user,
    required this.primary,
    required this.primaryContainer,
    required this.outline,
    required this.surface,
  });

  final double p25;
  final double p50;
  final double p75;
  final double p90;
  final double user;
  final Color primary;
  final Color primaryContainer;
  final Color outline;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final trackY = size.height * 0.52;
    final trackHeight = 14.0;
    final left = 8.0;
    final right = size.width - 8.0;
    final width = right - left;
    double x(double f) => left + width * f;

    final trackRrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, trackY - trackHeight / 2, width, trackHeight),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      trackRrect,
      Paint()..color = outline.withValues(alpha: 0.55),
    );

    final iqrRrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x(p25), trackY - trackHeight / 2, x(p75) - x(p25), trackHeight),
      const Radius.circular(8),
    );
    canvas.drawRRect(iqrRrect, Paint()..color = primaryContainer);

    final midRect = Rect.fromLTWH(x(p50) - 1.5, trackY - trackHeight / 2 - 4, 3, trackHeight + 8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(midRect, const Radius.circular(2)),
      Paint()..color = primary,
    );

    for (final stop in <double>[p25, p75, p90]) {
      canvas.drawLine(
        Offset(x(stop), trackY - trackHeight / 2 - 3),
        Offset(x(stop), trackY + trackHeight / 2 + 3),
        Paint()
          ..color = primary.withValues(alpha: 0.55)
          ..strokeWidth = 1.5,
      );
    }

    // User marker: pin + label above the bar.
    final ux = x(user);
    canvas.drawLine(
      Offset(ux, 12),
      Offset(ux, trackY - trackHeight / 2 - 2),
      Paint()
        ..color = primary
        ..strokeWidth = 2,
    );
    final marker = RRect.fromRectAndRadius(
      Rect.fromLTWH(ux - 5, trackY - trackHeight / 2 - 8, 10, 10),
      const Radius.circular(5),
    );
    canvas.drawRRect(marker, Paint()..color = primary);
    canvas.drawCircle(
      Offset(ux, trackY - trackHeight / 2 - 3),
      2,
      Paint()..color = surface,
    );

    final labelPainter = TextPainter(
      text: TextSpan(
        text: 'YOU',
        style: TextStyle(
          color: primary,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final labelX = (ux - labelPainter.width / 2).clamp(left, right - labelPainter.width);
    labelPainter.paint(canvas, Offset(labelX, 0));
  }

  @override
  bool shouldRepaint(covariant _RangePainter oldDelegate) =>
      oldDelegate.p25 != p25 ||
      oldDelegate.p50 != p50 ||
      oldDelegate.p75 != p75 ||
      oldDelegate.p90 != p90 ||
      oldDelegate.user != user ||
      oldDelegate.primary != primary;
}
