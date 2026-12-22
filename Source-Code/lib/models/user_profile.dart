import 'company_size.dart';

/// The user's own compensation inputs, used to compute their market standing.
class UserProfile {
  const UserProfile({
    this.role = 'Software Engineer',
    this.city = 'Bengaluru',
    this.experienceYears = 4,
    this.companySize = CompanySize.midSize,
    this.baseSalary = 22.0,
    this.variableBonus = 3.0,
    this.equityAnnual = 1.5,
  });

  final String role;
  final String city;
  final int experienceYears;
  final CompanySize companySize;
  final double baseSalary;
  final double variableBonus;
  final double equityAnnual;

  double get totalCompensation => baseSalary + variableBonus + equityAnnual;

  String get experienceBandLabel => experienceBand(experienceYears);

  UserProfile copyWith({
    String? role,
    String? city,
    int? experienceYears,
    CompanySize? companySize,
    double? baseSalary,
    double? variableBonus,
    double? equityAnnual,
  }) {
    return UserProfile(
      role: role ?? this.role,
      city: city ?? this.city,
      experienceYears: experienceYears ?? this.experienceYears,
      companySize: companySize ?? this.companySize,
      baseSalary: baseSalary ?? this.baseSalary,
      variableBonus: variableBonus ?? this.variableBonus,
      equityAnnual: equityAnnual ?? this.equityAnnual,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'role': role,
        'city': city,
        'experienceYears': experienceYears,
        'companySize': companySize.name,
        'baseSalary': baseSalary,
        'variableBonus': variableBonus,
        'equityAnnual': equityAnnual,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      role: json['role'] as String? ?? 'Software Engineer',
      city: json['city'] as String? ?? 'Bengaluru',
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 4,
      companySize: CompanySize.fromString(json['companySize'] as String? ?? ''),
      baseSalary: (json['baseSalary'] as num?)?.toDouble() ?? 22.0,
      variableBonus: (json['variableBonus'] as num?)?.toDouble() ?? 0,
      equityAnnual: (json['equityAnnual'] as num?)?.toDouble() ?? 0,
    );
  }
}
