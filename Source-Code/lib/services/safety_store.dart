import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/database.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import 'report_service.dart';

class SafetyStore extends ChangeNotifier {
  SafetyStore._(this._database) {
    _applySnapshot(_database.loadOrSeed());
  }

  final LocalDatabase _database;

  List<PlaygroundSite> _playgrounds = [];
  List<InspectionRecord> _inspections = [];
  List<HazardReport> _hazards = [];
  String _inspectorName = DatabaseSnapshot.defaultInspectorName;
  ThemeMode _themeMode = ThemeMode.system;
  bool _hasCompletedOnboarding = false;
  String? _accountEmail;
  String? _accountPhone;

  static Future<SafetyStore> create() async {
    final database = await LocalDatabase.open();
    return SafetyStore._(database);
  }

  /// Creates a store backed by the provided [SharedPreferences] (useful for tests).
  @visibleForTesting
  static Future<SafetyStore> createWithPrefs(SharedPreferences prefs) async {
    return SafetyStore._(LocalDatabase(prefs));
  }

  List<PlaygroundSite> get playgrounds => List.unmodifiable(_playgrounds);

  List<InspectionRecord> get inspections {
    final copy = [..._inspections];
    copy.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return copy;
  }

  List<HazardReport> get hazards {
    final copy = [..._hazards];
    copy.sort((a, b) {
      if (a.status != b.status) {
        int rank(HazardStatus s) => switch (s) {
          HazardStatus.open => 0,
          HazardStatus.inProgress => 1,
          HazardStatus.resolved => 2,
        };
        return rank(a.status).compareTo(rank(b.status));
      }
      final severityCompare = b.severity.weight.compareTo(a.severity.weight);
      if (severityCompare != 0) return severityCompare;
      return b.reportedAt.compareTo(a.reportedAt);
    });
    return copy;
  }

  List<HazardReport> get openHazards =>
      hazards.where((h) => h.status.isActive).toList();

  List<HazardReport> get criticalOpenHazards => openHazards
      .where(
        (h) =>
            h.severity == SafetySeverity.critical ||
            h.severity == SafetySeverity.high,
      )
      .toList();

  int get openHazardCount => openHazards.length;
  int get inProgressRepairCount =>
      _hazards.where((h) => h.status == HazardStatus.inProgress).length;
  int get resolvedHazardCount =>
      _hazards.where((h) => h.status == HazardStatus.resolved).length;

  int get totalInspectionCount => _inspections.length;

  /// Unique equipment zones (playground + category) with active open hazards.
  int get damagedEquipmentCount => openHazards
      .map((h) => '${h.playgroundId}:${h.category.name}')
      .toSet()
      .length;

  int get pendingRepairCount => openHazardCount;
  int get completedRepairCount => resolvedHazardCount;

  double get repairCompletionRate {
    final total = pendingRepairCount + completedRepairCount;
    if (total == 0) return 1.0;
    return completedRepairCount / total;
  }

  int get averageSafetyScore {
    if (_inspections.isEmpty) return 100;
    final total = _inspections.fold<int>(0, (sum, r) => sum + r.scorePercent);
    return (total / _inspections.length).round();
  }

  String get inspectorName => _inspectorName;
  ThemeMode get themeMode => _themeMode;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  String? get accountEmail => _accountEmail;
  String? get accountPhone => _accountPhone;

  PlaygroundSite? findPlayground(String id) {
    for (final site in _playgrounds) {
      if (site.id == id) return site;
    }
    return null;
  }

  List<InspectionRecord> inspectionsForPlayground(String playgroundId) =>
      inspections.where((r) => r.playgroundId == playgroundId).toList();

  int openHazardsForPlayground(String playgroundId) => _hazards
      .where((h) => h.playgroundId == playgroundId && h.status.isActive)
      .length;

  void _applySnapshot(DatabaseSnapshot snapshot) {
    _playgrounds = [...snapshot.playgrounds];
    _inspections = [...snapshot.inspections];
    _hazards = [...snapshot.hazards];
    _inspectorName = snapshot.inspectorName;
    _themeMode = snapshot.themeMode;
    _hasCompletedOnboarding = snapshot.hasCompletedOnboarding;
    _accountEmail = snapshot.accountEmail;
    _accountPhone = snapshot.accountPhone;
  }

  Future<void> _persist() {
    return _database.save(
      DatabaseSnapshot(
        playgrounds: _playgrounds,
        inspections: _inspections,
        hazards: _hazards,
        inspectorName: _inspectorName,
        themeMode: _themeMode,
        hasCompletedOnboarding: _hasCompletedOnboarding,
        accountEmail: _accountEmail,
        accountPhone: _accountPhone,
      ),
    );
  }

  void completeOnboarding() {
    _hasCompletedOnboarding = true;
    _persist();
    notifyListeners();
  }

  void registerLocal({
    required String name,
    required String email,
    required String phone,
  }) {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    final trimmedPhone = phone.trim();
    if (trimmedName.isNotEmpty) {
      _inspectorName = trimmedName;
    }
    _accountEmail = trimmedEmail.isEmpty ? null : trimmedEmail;
    _accountPhone = trimmedPhone.isEmpty ? null : trimmedPhone;
    _hasCompletedOnboarding = true;
    _persist();
    notifyListeners();
  }

