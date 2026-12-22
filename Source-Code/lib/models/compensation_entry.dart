import 'company_size.dart';

/// A single anonymized compensation observation. Never stores PII or employer names.
class CompensationEntry {
  const CompensationEntry({
    required this.id,
    required this.role,
    required this.city,
    required this.experienceYears,
    required this.companySize,
    required this.baseSalary,
    required this.variableBonus,
    required this.equityAnnual,
    required this.year,
    required this.isUserSubmitted,
    required this.createdAt,
  });

  final String id;
  final String role;
  final String city;
  final int experienceYears;
  final CompanySize companySize;
  final double baseSalary;
  final double variableBonus;
  final double equityAnnual;
  final int year;
  final bool isUserSubmitted;
  final DateTime createdAt;

  double get totalCompensation => baseSalary + variableBonus + equityAnnual;

  String get experienceBandLabel => experienceBand(experienceYears);

  bool get isValid =>
      role.trim().isNotEmpty &&
      city.trim().isNotEmpty &&
      experienceYears >= 0 &&
      experienceYears <= 45 &&
      baseSalary > 0 &&
      variableBonus >= 0 &&
      equityAnnual >= 0 &&
      year >= 2000 &&
      year <= 2100;

  CompensationEntry copyWith({
    String? id,
    String? role,
    String? city,
    int? experienceYears,
    CompanySize? companySize,
    double? baseSalary,
    double? variableBonus,
    double? equityAnnual,
    int? year,
    bool? isUserSubmitted,
    DateTime? createdAt,
  }) {
    return CompensationEntry(
      id: id ?? this.id,
      role: role ?? this.role,
      city: city ?? this.city,
      experienceYears: experienceYears ?? this.experienceYears,
      companySize: companySize ?? this.companySize,
      baseSalary: baseSalary ?? this.baseSalary,
      variableBonus: variableBonus ?? this.variableBonus,
      equityAnnual: equityAnnual ?? this.equityAnnual,
      year: year ?? this.year,
      isUserSubmitted: isUserSubmitted ?? this.isUserSubmitted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'role': role,
        'city': city,
        'experienceYears': experienceYears,
        'companySize': companySize.name,
        'baseSalary': baseSalary,
        'variableBonus': variableBonus,
        'equityAnnual': equityAnnual,
        'year': year,
        'isUserSubmitted': isUserSubmitted,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CompensationEntry.fromJson(Map<String, dynamic> json) {
    return CompensationEntry(
      id: json['id'] as String? ?? '',
      role: json['role'] as String? ?? '',
      city: json['city'] as String? ?? '',
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
      companySize: CompanySize.fromString(json['companySize'] as String? ?? ''),
      baseSalary: (json['baseSalary'] as num?)?.toDouble() ?? 0,
      variableBonus: (json['variableBonus'] as num?)?.toDouble() ?? 0,
      equityAnnual: (json['equityAnnual'] as num?)?.toDouble() ?? 0,
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      isUserSubmitted: json['isUserSubmitted'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  @override
  String toString() =>
      'CompensationEntry($role, $city, ${experienceYears}y, $companySize, ${totalCompensation.toStringAsFixed(1)}L)';
}
