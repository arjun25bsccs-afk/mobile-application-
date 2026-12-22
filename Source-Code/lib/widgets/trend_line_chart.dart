import 'package:material_ui/material_ui.dart';

import '../models/negotiation_models.dart';
import '../services/formatters.dart';

/// Simple, dependency-free line chart for year-over-year median compensation.
class TrendLineChart extends StatelessWidget {
  const TrendLineChart({super.key, required this.data});

  final List<ChartDatum> data;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 190,
          child: CustomPaint(
            painter: _TrendPainter(
              data: data,
              line: scheme.primary,
              fill: scheme.primaryContainer,
              grid: scheme.outlineVariant,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: data
              .map((d) => Text(
                    d.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.data,
    required this.line,
    required this.fill,
    required this.grid,
  });

  final List<ChartDatum> data;
  final Color line;
  final Color fill;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    final padLeft = 44.0;
    final padRight = 16.0;
    final padTop = 22.0;
    final padBottom = 14.0;
    final chartW = size.width - padLeft - padRight;
    final chartH = size.height - padTop - padBottom;

    final values = data.map((d) => d.value).toList();
    final minV = values.reduce((a, b) => a < b ? a : b) * 0.85;
    final maxV = values.reduce((a, b) => a > b ? a : b) * 1.12;
    final span = (maxV - minV).clamp(1.0, 100000.0);

    Offset point(int i) {
      final x = padLeft +
          (data.length == 1 ? chartW / 2 : chartW * i / (data.length - 1));
      final y = padTop + chartH - ((values[i] - minV) / span) * chartH;
      return Offset(x, y);
    }

    final gridPaint = Paint()
      ..color = grid.withValues(alpha: 0.7)
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = padTop + chartH * i / 3;
      canvas.drawLine(Offset(padLeft, y), Offset(size.width - padRight, y), gridPaint);
      final v = maxV - span * i / 3;
      final label = TextPainter(
        text: TextSpan(
          text: Formatters.lpa(v),
          style: const TextStyle(fontSize: 9.5, color: Color(0xFF8A9A98)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(2, y - label.height / 2));
    }

    final points = List.generate(data.length, point);
    final areaPath = Path()
      ..moveTo(points.first.dx, padTop + chartH)
      ..lineTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      areaPath.lineTo(points[i].dx, points[i].dy);
    }
    areaPath
      ..lineTo(points.last.dx, padTop + chartH)
      ..close();
    canvas.drawPath(areaPath, Paint()..color = fill.withValues(alpha: 0.45));

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = line
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 5, Paint()..color = line);
      canvas.drawCircle(points[i], 2.2, Paint()..color = Colors.white);
      final valuePainter = TextPainter(
        text: TextSpan(
          text: Formatters.lpa(values[i]),
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: line,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final tx = (points[i].dx - valuePainter.width / 2)
          .clamp(padLeft, size.width - padRight - valuePainter.width);
      valuePainter.paint(canvas, Offset(tx, (points[i].dy - 20).clamp(0, padTop + chartH)));
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) => oldDelegate.data != data;
}
