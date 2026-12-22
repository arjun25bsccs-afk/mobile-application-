import '../models/company_size.dart';
import '../models/compensation_entry.dart';
import '../models/market_stats.dart';
import '../models/negotiation_models.dart';
import '../models/user_profile.dart';

/// Pure-Dart percentile, filtering and trend calculations.
class BenchmarkService {
  const BenchmarkService();

  /// Linear-interpolation percentile on a pre-sorted ascending list.
  static double quantile(List<double> sorted, double p) {
    if (sorted.isEmpty) return 0;
    if (sorted.length == 1) return sorted.first;
    final clampedP = p.clamp(0.0, 100.0);
    final position = (clampedP / 100.0) * (sorted.length - 1);
    final lower = position.floor();
    final upper = position.ceil();
    if (lower == upper) return sorted[lower];
    final weight = position - lower;
    return sorted[lower] * (1 - weight) + sorted[upper] * weight;
  }

  /// Percentage of observations strictly below [value], with ties counted as half.
  static double percentileRank(List<double> sorted, double value) {
    if (sorted.isEmpty) return 0;
    var below = 0;
    var equal = 0;
    for (final v in sorted) {
      if (v < value) below++;
      if (v == value) equal++;
    }
    final rank = below + equal * 0.5;
    return (rank / sorted.length) * 100.0;
  }

  static MarketStats? computeStats(
    List<CompensationEntry> entries, {
    double? userCompensation,
  }) {
    if (entries.isEmpty) return null;
    final sorted = entries.map((e) => e.totalCompensation).toList()..sort();
    final min = sorted.first;
    final max = sorted.last;
    final p25 = quantile(sorted, 25);
    final median = quantile(sorted, 50);
    final p75 = quantile(sorted, 75);
    final p90 = quantile(sorted, 90);
    final user = userCompensation ?? median;
    final delta = user - median;
    return MarketStats(
      sampleSize: sorted.length,
      min: min,
      p25: p25,
      median: median,
      p75: p75,
      p90: p90,
      max: max,
      userCompensation: user,
      userPercentile: percentileRank(sorted, user),
      deltaFromMedian: delta,
      deltaPercent: median == 0 ? 0 : (delta / median) * 100,
    );
  }

  /// Selects the most specific recent-year cohort with enough samples, then
  /// relaxes filters (and finally the year window) so every role/city
  /// combination still yields a meaningful current-market benchmark.
  static ({List<CompensationEntry> entries, String scope}) benchmarkCohort(
    List<CompensationEntry> all,
    UserProfile profile,
  ) {
    final band = profile.experienceBandLabel;
    final latestYear = all.fold<int>(
      0,
      (latest, entry) => entry.year > latest ? entry.year : latest,
    );
    const recentYears = 2;
    List<CompensationEntry> recent(List<CompensationEntry> list) => list
        .where((e) => e.year > latestYear - recentYears)
        .toList();
    final yearLabel = latestYear == 0
        ? ''
        : ' · ${latestYear - recentYears + 1}–$latestYear';

    final byRole = all.where((e) => e.role == profile.role).toList();
    final byRoleBand =
        byRole.where((e) => e.experienceBandLabel == band).toList();
    final byRoleBandCity =
        byRoleBand.where((e) => e.city == profile.city).toList();
    final exact = byRoleBandCity
        .where((e) => e.companySize == profile.companySize)
        .toList();

    final recentExact = recent(exact);
    if (recentExact.length >= 3) {
      return (
        entries: recentExact,
        scope:
            '${profile.role} · $band · ${profile.city} · ${profile.companySize.shortLabel}$yearLabel',
      );
    }
    final recentCity = recent(byRoleBandCity);
    if (recentCity.length >= 3) {
      return (
        entries: recentCity,
        scope: '${profile.role} · $band · ${profile.city}$yearLabel',
      );
    }
    final recentBand = recent(byRoleBand);
    if (recentBand.length >= 3) {
      return (
        entries: recentBand,
        scope: '${profile.role} · $band · all cities$yearLabel',
      );
    }
    final recentRole = recent(byRole);
    if (recentRole.length >= 3) {
      return (
        entries: recentRole,
        scope: '${profile.role} · all experience levels$yearLabel',
      );
    }
    if (byRoleBandCity.length >= 4) {
      return (
        entries: byRoleBandCity,
        scope: '${profile.role} · $band · ${profile.city}',
      );
    }
    if (byRoleBand.length >= 4) {
      return (
        entries: byRoleBand,
        scope: '${profile.role} · $band · all cities',
      );
    }
    if (byRole.isNotEmpty) {
      return (entries: byRole, scope: '${profile.role} · all experience levels');
    }
    return (entries: all, scope: 'All roles · all cities');
  }

