import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:career_specific_applications/data/compensation_repository.dart';
import 'package:career_specific_applications/models/company_size.dart';
import 'package:career_specific_applications/models/compensation_entry.dart';
import 'package:career_specific_applications/models/user_profile.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('CompensationEntry computes total compensation and serializes round-trip', () {
    final entry = CompensationEntry(
      id: 'u-1',
      role: 'Data Analyst',
      city: 'Pune',
      experienceYears: 3,
      companySize: CompanySize.startup,
      baseSalary: 14.5,
      variableBonus: 2.0,
      equityAnnual: 1.25,
      year: 2026,
      isUserSubmitted: true,
      createdAt: DateTime(2026, 6, 1),
    );
    expect(entry.totalCompensation, 17.75);
    expect(entry.experienceBandLabel, '3–5 yrs');
    expect(entry.isValid, isTrue);

    final decoded = CompensationEntry.fromJson(entry.toJson());
    expect(decoded.role, entry.role);
    expect(decoded.companySize, CompanySize.startup);
    expect(decoded.totalCompensation, entry.totalCompensation);
    expect(decoded.isUserSubmitted, isTrue);
  });

  test('invalid entries are rejected', () {
    final invalid = CompensationEntry(
      id: 'bad',
      role: '',
      city: 'Pune',
      experienceYears: -1,
      companySize: CompanySize.midSize,
      baseSalary: 0,
      variableBonus: 0,
      equityAnnual: 0,
      year: 2026,
      isUserSubmitted: true,
      createdAt: DateTime(2026),
    );
    expect(invalid.isValid, isFalse);
  });

  test('UserProfile serializes round-trip', () {
    const profile = UserProfile(
      role: 'Product Manager',
      city: 'Mumbai',
      experienceYears: 7,
      companySize: CompanySize.enterprise,
      baseSalary: 40,
      variableBonus: 8,
      equityAnnual: 6,
    );
    final decoded = UserProfile.fromJson(profile.toJson());
    expect(decoded.role, 'Product Manager');
    expect(decoded.companySize, CompanySize.enterprise);
    expect(decoded.totalCompensation, 54);
  });

  test('repository persists and deletes anonymous submissions, profile, theme and checklist',
      () async {
    final repo = await CompensationRepository.create();
    expect(repo.loadUserSubmissions(), isEmpty);
    expect(repo.getAllEntries().length, 80);

    final entry = buildAnonymousSubmission(
      role: 'UX Designer',
      city: 'Chennai',
      experienceYears: 4,
      companySize: CompanySize.startup,
      baseSalary: 16,
      variableBonus: 1.5,
      equityAnnual: 0.5,
    );
    await repo.addSubmission(entry);
    expect(repo.loadUserSubmissions().length, 1);
    expect(repo.getAllEntries().length, 81);

    await repo.saveProfile(const UserProfile(city: 'Hyderabad'));
    expect(repo.loadProfile().city, 'Hyderabad');

    await repo.saveThemeMode('dark');
    expect(repo.loadThemeMode(), 'dark');

    final checklist = repo.loadChecklist();
    await repo.saveChecklist(
        checklist.map((c) => c.copyWith(isDone: c.id == 'benchmark')).toList());
    expect(repo.loadChecklist().first.isDone, isTrue);

    await repo.deleteSubmission(entry.id);
    expect(repo.loadUserSubmissions(), isEmpty);

    await repo.resetAll();
    expect(repo.loadProfile().city, 'Bengaluru');
    expect(repo.loadThemeMode(), 'system');
    expect(repo.loadChecklist().every((c) => !c.isDone), isTrue);
  });
}
