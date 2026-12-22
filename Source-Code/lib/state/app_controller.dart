import 'package:material_ui/material_ui.dart';

import '../data/compensation_repository.dart';
import '../data/negotiation_content.dart';
import '../models/company_size.dart';
import '../models/compensation_entry.dart';
import '../models/market_stats.dart';
import '../models/negotiation_models.dart';
import '../models/user_profile.dart';
import '../services/benchmark_service.dart';

/// Coordinates local repository, benchmark calculations and UI state.
class AppController extends ChangeNotifier {
  AppController(this._repository)
      : _profile = _repository.loadProfile(),
        _userSubmissions = _repository.loadUserSubmissions(),
        _checklist = _repository.loadChecklist(),
        _themeMode = _repository.loadThemeMode() {
    _entries = _repository.getAllEntries();
    if (_checklist.isEmpty) _checklist = buildChecklist();
  }

  final CompensationRepository _repository;

  UserProfile _profile;
  List<CompensationEntry> _userSubmissions;
  List<ChecklistItem> _checklist;
  String _themeMode;
  List<CompensationEntry> _entries = const <CompensationEntry>[];
  int selectedTab = 0;

  UserProfile get profile => _profile;
  List<CompensationEntry> get userSubmissions => List.unmodifiable(_userSubmissions);
  List<CompensationEntry> get allEntries => List.unmodifiable(_entries);
  List<ChecklistItem> get checklist => List.unmodifiable(_checklist);
  String get themeMode => _themeMode;

  ({List<CompensationEntry> entries, String scope}) get cohort =>
      BenchmarkService.benchmarkCohort(_entries, _profile);

  MarketStats? get stats =>
      BenchmarkService.computeStats(cohort.entries, userCompensation: _profile.totalCompensation);

  void setTab(int index) {
    if (index == selectedTab) return;
    selectedTab = index;
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile profile) async {
    _profile = profile;
    await _repository.saveProfile(profile);
    notifyListeners();
  }

  Future<void> submitAnonymousCompensation({
    required String role,
    required String city,
    required int experienceYears,
    required CompanySize companySize,
    required double baseSalary,
    required double variableBonus,
    required double equityAnnual,
  }) async {
    final entry = buildAnonymousSubmission(
      role: role,
      city: city,
      experienceYears: experienceYears,
      companySize: companySize,
      baseSalary: baseSalary,
      variableBonus: variableBonus,
      equityAnnual: equityAnnual,
    );
    await _repository.addSubmission(entry);
    _reloadEntries();
    notifyListeners();
  }

  Future<void> deleteSubmission(String id) async {
    await _repository.deleteSubmission(id);
    _reloadEntries();
    notifyListeners();
  }

  Future<void> toggleChecklist(String id) async {
    _checklist = _checklist
        .map((item) => item.id == id ? item.copyWith(isDone: !item.isDone) : item)
        .toList();
    await _repository.saveChecklist(_checklist);
    notifyListeners();
  }

  Future<void> setThemeMode(String mode) async {
    _themeMode = mode;
    await _repository.saveThemeMode(mode);
    notifyListeners();
  }

  Future<void> resetAllData() async {
    await _repository.resetAll();
    _profile = const UserProfile();
    _checklist = buildChecklist();
    _themeMode = 'system';
    _reloadEntries();
    notifyListeners();
  }

  void _reloadEntries() {
    _userSubmissions = _repository.loadUserSubmissions();
    _entries = _repository.getAllEntries();
  }
}

/// InheritedNotifier so screens rebuild whenever controller state changes.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this widget');
    return scope!.notifier!;
  }
}
