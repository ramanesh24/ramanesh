import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

class DatabaseSnapshot {
  const DatabaseSnapshot({
    this.schemaVersion = currentSchemaVersion,
    required this.playgrounds,
    required this.inspections,
    required this.hazards,
    this.inspectorName = defaultInspectorName,
    this.themeMode = ThemeMode.system,
  });

  static const int currentSchemaVersion = 1;
  static const String defaultInspectorName = 'Parent / Inspector';

  final int schemaVersion;
  final List<PlaygroundSite> playgrounds;
  final List<InspectionRecord> inspections;
  final List<HazardReport> hazards;
  final String inspectorName;
  final ThemeMode themeMode;

  bool get isEmpty =>
      playgrounds.isEmpty && inspections.isEmpty && hazards.isEmpty;

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'playgrounds': playgrounds.map((p) => p.toJson()).toList(),
    'inspections': inspections.map((i) => i.toJson()).toList(),
    'hazards': hazards.map((h) => h.toJson()).toList(),
    'inspectorName': inspectorName,
    'themeMode': themeMode.name,
  };

  factory DatabaseSnapshot.fromJson(Map<String, dynamic> json) {
    final inspector = (json['inspectorName'] as String?)?.trim();
    final themeString = json['themeMode'] as String?;

    return DatabaseSnapshot(
      schemaVersion:
          (json['schemaVersion'] as num?)?.toInt() ?? currentSchemaVersion,
      playgrounds: (json['playgrounds'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(PlaygroundSite.fromJson)
          .toList(),
      inspections: (json['inspections'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(InspectionRecord.fromJson)
          .toList(),
      hazards: (json['hazards'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(HazardReport.fromJson)
          .toList(),
      inspectorName: (inspector != null && inspector.isNotEmpty)
          ? inspector
          : defaultInspectorName,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == themeString,
        orElse: () => ThemeMode.system,
      ),
    );
  }
}
