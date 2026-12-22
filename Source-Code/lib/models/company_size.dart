enum CompanySize {
  startup,
  midSize,
  enterprise;

  String get label {
    switch (this) {
      case CompanySize.startup:
        return 'Startup (1–50)';
      case CompanySize.midSize:
        return 'Mid-size (51–500)';
      case CompanySize.enterprise:
        return 'Enterprise (500+)';
    }
  }

  String get shortLabel {
    switch (this) {
      case CompanySize.startup:
        return 'Startup';
      case CompanySize.midSize:
        return 'Mid-size';
      case CompanySize.enterprise:
        return 'Enterprise';
    }
  }

  static CompanySize fromString(String value) {
    return CompanySize.values.firstWhere(
      (e) => e.name == value || e.shortLabel == value || e.label == value,
      orElse: () => CompanySize.midSize,
    );
  }
}

/// Maps years of experience onto the four benchmarking bands.
String experienceBand(int years) {
  if (years <= 2) return '0–2 yrs';
  if (years <= 5) return '3–5 yrs';
  if (years <= 9) return '6–9 yrs';
  return '10+ yrs';
}

const List<String> experienceBands = <String>[
  '0–2 yrs',
  '3–5 yrs',
  '6–9 yrs',
  '10+ yrs',
];

int experienceBandFromLabel(String label) {
  switch (label) {
    case '0–2 yrs':
      return 1;
    case '3–5 yrs':
      return 4;
    case '6–9 yrs':
      return 7;
    case '10+ yrs':
      return 12;
    default:
      return 3;
  }
}
