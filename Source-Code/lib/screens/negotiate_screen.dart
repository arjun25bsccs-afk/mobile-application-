import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/negotiation_content.dart';
import '../models/market_stats.dart';
import '../models/negotiation_models.dart';
import '../models/user_profile.dart';
import '../services/formatters.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_metric_card.dart';

class NegotiateScreen extends StatefulWidget {
  const NegotiateScreen({super.key});

  @override
  State<NegotiateScreen> createState() => _NegotiateScreenState();
}

class _NegotiateScreenState extends State<NegotiateScreen> {
  double _askMultiplier = 1.10;
  String? _copiedId;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final stats = controller.stats;
    final profile = controller.profile;
    final scheme = Theme.of(context).colorScheme;
    final band = stats?.standingBand ?? StandingBand.p25ToP50;
    final tips = tipsForBand(band);
    final anchor = stats?.median ?? profile.totalCompensation;
    final target = anchor * _askMultiplier;
    final checklist = controller.checklist;
    final done = checklist.where((c) => c.isDone).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.calculate_outlined, size: 18, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text('Target ask calculator',
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Anchored to your market cohort: ${controller.cohort.scope}.',
                  style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.35,
                  children: [
                    StatMetricCard(
                      label: 'P50 median',
                      value: Formatters.lpa(stats?.median ?? anchor),
                    ),
                    StatMetricCard(
                      label: 'P75 upper',
                      value: Formatters.lpa(stats?.p75 ?? anchor * 1.18),
                    ),
                    StatMetricCard(
                      label: 'P90 stretch',
                      value: Formatters.lpa(stats?.p90 ?? anchor * 1.35),
                      accent: AppColors.positive,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Ask above market median',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    Text(Formatters.percent((_askMultiplier - 1) * 100, digits: 0),
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800, color: scheme.primary)),
                  ],
                ),
                Slider(
                  value: _askMultiplier,
                  min: 0.90,
                  max: 1.40,
                  divisions: 10,
                  label: Formatters.lpa(target),
                  onChanged: (v) => setState(() => _askMultiplier = v),
                ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SUGGESTED TARGET',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                  color: scheme.onPrimaryContainer)),
                          const SizedBox(height: 4),
                          Text(Formatters.lpaFull(target),
                              style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: scheme.onPrimaryContainer)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('vs your current',
                              style: TextStyle(fontSize: 10.5, color: scheme.onSurfaceVariant)),
                          Text(
                            profile.totalCompensation == 0
                                ? '—'
                                : Formatters.signedLpa(target - profile.totalCompensation),
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: (target - profile.totalCompensation) >= 0
                                    ? AppColors.positive
                                    : AppColors.caution),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(Icons.lightbulb_outline, size: 18, color: scheme.primary),
            const SizedBox(width: 8),
            Text('Tips for your standing',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: scheme.secondaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(band.label,
                  style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSecondaryContainer)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...tips.map((tip) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tip.tag.toUpperCase(),
                          style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: scheme.primary)),
                      const SizedBox(height: 4),
                      Text(tip.title,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 5),
                      Text(tip.body,
                          style: TextStyle(
                              fontSize: 12.5, height: 1.45, color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
              ),
            )),
        const SizedBox(height: 6),
        Text('Scripts you can copy & personalize',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        ...kNegotiationScripts.map((script) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _ScriptCard(
                script: script,
                text: _fillScript(script.body, stats, profile, target),
                copied: _copiedId == script.id,
                onCopy: (text) async {
                  await Clipboard.setData(ClipboardData(text: text));
                  if (!mounted) return;
                  setState(() => _copiedId = script.id);
                },
              ),
            )),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.checklist_rounded, size: 18, color: scheme.primary),
            const SizedBox(width: 8),
            Text('Negotiation prep checklist',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
            const Spacer(),
            Text('$done/${checklist.length}',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: scheme.primary)),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: checklist.map((item) => CheckboxListTile(
                    value: item.isDone,
                    onChanged: (_) => controller.toggleChecklist(item.id),
                    title: Text(item.title,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            decoration: item.isDone ? TextDecoration.lineThrough : null)),
                    subtitle: Text(item.description,
                        style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant)),
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                  )).toList(),
            ),
          ),
        ),
      ],
    );
  }

  String _fillScript(
    String body,
    MarketStats? stats,
    UserProfile profile,
    double target,
  ) {
    return body
        .replaceAll('[P50]', Formatters.lpaFull(stats?.median ?? target / _askMultiplier))
        .replaceAll('[P75]', Formatters.lpaFull(stats?.p75 ?? target * 1.05))
        .replaceAll('[target]', Formatters.lpaFull(target))
        .replaceAll('[current]', Formatters.lpaFull(profile.totalCompensation))
        .replaceAll('[role]', profile.role)
        .replaceAll('[city]', profile.city)
        .replaceAll('[experience]', '${profile.experienceYears} years')
        .replaceAll('[bonus%]', '10%')
        .replaceAll('[scope / deliverable]', 'expanded project ownership')
        .replaceAll('[measurable outcome]', 'on-time delivery and measurable impact')
        .replaceAll('[my experience / scope / competing offer]', 'my scope and market benchmarks');
  }
}

class _ScriptCard extends StatelessWidget {
  const _ScriptCard({
    required this.script,
    required this.text,
    required this.copied,
    required this.onCopy,
  });

  final NegotiationScript script;
  final String text;
  final bool copied;
  final ValueChanged<String> onCopy;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(script.title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(script.context,
                style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(text, style: TextStyle(fontSize: 12, height: 1.5)),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => onCopy(text),
                icon: Icon(copied ? Icons.check_rounded : Icons.copy_outlined, size: 15),
                label: Text(copied ? 'Copied' : 'Copy script'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 34),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
