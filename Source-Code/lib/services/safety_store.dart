import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/safety_catalog.dart';
import '../models/safety_models.dart';
import '../utils/formatters.dart';

class SafetyStore extends ChangeNotifier {
  SafetyStore._(this._prefs);

  static const _storageKey = 'playgroundlens_state_v1';

  final SharedPreferences _prefs;

  List<PlaygroundSite> _playgrounds = [];
  List<InspectionRecord> _inspections = [];
  List<HazardReport> _hazards = [];
  String _inspectorName = 'Parent / Inspector';
  ThemeMode _themeMode = ThemeMode.system;

  static Future<SafetyStore> create() async {
    final prefs = await SharedPreferences.getInstance();
    final store = SafetyStore._(prefs);
    store._loadOrSeed();
    return store;
  }

  /// Creates an in-memory store pre-loaded with demo data (handy for tests).
  @visibleForTesting
  static Future<SafetyStore> createWithPrefs(SharedPreferences prefs) async {
    final store = SafetyStore._(prefs);
    store._loadOrSeed();
    return store;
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
        return a.status == HazardStatus.open ? -1 : 1;
      }
      final severityCompare = b.severity.weight.compareTo(a.severity.weight);
      if (severityCompare != 0) return severityCompare;
      return b.reportedAt.compareTo(a.reportedAt);
    });
    return copy;
  }

  List<HazardReport> get openHazards =>
      hazards.where((h) => h.status == HazardStatus.open).toList();

  List<HazardReport> get criticalOpenHazards => openHazards
      .where(
        (h) =>
            h.severity == SafetySeverity.critical ||
            h.severity == SafetySeverity.high,
      )
      .toList();

  int get openHazardCount => openHazards.length;
  int get resolvedHazardCount =>
      _hazards.where((h) => h.status == HazardStatus.resolved).length;

  int get averageSafetyScore {
    if (_inspections.isEmpty) return 100;
    final total = _inspections.fold<int>(0, (sum, r) => sum + r.scorePercent);
    return (total / _inspections.length).round();
  }

  String get inspectorName => _inspectorName;
  ThemeMode get themeMode => _themeMode;

  PlaygroundSite? findPlayground(String id) {
    for (final site in _playgrounds) {
      if (site.id == id) return site;
    }
    return null;
  }

  List<InspectionRecord> inspectionsForPlayground(String playgroundId) =>
      inspections.where((r) => r.playgroundId == playgroundId).toList();

  int openHazardsForPlayground(String playgroundId) => _hazards
      .where(
        (h) => h.playgroundId == playgroundId && h.status == HazardStatus.open,
      )
      .length;

  void _loadOrSeed() {
    final raw = _prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        _playgrounds = (decoded['playgrounds'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(PlaygroundSite.fromJson)
            .toList();
        _inspections = (decoded['inspections'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(InspectionRecord.fromJson)
            .toList();
        _hazards = (decoded['hazards'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(HazardReport.fromJson)
            .toList();
        _inspectorName =
            (decoded['inspectorName'] as String?)?.trim().isNotEmpty == true
            ? (decoded['inspectorName'] as String).trim()
            : 'Parent / Inspector';
        final themeString = decoded['themeMode'] as String?;
        _themeMode = ThemeMode.values.firstWhere(
          (m) => m.name == themeString,
          orElse: () => ThemeMode.system,
        );
        if (_playgrounds.isNotEmpty ||
            _inspections.isNotEmpty ||
            _hazards.isNotEmpty) {
          return;
        }
      } catch (_) {
        // Corrupt local payload falls back to fresh seed data.
      }
    }
    _seed();
  }

  void _seed() {
    final now = DateTime.now();
    _playgrounds = SafetyCatalog.seedPlaygrounds(now);
    _inspections = SafetyCatalog.seedInspections(now);
    _hazards = SafetyCatalog.seedHazards(now);
    _persist();
  }

  Future<void> _persist() async {
    final payload = jsonEncode({
      'playgrounds': _playgrounds.map((p) => p.toJson()).toList(),
      'inspections': _inspections.map((i) => i.toJson()).toList(),
      'hazards': _hazards.map((h) => h.toJson()).toList(),
      'inspectorName': _inspectorName,
      'themeMode': _themeMode.name,
    });
    await _prefs.setString(_storageKey, payload);
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _persist();
    notifyListeners();
  }

  void setInspectorName(String name) {
    final trimmed = name.trim();
    _inspectorName = trimmed.isEmpty ? 'Parent / Inspector' : trimmed;
    _persist();
    notifyListeners();
  }

  PlaygroundSite addPlayground({
    required String name,
    required String location,
    required String ageGroup,
    required String surfaceType,
    String notes = '',
  }) {
    final site = PlaygroundSite(
      id: 'site-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      location: location.trim(),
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
        if (result.status == CheckStatus.issue) {
          offset++;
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
                  ? 'Flagged during ${record.playgroundName} safety inspection.'
                  : result.note.trim(),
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
    required String title,
    required String description,
    required SafetySeverity severity,
    String? photoPath,
  }) {
    final hazard = HazardReport(
      id: 'haz-${DateTime.now().microsecondsSinceEpoch}',
      playgroundId: playground.id,
      playgroundName: playground.name,
      category: category,
      title: title.trim(),
      description: description.trim(),
      severity: severity,
      status: HazardStatus.open,
      photoPath: photoPath,
      reportedAt: DateTime.now(),
    );
    _hazards.insert(0, hazard);
    _persist();
    notifyListeners();
    return hazard;
  }

  void resolveHazard(String id, {String resolutionNote = ''}) {
    final idx = _hazards.indexWhere((h) => h.id == id);
    if (idx == -1) return;
    _hazards[idx] = _hazards[idx].copyWith(
      status: HazardStatus.resolved,
      resolvedAt: DateTime.now(),
      resolutionNote: resolutionNote.trim(),
    );
    _persist();
    notifyListeners();
  }

  void reopenHazard(String id) {
    final idx = _hazards.indexWhere((h) => h.id == id);
    if (idx == -1) return;
    _hazards[idx] = _hazards[idx].copyWith(
      status: HazardStatus.open,
      clearResolvedAt: true,
    );
    _persist();
    notifyListeners();
  }

  void deleteHazard(String id) {
    _hazards.removeWhere((h) => h.id == id);
    _persist();
    notifyListeners();
  }

  void resetDemoData() {
    _seed();
    notifyListeners();
  }

  String formatInspectionReport(InspectionRecord record) {
    final buffer = StringBuffer()
      ..writeln('PLAYGROUNDLENS SAFETY INSPECTION REPORT')
      ..writeln('=======================================')
      ..writeln('Playground: ${record.playgroundName}')
      ..writeln('Date: ${SafetyFormatters.shortDateTime(record.timestamp)}')
      ..writeln('Inspector: ${record.inspectorName}')
      ..writeln('Safety Score: ${record.scorePercent}% (${record.verdict.label})')
      ..writeln(
        'Summary: ${record.passCount} Pass · ${record.issueCount} Issue · ${record.naCount} N/A',
      )
      ..writeln();

    final issues = record.results
        .where((r) => r.status == CheckStatus.issue)
        .toList();
    if (issues.isNotEmpty) {
      buffer.writeln('ISSUES FLAGGED:');
      for (final issue in issues) {
        buffer.writeln(
          '- [${issue.severity.label.toUpperCase()}] ${issue.category.label}: ${issue.title}',
        );
        if (issue.note.trim().isNotEmpty) {
          buffer.writeln('  Note: ${issue.note.trim()}');
        }
      }
      buffer.writeln();
    }

    if (record.overallNotes.trim().isNotEmpty) {
      buffer
        ..writeln('INSPECTOR NOTES:')
        ..writeln(record.overallNotes.trim())
        ..writeln();
    }

    buffer.writeln('Generated offline by PlaygroundLens.');
    return buffer.toString();
  }

  String formatOpenHazardsReport() {
    final list = openHazards;
    final buffer = StringBuffer()
      ..writeln('PLAYGROUNDLENS OPEN HAZARDS REPORT')
      ..writeln('==================================')
      ..writeln('Generated: ${SafetyFormatters.shortDateTime(DateTime.now())}')
      ..writeln('Total Open Hazards: ${list.length}')
      ..writeln();

    if (list.isEmpty) {
      buffer.writeln('No open hazards reported. All tracked items are resolved.');
      return buffer.toString();
    }

    for (final h in list) {
      buffer
        ..writeln(
          '- [${h.severity.label.toUpperCase()}] ${h.title} (${h.playgroundName})',
        )
        ..writeln(
          '  Category: ${h.category.label} | Reported: ${SafetyFormatters.shortDate(h.reportedAt)}',
        );
      if (h.description.isNotEmpty) {
        buffer.writeln('  Details: ${h.description}');
      }
      buffer.writeln();
    }
    buffer.writeln('Generated offline by PlaygroundLens.');
    return buffer.toString();
  }
}
