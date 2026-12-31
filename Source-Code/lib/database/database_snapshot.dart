import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

class DatabaseSnapshot {
  const DatabaseSnapshot({
    this.schemaVersion = currentSchemaVersion,
    required this.playgrounds,
    required this.inspections,
    required this.hazards,
    this.notifications = const [],
    this.inspectorName = defaultInspectorName,
    this.themeMode = ThemeMode.system,
    this.hasCompletedOnboarding = false,
    this.accountEmail,
    this.accountPhone,
    this.notifyDamageReports = true,
    this.notifyPendingRepairs = true,
    this.notifyCompletedMaintenance = true,
  });

  static const int currentSchemaVersion = 1;
  static const String defaultInspectorName = 'Parent / Inspector';

  final int schemaVersion;
  final List<PlaygroundSite> playgrounds;
  final List<InspectionRecord> inspections;
  final List<HazardReport> hazards;
  final List<AppNotification> notifications;
  final String inspectorName;
  final ThemeMode themeMode;
  final bool hasCompletedOnboarding;
  final String? accountEmail;
  final String? accountPhone;
  final bool notifyDamageReports;
  final bool notifyPendingRepairs;
  final bool notifyCompletedMaintenance;

  bool get isEmpty =>
      playgrounds.isEmpty &&
      inspections.isEmpty &&
      hazards.isEmpty &&
      notifications.isEmpty &&
      !hasCompletedOnboarding;

  int get storedPhotoCount {
    final paths = <String>{};
    for (final inspection in inspections) {
      for (final result in inspection.results) {
        if (result.photoPath != null && result.photoPath!.isNotEmpty) {
          paths.add(result.photoPath!);
        }
      }
    }
    for (final hazard in hazards) {
      paths.addAll(hazard.allPhotoPaths);
    }
    return paths.length;
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'playgrounds': playgrounds.map((p) => p.toJson()).toList(),
    'inspections': inspections.map((i) => i.toJson()).toList(),
    'hazards': hazards.map((h) => h.toJson()).toList(),
    'notifications': notifications.map((n) => n.toJson()).toList(),
    'inspectorName': inspectorName,
    'themeMode': themeMode.name,
    'hasCompletedOnboarding': hasCompletedOnboarding,
    'accountEmail': accountEmail,
    'accountPhone': accountPhone,
    'notifyDamageReports': notifyDamageReports,
    'notifyPendingRepairs': notifyPendingRepairs,
    'notifyCompletedMaintenance': notifyCompletedMaintenance,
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
      notifications: (json['notifications'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(AppNotification.fromJson)
          .toList(),
      inspectorName: (inspector != null && inspector.isNotEmpty)
          ? inspector
          : defaultInspectorName,
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == themeString,
        orElse: () => ThemeMode.system,
      ),
      hasCompletedOnboarding:
          json['hasCompletedOnboarding'] as bool? ?? false,
      accountEmail: json['accountEmail'] as String?,
      accountPhone: json['accountPhone'] as String?,
      notifyDamageReports: json['notifyDamageReports'] as bool? ?? true,
      notifyPendingRepairs: json['notifyPendingRepairs'] as bool? ?? true,
      notifyCompletedMaintenance:
          json['notifyCompletedMaintenance'] as bool? ?? true,
    );
  }
}