  static List<CompensationEntry> filterEntries(
    List<CompensationEntry> all, {
    String query = '',
    String? role,
    String? city,
    String? experienceBand,
    CompanySize? companySize,
    ExploreSort sort = ExploreSort.newest,
  }) {
    final q = query.trim().toLowerCase();
    final filtered = all.where((e) {
      if (role != null && e.role != role) return false;
      if (city != null && e.city != city) return false;
      if (experienceBand != null && e.experienceBandLabel != experienceBand) {
        return false;
      }
      if (companySize != null && e.companySize != companySize) return false;
      if (q.isNotEmpty) {
        final haystack =
            '${e.role} ${e.city} ${e.companySize.shortLabel} ${e.experienceBandLabel} ${e.year}'
                .toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    switch (sort) {
      case ExploreSort.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case ExploreSort.highestComp:
        filtered.sort((a, b) => b.totalCompensation.compareTo(a.totalCompensation));
      case ExploreSort.lowestComp:
        filtered.sort((a, b) => a.totalCompensation.compareTo(b.totalCompensation));
      case ExploreSort.mostExperienced:
        filtered.sort((a, b) => b.experienceYears.compareTo(a.experienceYears));
    }
    return filtered;
  }

  /// Median total compensation by year, for a given role (or all roles).
  static List<ChartDatum> trendByYear(
    List<CompensationEntry> all, {
    String? role,
  }) {
    final years = <int>{2022, 2023, 2024, 2025, 2026};
    final source = role == null ? all : all.where((e) => e.role == role).toList();
    for (final e in source) {
      if (e.year >= 2020 && e.year <= 2030) years.add(e.year);
    }
    final sortedYears = years.toList()..sort();
    return sortedYears.map((year) {
      final entries = source.where((e) => e.year == year).toList();
      final values = entries.map((e) => e.totalCompensation).toList()..sort();
      return ChartDatum('$year', quantile(values, 50));
    }).toList();
  }

  static List<ChartDatum> breakdown(
    List<CompensationEntry> entries,
    BreakdownGroup group,
  ) {
    final Map<String, List<double>> buckets = <String, List<double>>{};
    for (final entry in entries) {
      final key = switch (group) {
        BreakdownGroup.experience => entry.experienceBandLabel,
        BreakdownGroup.city => entry.city,
        BreakdownGroup.companySize => entry.companySize.shortLabel,
        BreakdownGroup.role => entry.role,
      };
      buckets.putIfAbsent(key, () => <double>[]).add(entry.totalCompensation);
    }
    final order = switch (group) {
      BreakdownGroup.experience => experienceBands,
      BreakdownGroup.city => kCityOrder,
      BreakdownGroup.companySize => CompanySize.values.map((e) => e.shortLabel).toList(),
      BreakdownGroup.role => kRoleOrder,
    };
    final keys = buckets.keys.toList()
      ..sort((a, b) => order.indexOf(a).compareTo(order.indexOf(b)));
    return keys.map((key) {
      final values = buckets[key]!..sort();
      return ChartDatum(key, quantile(values, 50));
    }).toList();
  }
}

const List<String> kCityOrder = <String>[
  'Bengaluru',
  'Mumbai',
  'Hyderabad',
  'Pune',
  'Delhi NCR',
  'Chennai',
  'Remote',
];

const List<String> kRoleOrder = <String>[
  'Software Engineer',
  'Data Analyst',
  'Product Manager',
  'UX Designer',
  'DevOps Engineer',
  'QA Engineer',
  'Marketing Manager',
  'Business Analyst',
];

enum ExploreSort {
  newest('Newest first'),
  highestComp('Highest comp'),
  lowestComp('Lowest comp'),
  mostExperienced('Most experienced');

  const ExploreSort(this.label);
  final String label;
}

enum BreakdownGroup {
  experience('Experience'),
  city('City'),
  companySize('Company size'),
  role('Role');

  const BreakdownGroup(this.label);
  final String label;
}
