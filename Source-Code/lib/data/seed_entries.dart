import '../models/company_size.dart';
import '../models/compensation_entry.dart';

/// Deterministic, anonymized offline sample dataset (no personal data, no employer names).
/// Each role has a consistent composition across 2022–2026 so year-over-year
/// trends reflect market growth rather than changing seniority mix.
const Map<String, double> kRoleBaseLpa = <String, double>{
  'Software Engineer': 24.0,
  'Data Analyst': 17.0,
  'Product Manager': 30.0,
  'UX Designer': 18.0,
  'DevOps Engineer': 26.0,
  'QA Engineer': 15.0,
  'Marketing Manager': 20.0,
  'Business Analyst': 16.5,
};

const Map<String, double> kCityFactors = <String, double>{
  'Bengaluru': 1.00,
  'Mumbai': 0.96,
  'Hyderabad': 0.94,
  'Pune': 0.89,
  'Delhi NCR': 0.95,
  'Chennai': 0.88,
  'Remote': 1.04,
};

const Map<int, double> kExperienceFactors = <int, double>{
  1: 0.55,
  4: 1.00,
  7: 1.65,
  12: 2.45,
};

const Map<CompanySize, double> kSizeFactors = <CompanySize, double>{
  CompanySize.startup: 0.88,
  CompanySize.midSize: 1.00,
  CompanySize.enterprise: 1.18,
};

const Map<int, double> kYearFactors = <int, double>{
  2022: 0.72,
  2023: 0.82,
  2024: 0.90,
  2025: 0.96,
  2026: 1.00,
};

const List<String> kRoles = <String>[
  'Software Engineer',
  'Data Analyst',
  'Product Manager',
  'UX Designer',
  'DevOps Engineer',
  'QA Engineer',
  'Marketing Manager',
  'Business Analyst',
];

const List<String> kCities = <String>[
  'Bengaluru',
  'Mumbai',
  'Hyderabad',
  'Pune',
  'Delhi NCR',
  'Chennai',
  'Remote',
];

const List<int> kSeedYears = <int>[2022, 2023, 2024, 2025, 2026];

List<CompensationEntry> buildSeedEntries() {
  const secondaryExperience = <int>[7, 1, 12, 7];
  final entries = <CompensationEntry>[];
  var index = 0;

  for (var r = 0; r < kRoles.length; r++) {
    final role = kRoles[r];
    final secondaryCity = kCities[(r + 1) % kCities.length];
    final secondaryExp = secondaryExperience[r % secondaryExperience.length];
    final secondarySize = CompanySize.values[r % CompanySize.values.length];

    for (var yi = 0; yi < kSeedYears.length; yi++) {
      final year = kSeedYears[yi];
      final specs = <Map<String, dynamic>>[
        {
          'city': 'Bengaluru',
          'exp': 4,
          'size': CompanySize.midSize,
        },
        {
          'city': secondaryCity,
          'exp': secondaryExp,
          'size': secondarySize,
        },
      ];

      for (var s = 0; s < specs.length; s++) {
        final spec = specs[s];
        final city = spec['city'] as String;
        final exp = spec['exp'] as int;
        final size = spec['size'] as CompanySize;

        // Deterministic ±2.5% spread keeps records distinct yet reproducible.
        final jitter = (((index * 37 + r * 11 + yi * 7 + s * 5) % 11) - 5) / 200.0;
        final base = kRoleBaseLpa[role]! *
            kCityFactors[city]! *
            kExperienceFactors[exp]! *
            kSizeFactors[size]! *
            kYearFactors[year]! *
            (1 + jitter);

        final bonusRate = 0.08 + (((index * 13 + r * 5) % 9) / 100.0);
        final equityRate = size == CompanySize.startup
            ? 0.06 + (((index * 17 + s * 3) % 8) / 100.0)
            : size == CompanySize.enterprise
                ? 0.03 + (((index * 19 + r * 3) % 6) / 100.0)
                : 0.02 + (((index * 23 + s * 5) % 5) / 100.0);
        final isTechRole = role == 'Software Engineer' ||
            role == 'DevOps Engineer' ||
            role == 'Product Manager';
        final equity =
            isTechRole ? base * equityRate : base * equityRate * 0.45;

        entries.add(
          CompensationEntry(
            id: 'seed-$index',
            role: role,
            city: city,
            experienceYears: exp,
            companySize: size,
            baseSalary: double.parse(base.toStringAsFixed(2)),
            variableBonus: double.parse((base * bonusRate).toStringAsFixed(2)),
            equityAnnual: double.parse(equity.toStringAsFixed(2)),
            year: year,
            isUserSubmitted: false,
            createdAt: DateTime(year, 6, 15),
          ),
        );
        index++;
      }
    }
  }
  return entries;
}

final List<CompensationEntry> seedEntries = buildSeedEntries();
