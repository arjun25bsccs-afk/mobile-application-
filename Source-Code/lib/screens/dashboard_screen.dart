import 'package:material_ui/material_ui.dart';

import '../data/seed_entries.dart';
import '../models/company_size.dart';
import '../models/market_stats.dart';
import '../models/user_profile.dart';
import '../services/formatters.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/range_bar_chart.dart';
import '../widgets/stat_metric_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final profile = controller.profile;
    final cohort = controller.cohort;
    final stats = controller.stats;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        _StandingHero(stats: stats, scope: cohort.scope, sampleSize: cohort.entries.length),
        const SizedBox(height: 14),
        if (stats != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Market compensation range',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: scheme.onSurface),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Total compensation (base + bonus + equity), INR LPA',
                    style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  RangeBarChart(stats: stats),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.52,
            children: [
              StatMetricCard(
                label: 'Your total comp',
                value: Formatters.lpa(stats.userCompensation),
                subtitle: 'Base + bonus + equity',
              ),
              StatMetricCard(
                label: 'Market median',
                value: Formatters.lpa(stats.median),
                subtitle: '50th percentile (P50)',
              ),
              StatMetricCard(
                label: 'Gap vs median',
                value: Formatters.signedLpa(stats.deltaFromMedian),
                subtitle: Formatters.signedPercent(stats.deltaPercent),
                accent: stats.deltaFromMedian < 0
                    ? AppColors.caution
                    : AppColors.positive,
              ),
              StatMetricCard(
                label: 'P75 target',
                value: Formatters.lpa(stats.p75),
                subtitle: 'Upper-quartile anchor',
              ),
            ],
          ),
          const SizedBox(height: 14),
        ] else
          const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('No benchmark data available yet.'),
            ),
          ),
        _ProfileSummaryCard(
          profile: profile,
          onEdit: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            builder: (_) => ProfileEditorSheet(profile: profile),
          ),
        ),
        const SizedBox(height: 12),
        _SampleDataNotice(count: controller.allEntries.length),
      ],
    );
  }
}

class _StandingHero extends StatelessWidget {
  const _StandingHero({required this.stats, required this.scope, required this.sampleSize});

  final MarketStats? stats;
  final String scope;
  final int sampleSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final band = stats?.standingBand;
    final accent = band == null
        ? scheme.primary
        : band == StandingBand.belowP25 || band == StandingBand.p25ToP50
            ? AppColors.caution
            : AppColors.positive;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [scheme.primaryContainer, scheme.surfaceContainerLow],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights_rounded, size: 17, color: scheme.onPrimaryContainer),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'WHERE YOU STAND',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              if (band != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    band.label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                stats == null ? '—' : Formatters.percentile(stats!.userPercentile),
                style: TextStyle(
                  fontSize: 42,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'percentile',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            stats == null
                ? 'Add compensation data to see your standing.'
                : stats!.deltaFromMedian >= 0
                    ? '${Formatters.signedLpa(stats!.deltaFromMedian)} (${Formatters.signedPercent(stats!.deltaPercent)}) above the median of ${Formatters.lpa(stats!.median)}.'
                    : '${Formatters.lpa(stats!.deltaFromMedian.abs())} (${Formatters.percent(stats!.deltaPercent.abs())}) below the median of ${Formatters.lpa(stats!.median)}.',
            style: TextStyle(fontSize: 13, color: scheme.onSurface),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.groups_outlined, size: 14, color: scheme.onSurfaceVariant),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '$sampleSize reports · $scope',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileSummaryCard extends StatelessWidget {
  const _ProfileSummaryCard({required this.profile, required this.onEdit});

  final UserProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.badge_outlined, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                Text('Your details',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                const Spacer(),
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _DetailRow('Role', profile.role),
            _DetailRow('City', profile.city),
            _DetailRow('Experience', '${profile.experienceYears} yrs · ${profile.experienceBandLabel}'),
            _DetailRow('Company size', profile.companySize.label),
            const Divider(height: 18),
            _DetailRow('Base salary', Formatters.lpaFull(profile.baseSalary)),
            _DetailRow('Variable bonus', Formatters.lpaFull(profile.variableBonus)),
            _DetailRow('Annual equity', Formatters.lpaFull(profile.equityAnnual)),
            const SizedBox(height: 4),
            _DetailRow('Total compensation', Formatters.lpaFull(profile.totalCompensation), strong: true),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant)),
          ),
          Text(value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                color: strong ? scheme.primary : scheme.onSurface,
              )),
        ],
      ),
    );
  }
}

