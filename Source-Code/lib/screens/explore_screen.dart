import 'package:material_ui/material_ui.dart';

import '../data/seed_entries.dart';
import '../models/company_size.dart';
import '../models/compensation_entry.dart';
import '../services/benchmark_service.dart';
import '../services/formatters.dart';
import '../state/app_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/filter_chip_row.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  String? _role;
  String? _city;
  String? _band;
  CompanySize? _size;
  ExploreSort _sort = ExploreSort.newest;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final entries = BenchmarkService.filterEntries(
      controller.allEntries,
      query: _query,
      role: _role,
      city: _city,
      experienceBand: _band,
      companySize: _size,
      sort: _sort,
    );
    final stats = BenchmarkService.computeStats(entries);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        TextField(
          controller: _search,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'Search role, city, company size…',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _search.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        ),
        const SizedBox(height: 12),
        _FilterSection(
          label: 'Role',
          options: kRoles,
          selected: _role,
          onSelected: (v) => setState(() => _role = v),
        ),
        _FilterSection(
          label: 'City',
          options: kCities,
          selected: _city,
          onSelected: (v) => setState(() => _city = v),
        ),
        _FilterSection(
          label: 'Experience',
          options: experienceBands,
          selected: _band,
          onSelected: (v) => setState(() => _band = v),
        ),
        _FilterSection(
          label: 'Company size',
          options: CompanySize.values.map((e) => e.shortLabel).toList(),
          selected: _size?.shortLabel,
          onSelected: (v) => setState(() => _size = v == null
              ? null
              : CompanySize.values.firstWhere((e) => e.shortLabel == v)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                '${entries.length} anonymized report${entries.length == 1 ? '' : 's'}',
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
            PopupMenuButton<ExploreSort>(
              tooltip: 'Sort entries',
              onSelected: (v) => setState(() => _sort = v),
              itemBuilder: (_) => ExploreSort.values
                  .map((s) => PopupMenuItem<ExploreSort>(value: s, child: Text(s.label)))
                  .toList(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sort_rounded, size: 16),
                    const SizedBox(width: 5),
                    Text(_sort.label,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (stats != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MiniStat('Min', Formatters.lpa(stats.min)),
                _MiniStat('Median', Formatters.lpa(stats.median), strong: true),
                _MiniStat('P75', Formatters.lpa(stats.p75)),
                _MiniStat('Max', Formatters.lpa(stats.max)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        if (entries.isEmpty)
          const EmptyStateView(
            title: 'No matching reports',
            message: 'Try clearing a filter or searching for a broader term.',
          )
        else
          ...entries.take(60).map((entry) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _EntryCard(
                  entry: entry,
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => _EntryDetailSheet(entry: entry),
                  ),
                ),
              )),
        if (entries.length > 60)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Showing first 60 of ${entries.length} reports. Narrow filters to see more.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 5),
          FilterChipRow(
            options: <String>['All', ...options],
            selected: selected ?? 'All',
            onSelected: (v) => onSelected(v == 'All' ? null : v),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(label,
            style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text(value,
            style: TextStyle(
                fontSize: strong ? 15 : 13.5,
                fontWeight: strong ? FontWeight.w800 : FontWeight.w700,
                color: strong ? scheme.onPrimaryContainer : scheme.onSurface)),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry, required this.onTap});

  final CompensationEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(entry.role,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        ),
                        if (entry.isUserSubmitted)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('YOU',
                                style: TextStyle(
                                    fontSize: 9, fontWeight: FontWeight.w800,
                                    color: scheme.onSecondaryContainer)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${entry.city} · ${entry.experienceBandLabel} · ${entry.companySize.shortLabel} · ${entry.year}',
                      style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Formatters.lpa(entry.totalCompensation),
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: scheme.primary)),
                  Text('total / yr',
                      style: TextStyle(fontSize: 10, color: scheme.onSurfaceVariant)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryDetailSheet extends StatelessWidget {
  const _EntryDetailSheet({required this.entry});

  final CompensationEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry.role,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('${entry.city} · ${entry.experienceYears} yrs · ${entry.companySize.label} · ${entry.year}',
              style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant)),
          const SizedBox(height: 16),
          _Breakdown('Total compensation', Formatters.lpaFull(entry.totalCompensation), strong: true),
          _Breakdown('Base salary', Formatters.lpaFull(entry.baseSalary)),
          _Breakdown('Variable bonus', Formatters.lpaFull(entry.variableBonus)),
          _Breakdown('Annual equity', Formatters.lpaFull(entry.equityAnnual)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 16, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.isUserSubmitted
                        ? 'Contributed anonymously from this device. Delete it in Settings.'
                        : 'Anonymized local sample record. No employer or personal identifiers.',
                    style: TextStyle(fontSize: 11.5, color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    fontSize: strong ? 14 : 13,
                    fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                    color: strong ? scheme.onSurface : scheme.onSurfaceVariant)),
          ),
          Text(value,
              style: TextStyle(
                  fontSize: strong ? 17 : 13.5,
                  fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                  color: strong ? scheme.primary : scheme.onSurface)),
        ],
      ),
    );
  }
}
