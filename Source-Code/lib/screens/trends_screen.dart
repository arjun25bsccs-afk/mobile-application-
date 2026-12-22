import 'package:material_ui/material_ui.dart';

import '../data/seed_entries.dart';
import '../services/benchmark_service.dart';
import '../services/formatters.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/comparison_bar_chart.dart';
import '../widgets/filter_chip_row.dart';
import '../widgets/trend_line_chart.dart';

class TrendsScreen extends StatefulWidget {
  const TrendsScreen({super.key});

  @override
  State<TrendsScreen> createState() => _TrendsScreenState();
}

class _TrendsScreenState extends State<TrendsScreen> {
  String? _role;
  BreakdownGroup _group = BreakdownGroup.experience;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final trendSource = _role == null
        ? controller.allEntries
        : controller.allEntries.where((e) => e.role == _role).toList();
    final trend = BenchmarkService.trendByYear(controller.allEntries, role: _role);
    final nonZero = trend.where((d) => d.value > 0).toList();
    final growth = nonZero.length >= 2
        ? ((nonZero.last.value - nonZero.first.value) / nonZero.first.value) * 100
        : 0.0;
    final breakdown = BenchmarkService.breakdown(trendSource, _group);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Text('Filter by role',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: scheme.onSurfaceVariant)),
        const SizedBox(height: 6),
        FilterChipRow(
          options: <String>['All roles', ...kRoles],
          selected: _role ?? 'All roles',
          onSelected: (v) => setState(() => _role = v == 'All roles' ? null : v),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.show_chart_rounded, size: 18, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text('Median pay over time',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Annual total compensation (₹L) · ${_role ?? 'all roles'}',
                  style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                if (nonZero.length >= 2)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.positive.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${nonZero.first.label} → ${nonZero.last.label}: ${Formatters.signedPercent(growth)} median growth (${Formatters.lpa(nonZero.first.value)} → ${Formatters.lpa(nonZero.last.value)})',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.positive),
                    ),
                  ),
                const SizedBox(height: 8),
                TrendLineChart(data: trend),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Compare by dimension',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Median total compensation for the selected role',
                    style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: BreakdownGroup.values
                      .map((g) => ChoiceChip(
                            label: Text(g.label),
                            selected: _group == g,
                            onSelected: (_) => setState(() => _group = g),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 12),
                ComparisonBarChart(data: breakdown),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Trends reflect anonymized local sample data plus your contributions. Use them as directional context for appraisals and offers.',
          style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