class _SampleDataNotice extends StatelessWidget {
  const _SampleDataNotice({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined, size: 16, color: scheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Benchmarks use $count anonymized local sample + contributed reports on this device. No account, employer names or personal identifiers are stored.',
              style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom-sheet editor for the user's own compensation details.
class ProfileEditorSheet extends StatefulWidget {
  const ProfileEditorSheet({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<ProfileEditorSheet> createState() => _ProfileEditorSheetState();
}

class _ProfileEditorSheetState extends State<ProfileEditorSheet> {
  late final TextEditingController _base;
  late final TextEditingController _bonus;
  late final TextEditingController _equity;
  late String _role;
  late String _city;
  late String _band;
  late CompanySize _companySize;
  String? _error;

  @override
  void initState() {
    super.initState();
    _base = TextEditingController(text: '${widget.profile.baseSalary}');
    _bonus = TextEditingController(text: '${widget.profile.variableBonus}');
    _equity = TextEditingController(text: '${widget.profile.equityAnnual}');
    _role = widget.profile.role;
    _city = widget.profile.city;
    _band = widget.profile.experienceBandLabel;
    _companySize = widget.profile.companySize;
  }

  @override
  void dispose() {
    _base.dispose();
    _bonus.dispose();
    _equity.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final base = double.tryParse(_base.text.trim()) ?? -1;
    final bonus = double.tryParse(_bonus.text.trim()) ?? -1;
    final equity = double.tryParse(_equity.text.trim()) ?? -1;
    if (base <= 0 || bonus < 0 || equity < 0) {
      setState(() => _error = 'Enter a positive base salary and non-negative bonus/equity.');
      return;
    }
    final updated = UserProfile(
      role: _role,
      city: _city,
      experienceYears: experienceBandFromLabel(_band),
      companySize: _companySize,
      baseSalary: base,
      variableBonus: bonus,
      equityAnnual: equity,
    );
    await AppScope.of(context).updateProfile(updated);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset + 20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Update your compensation',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('Used to calculate your percentile and negotiation targets.',
                style: TextStyle(
                    fontSize: 12.5,
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 18),
            _DropdownField<String>(
              label: 'Role',
              value: _role,
              items: kRoles,
              onChanged: (v) => setState(() => _role = v!),
            ),
            const SizedBox(height: 12),
            _DropdownField<String>(
              label: 'City',
              value: _city,
              items: kCities,
              onChanged: (v) => setState(() => _city = v!),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _DropdownField<String>(
                    label: 'Experience',
                    value: _band,
                    items: experienceBands,
                    onChanged: (v) => setState(() => _band = v!),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DropdownField<CompanySize>(
                    label: 'Company size',
                    value: _companySize,
                    items: CompanySize.values,
                    labelFor: (e) => e.shortLabel,
                    onChanged: (v) => setState(() => _companySize = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _NumberField(
                      label: 'Base (₹L)', controller: _base, onChanged: (_) => setState(() => _error = null)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _NumberField(
                      label: 'Bonus (₹L)', controller: _bonus, onChanged: (_) => setState(() => _error = null)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _NumberField(
                label: 'Annual equity (₹L)', controller: _equity, onChanged: (_) => setState(() => _error = null)),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: AppColors.negative, fontSize: 12.5)),
            ],
            const SizedBox(height: 18),
            FilledButton(onPressed: _save, child: const Text('Save & recalculate')),
          ],
        ),
      ),
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.labelFor,
  });

  final String label;
  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;
  final String Function(T)? labelFor;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(12),
          items: items
              .map((e) => DropdownMenuItem<T>(
                    value: e,
                    child: Text(
                      labelFor == null ? e.toString() : labelFor!(e),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13.5),
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
    );
  }
}
