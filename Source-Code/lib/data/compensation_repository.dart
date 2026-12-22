import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/company_size.dart';
import '../models/compensation_entry.dart';
import '../models/negotiation_models.dart';
import '../models/user_profile.dart';
import 'negotiation_content.dart';
import 'seed_entries.dart';

/// Offline-first local persistence for all anonymized compensation data.
class CompensationRepository {
  CompensationRepository(this._prefs);

  final SharedPreferences _prefs;

  static const String submissionsKey = 'csa_user_submissions_v1';
  static const String profileKey = 'csa_user_profile_v1';
  static const String checklistKey = 'csa_checklist_v1';
  static const String themeModeKey = 'csa_theme_mode_v1';

  static Future<CompensationRepository> create() async {
    return CompensationRepository(await SharedPreferences.getInstance());
  }

  List<CompensationEntry> loadUserSubmissions() {
    final raw = _prefs.getStringList(submissionsKey) ?? const <String>[];
    return raw
        .map((s) => jsonDecode(s) as Map<String, dynamic>)
        .map(CompensationEntry.fromJson)
        .where((e) => e.isValid)
        .toList();
  }

  Future<void> saveUserSubmissions(List<CompensationEntry> entries) async {
    await _prefs.setStringList(
      submissionsKey,
      entries.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<CompensationEntry> addSubmission(CompensationEntry entry) async {
    final current = loadUserSubmissions();
    final withEntry = <CompensationEntry>[...current, entry];
    await saveUserSubmissions(withEntry);
    return entry;
  }

  Future<void> deleteSubmission(String id) async {
    final remaining =
        loadUserSubmissions().where((e) => e.id != id).toList();
    await saveUserSubmissions(remaining);
  }

  Future<void> clearSubmissions() => saveUserSubmissions(const <CompensationEntry>[]);

  List<CompensationEntry> getAllEntries() =>
      <CompensationEntry>[...seedEntries, ...loadUserSubmissions()];

  UserProfile loadProfile() {
    final raw = _prefs.getString(profileKey);
    if (raw == null || raw.isEmpty) return const UserProfile();
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const UserProfile();
    }
  }

  Future<void> saveProfile(UserProfile profile) =>
      _prefs.setString(profileKey, jsonEncode(profile.toJson()));

  List<ChecklistItem> loadChecklist() {
    final template = buildChecklist();
    final raw = _prefs.getString(checklistKey);
    if (raw == null || raw.isEmpty) return template;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final doneById = <String, bool>{
        for (final item in decoded)
          if (item is Map<String, dynamic>)
            item['id'] as String? ?? '': item['isDone'] as bool? ?? false,
      };
      return template
          .map((item) => item.copyWith(isDone: doneById[item.id] ?? false))
          .toList();
    } catch (_) {
      return template;
    }
  }

  Future<void> saveChecklist(List<ChecklistItem> items) =>
      _prefs.setString(checklistKey, jsonEncode(items.map((e) => e.toJson()).toList()));

  String loadThemeMode() => _prefs.getString(themeModeKey) ?? 'system';

  Future<void> saveThemeMode(String mode) => _prefs.setString(themeModeKey, mode);

  Future<void> resetAll() async {
    await Future.wait<void>([
      clearSubmissions(),
      _prefs.remove(profileKey),
      _prefs.remove(checklistKey),
      _prefs.remove(themeModeKey),
    ]);
  }
}

/// Convenience for creating an anonymized submission without any personal identifiers.
CompensationEntry buildAnonymousSubmission({
  required String role,
  required String city,
  required int experienceYears,
  required CompanySize companySize,
  required double baseSalary,
  required double variableBonus,
  required double equityAnnual,
}) {
  return CompensationEntry(
    id: 'user-${DateTime.now().microsecondsSinceEpoch}',
    role: role.trim(),
    city: city.trim(),
    experienceYears: experienceYears,
    companySize: companySize,
    baseSalary: baseSalary,
    variableBonus: variableBonus,
    equityAnnual: equityAnnual,
    year: DateTime.now().year,
    isUserSubmitted: true,
    createdAt: DateTime.now(),
  );
}