  void signInLocal({required String name, required String email}) {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isNotEmpty) {
      _inspectorName = trimmedName;
    } else if (trimmedEmail.contains('@')) {
      final prefix = trimmedEmail.split('@').first;
      if (prefix.isNotEmpty) {
        _inspectorName = prefix[0].toUpperCase() + prefix.substring(1);
      }
    }
    _accountEmail = trimmedEmail.isEmpty ? null : trimmedEmail;
    _hasCompletedOnboarding = true;
    _persist();
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _persist();
    notifyListeners();
  }

  void setInspectorName(String name) {
    final trimmed = name.trim();
    _inspectorName = trimmed.isEmpty
        ? DatabaseSnapshot.defaultInspectorName
        : trimmed;
    _persist();
    notifyListeners();
  }

  PlaygroundSite addPlayground({
    required String name,
    required String location,
    String address = '',
    DateTime? inspectionDate,
    required String ageGroup,
    required String surfaceType,
    String notes = '',
  }) {
    final site = PlaygroundSite(
      id: 'site-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      location: location.trim(),
      address: address.trim(),
      inspectionDate: inspectionDate,
      ageGroup: ageGroup,
      surfaceType: surfaceType,
      notes: notes.trim(),
      createdAt: DateTime.now(),
    );
    _playgrounds.insert(0, site);
    _persist();
    notifyListeners();
    return site;
  }

  void updatePlayground(PlaygroundSite updated) {
    final idx = _playgrounds.indexWhere((p) => p.id == updated.id);
    if (idx == -1) return;
    _playgrounds[idx] = updated;
    _persist();
    notifyListeners();
  }

  void deletePlayground(String id) {
    _playgrounds.removeWhere((p) => p.id == id);
    _persist();
    notifyListeners();
  }

  InspectionRecord saveInspection({
    required PlaygroundSite playground,
    required List<EquipmentCategory> equipmentCategories,
    required String inspectorName,
    required List<InspectionCheckResult> results,
    String overallNotes = '',
    bool createHazardsFromIssues = true,
  }) {
    final now = DateTime.now();
    final scoring = SafetyFormatters.calculateScore(results);
    final record = InspectionRecord(
      id: 'insp-${now.microsecondsSinceEpoch}',
      playgroundId: playground.id,
      playgroundName: playground.name,
      equipmentCategories: equipmentCategories,
      inspectorName: inspectorName.trim().isEmpty
          ? _inspectorName
          : inspectorName.trim(),
      timestamp: now,
      results: results,
      overallNotes: overallNotes.trim(),
      scorePercent: scoring.scorePercent,
      verdict: scoring.verdict,
    );
    _inspections.insert(0, record);

    if (createHazardsFromIssues) {
      var offset = 0;
      for (final result in results) {
        if (result.status.isFlagged) {
          offset++;
          final prefix = result.status == CheckStatus.needsRepair
              ? 'Needs repair'
              : 'Damaged';
          _hazards.insert(
            0,
            HazardReport(
              id: 'haz-${now.microsecondsSinceEpoch}-$offset',
              playgroundId: playground.id,
              playgroundName: playground.name,
              inspectionId: record.id,
              category: result.category,
              title: result.title,
              description: result.note.trim().isEmpty
                  ? '$prefix — flagged during ${record.playgroundName} safety inspection.'
                  : '$prefix — ${result.note.trim()}',
              severity: result.severity,
              status: HazardStatus.open,
              photoPath: result.photoPath,
              reportedAt: now,
            ),
          );
        }
      }
    }

    _persist();
    notifyListeners();
    return record;
  }

  void deleteInspection(String id) {
    _inspections.removeWhere((r) => r.id == id);
    _persist();
    notifyListeners();
  }

  HazardReport addHazard({
    required PlaygroundSite playground,
    required EquipmentCategory category,
    String equipmentName = '',
    required String title,
    required String description,
    String safetyObservations = '',
    required SafetySeverity severity,
    String? photoPath,
    List<String> extraPhotoPaths = const [],
  }) {
    final hazard = HazardReport(
      id: 'haz-${DateTime.now().microsecondsSinceEpoch}',
      playgroundId: playground.id,
      playgroundName: playground.name,
      category: category,
      equipmentName: equipmentName.trim(),
      title: title.trim(),
      description: description.trim(),
      safetyObservations: safetyObservations.trim(),
      severity: severity,
      status: HazardStatus.open,
      photoPath: photoPath,
      extraPhotoPaths: extraPhotoPaths,
      reportedAt: DateTime.now(),
    );
    _hazards.insert(0, hazard);
    _persist();
    notifyListeners();
    return hazard;
  }

  void updateHazardStatus(
    String id,
    HazardStatus status, {
    String? resolutionNote,
  }) {
    final idx = _hazards.indexWhere((h) => h.id == id);
    if (idx == -1) return;
    if (status == HazardStatus.resolved) {
      _hazards[idx] = _hazards[idx].copyWith(
        status: HazardStatus.resolved,
        resolvedAt: DateTime.now(),
        resolutionNote: resolutionNote?.trim() ?? _hazards[idx].resolutionNote,
      );
    } else {
      _hazards[idx] = _hazards[idx].copyWith(
        status: status,
        clearResolvedAt: true,
      );
    }
    _persist();
    notifyListeners();
  }

  void resolveHazard(String id, {String resolutionNote = ''}) {
    updateHazardStatus(
      id,
      HazardStatus.resolved,
      resolutionNote: resolutionNote,
    );
  }

  void reopenHazard(String id) {
    updateHazardStatus(id, HazardStatus.open);
  }

  void deleteHazard(String id) {
    _hazards.removeWhere((h) => h.id == id);
    _persist();
    notifyListeners();
  }

  void resetDemoData() {
    _applySnapshot(_database.resetToSeed());
    notifyListeners();
  }

  String formatInspectionReport(InspectionRecord record) =>
      ReportService.formatInspectionReport(record);

  String formatOpenHazardsReport() =>
      ReportService.formatOpenHazardsReport(openHazards);
}
