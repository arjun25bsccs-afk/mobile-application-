import 'package:flutter_test/flutter_test.dart';

import 'package:career_specific_applications/data/seed_entries.dart';
import 'package:career_specific_applications/models/company_size.dart';
import 'package:career_specific_applications/models/compensation_entry.dart';
import 'package:career_specific_applications/models/market_stats.dart';
import 'package:career_specific_applications/models/user_profile.dart';
import 'package:career_specific_applications/services/benchmark_service.dart';

CompensationEntry entry({
  required double total,
  String role = 'Software Engineer',
  String city = 'Bengaluru',
  int experienceYears = 4,
  CompanySize size = CompanySize.midSize,
  int year = 2026,
}) {
  return CompensationEntry(
    id: 'test-$total-$year',
    role: role,
    city: city,
    experienceYears: experienceYears,
    companySize: size,
    baseSalary: total * 0.8,
    variableBonus: total * 0.15,
    equityAnnual: total * 0.05,
    year: year,
    isUserSubmitted: false,
    createdAt: DateTime(year),
  );
}

void main() {
  group('BenchmarkService percentiles', () {
    test('quantile interpolates linearly', () {
      expect(BenchmarkService.quantile(const <double>[10, 20, 30, 40], 25), 17.5);
      expect(BenchmarkService.quantile(const <double>[10, 20, 30, 40], 50), 25);
      expect(BenchmarkService.quantile(const <double>[10, 20, 30, 40], 100), 40);
      expect(BenchmarkService.quantile(const <double>[], 50), 0);
    });

    test('percentileRank handles ties as half', () {
      expect(BenchmarkService.percentileRank(const <double>[10, 20, 30, 40], 20), 37.5);
      expect(BenchmarkService.percentileRank(const <double>[10, 20, 30, 40], 50), 100);
    });

    test('computeStats returns null for empty cohort', () {
      expect(BenchmarkService.computeStats(const <CompensationEntry>[]), isNull);
    });

    test('computeStats reports user standing and median delta', () {
      final stats = BenchmarkService.computeStats(
        [10.0, 20.0, 30.0, 40.0, 50.0].map((v) => entry(total: v)).toList(),
        userCompensation: 35,
      )!;
      expect(stats.sampleSize, 5);
      expect(stats.median, 30);
      expect(stats.p25, 20);
      expect(stats.p75, 40);
      expect(stats.userPercentile, 60);
      expect(stats.deltaFromMedian, 5);
      expect(stats.deltaPercent, closeTo(16.667, 0.01));
      expect(stats.standingBand, StandingBand.p50ToP75);
    });
  });

  group('BenchmarkService cohorts & filtering', () {
    test('seed dataset covers all roles, cities, bands and years 2022-2026', () {
      expect(seedEntries.length, 80);
      expect(seedEntries.map((e) => e.role).toSet(), kRoles.toSet());
      expect(seedEntries.map((e) => e.city).toSet(), kCities.toSet());
      expect(seedEntries.map((e) => e.year).toSet(), {2022, 2023, 2024, 2025, 2026});
      expect(seedEntries.every((e) => e.isValid), isTrue);
      expect(seedEntries.every((e) => !e.isUserSubmitted), isTrue);
    });

    test('cohort falls back gracefully to role + band when exact match is sparse', () {
      final cohort = BenchmarkService.benchmarkCohort(seedEntries, const UserProfile());
      expect(cohort.entries, isNotEmpty);
      expect(cohort.entries.every((e) => e.role == 'Software Engineer'), isTrue);
      expect(cohort.scope, contains('Software Engineer'));
      expect(
        BenchmarkService.computeStats(
          cohort.entries,
          userCompensation: const UserProfile().totalCompensation,
        ),
        isNotNull,
      );
    });

    test('cohort prefers the latest two years and labels the window', () {
      final profile = const UserProfile();
      final recent = BenchmarkService.benchmarkCohort(
        [
          ...seedEntries,
          entry(total: 999, year: 2020),
        ],
        profile,
      );
      expect(recent.scope, contains('2025–2026'));
      expect(recent.entries.every((e) => e.year >= 2025), isTrue);
      final recentMedian = BenchmarkService.computeStats(
        recent.entries,
        userCompensation: profile.totalCompensation,
      )!.median;
      final olderYearsMedian = BenchmarkService.computeStats(
        seedEntries.where((e) => e.year <= 2024).toList(),
        userCompensation: profile.totalCompensation,
      )!.median;
      expect(recentMedian > olderYearsMedian, isTrue);
    });

    test('cohort falls back to all years when recent samples are sparse', () {
      final historical = [
        entry(total: 14, year: 2022),
        entry(total: 16, year: 2023),
      ];
      final cohort = BenchmarkService.benchmarkCohort(historical, const UserProfile());
      expect(cohort.entries, hasLength(2));
      expect(cohort.scope, isNot(contains('2025–2026')));
    });

    test('filterEntries applies query, chips and sort', () {
      final result = BenchmarkService.filterEntries(
        seedEntries,
        query: 'bengaluru',
        role: 'Software Engineer',
        experienceBand: '3–5 yrs',
        sort: ExploreSort.highestComp,
      );
      expect(result, isNotEmpty);
      expect(result.every((e) => e.city == 'Bengaluru' && e.role == 'Software Engineer'), isTrue);
      for (var i = 1; i < result.length; i++) {
        expect(result[i - 1].totalCompensation >= result[i].totalCompensation, isTrue);
      }
    });

    test('trendByYear and breakdown return useful aggregates', () {
      final trend = BenchmarkService.trendByYear(seedEntries, role: 'Software Engineer');
      expect(trend.length, 5);
      expect(trend.first.label, '2022');
      expect(trend.last.label, '2026');
      expect(trend.last.value > trend.first.value, isTrue);

      final byExperience = BenchmarkService.breakdown(seedEntries, BreakdownGroup.experience);
      expect(byExperience.length, 4);
      expect(byExperience.last.value > byExperience.first.value, isTrue);
    });
  });
}
