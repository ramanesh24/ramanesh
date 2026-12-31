import 'package:material_ui/material_ui.dart';

enum SafetySeverity {
  low('Low', 1),
  medium('Medium', 2),
  high('High', 3),
  critical('Critical', 4);

  const SafetySeverity(this.label, this.weight);

  final String label;
  final int weight;

  static SafetySeverity fromName(String? value) {
    return SafetySeverity.values.firstWhere(
      (item) => item.name == value,
      orElse: () => SafetySeverity.medium,
    );
  }
}

enum CheckStatus {
  pending('Unchecked'),
  pass('Pass'),
  issue('Issue'),
  na('N/A');

  const CheckStatus(this.label);

  final String label;

  static CheckStatus fromName(String? value) {
    return CheckStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => CheckStatus.pending,
    );
  }
}

enum HazardStatus {
  open('Open'),
  resolved('Resolved');

  const HazardStatus(this.label);

  final String label;

  static HazardStatus fromName(String? value) {
    return HazardStatus.values.firstWhere(
      (item) => item.name == value,
      orElse: () => HazardStatus.open,
    );
  }
}

enum InspectionVerdict {
  safe('Safe to Play'),
  monitor('Monitor Closely'),
  actionNeeded('Action Needed');

  const InspectionVerdict(this.label);

  final String label;

  static InspectionVerdict fromName(String? value) {
    return InspectionVerdict.values.firstWhere(
      (item) => item.name == value,
      orElse: () => InspectionVerdict.monitor,
    );
  }
}

enum EquipmentCategory {
  swings('Swings', Icons.airline_seat_recline_normal),
  slide('Slides', Icons.trending_down_rounded),
  climber('Climbers', Icons.grid_4x4_rounded),
  surfacing('Surfacing', Icons.layers_outlined),
  seesawSpinner('Seesaws & Spinners', Icons.rotate_right_rounded),
  fencingGate('Fencing & Gates', Icons.fence_rounded),
  sandbox('Sandboxes', Icons.beach_access_outlined),
  general('General Area', Icons.park_outlined);

  const EquipmentCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  static EquipmentCategory fromName(String? value) {
    return EquipmentCategory.values.firstWhere(
      (item) => item.name == value,
      orElse: () => EquipmentCategory.general,
    );
  }
}

class ChecklistTemplateItem {
  const ChecklistTemplateItem({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.inspectionTip,
    required this.defaultSeverity,
  });

  final String id;
  final EquipmentCategory category;
  final String title;
  final String description;
  final String inspectionTip;
  final SafetySeverity defaultSeverity;
}

class PlaygroundSite {
  const PlaygroundSite({
    required this.id,
    required this.name,
    required this.location,
    required this.ageGroup,
    required this.surfaceType,
    this.notes = '',
    required this.createdAt,
  });

  final String id;
  final String name;
  final String location;
  final String ageGroup;
  final String surfaceType;
  final String notes;
  final DateTime createdAt;

  PlaygroundSite copyWith({
    String? name,
    String? location,
    String? ageGroup,
    String? surfaceType,
    String? notes,
  }) {
    return PlaygroundSite(
      id: id,
      name: name ?? this.name,
      location: location ?? this.location,
      ageGroup: ageGroup ?? this.ageGroup,
      surfaceType: surfaceType ?? this.surfaceType,
      notes: notes ?? this.notes,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'location': location,
    'ageGroup': ageGroup,
    'surfaceType': surfaceType,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
  };

  factory PlaygroundSite.fromJson(Map<String, dynamic> json) {
    return PlaygroundSite(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unnamed Playground',
      location: json['location'] as String? ?? '',
      ageGroup: json['ageGroup'] as String? ?? 'All ages',
      surfaceType: json['surfaceType'] as String? ?? 'Engineered Wood Fiber',
      notes: json['notes'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class InspectionCheckResult {
  const InspectionCheckResult({
    required this.templateId,
    required this.title,
    required this.category,
    required this.status,
    required this.severity,
    this.note = '',
    this.photoPath,
  });

  final String templateId;
  final String title;
  final EquipmentCategory category;
  final CheckStatus status;
  final SafetySeverity severity;
  final String note;
  final String? photoPath;

  InspectionCheckResult copyWith({
    CheckStatus? status,
    SafetySeverity? severity,
    String? note,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return InspectionCheckResult(
      templateId: templateId,
      title: title,
      category: category,
      status: status ?? this.status,
      severity: severity ?? this.severity,
      note: note ?? this.note,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }

  Map<String, dynamic> toJson() => {
    'templateId': templateId,
    'title': title,
    'category': category.name,
    'status': status.name,
    'severity': severity.name,
    'note': note,
    'photoPath': photoPath,
  };

  factory InspectionCheckResult.fromJson(Map<String, dynamic> json) {
    return InspectionCheckResult(
      templateId: json['templateId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      category: EquipmentCategory.fromName(json['category'] as String?),
      status: CheckStatus.fromName(json['status'] as String?),
      severity: SafetySeverity.fromName(json['severity'] as String?),
      note: json['note'] as String? ?? '',
      photoPath: json['photoPath'] as String?,
    );
  }
}

class InspectionRecord {
  const InspectionRecord({
    required this.id,
    required this.playgroundId,
    required this.playgroundName,
    required this.equipmentCategories,
    required this.inspectorName,
    required this.timestamp,
    required this.results,
    this.overallNotes = '',
    required this.scorePercent,
    required this.verdict,
  });

  final String id;
  final String playgroundId;
  final String playgroundName;
  final List<EquipmentCategory> equipmentCategories;
  final String inspectorName;
  final DateTime timestamp;
  final List<InspectionCheckResult> results;
  final String overallNotes;
  final int scorePercent;
  final InspectionVerdict verdict;

  int get passCount => results.where((r) => r.status == CheckStatus.pass).length;
  int get issueCount =>
      results.where((r) => r.status == CheckStatus.issue).length;
  int get naCount => results.where((r) => r.status == CheckStatus.na).length;
  int get criticalIssueCount => results
      .where(
        (r) =>
            r.status == CheckStatus.issue &&
            r.severity == SafetySeverity.critical,
      )
      .length;

  Map<String, dynamic> toJson() => {
    'id': id,
    'playgroundId': playgroundId,
    'playgroundName': playgroundName,
    'equipmentCategories': equipmentCategories.map((c) => c.name).toList(),
    'inspectorName': inspectorName,
    'timestamp': timestamp.toIso8601String(),
    'results': results.map((r) => r.toJson()).toList(),
    'overallNotes': overallNotes,
    'scorePercent': scorePercent,
    'verdict': verdict.name,
  };

  factory InspectionRecord.fromJson(Map<String, dynamic> json) {
    final categories = (json['equipmentCategories'] as List<dynamic>? ?? [])
        .map((item) => EquipmentCategory.fromName(item as String?))
        .toList();
    final results = (json['results'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(InspectionCheckResult.fromJson)
        .toList();
    return InspectionRecord(
      id: json['id'] as String? ?? '',
      playgroundId: json['playgroundId'] as String? ?? '',
      playgroundName: json['playgroundName'] as String? ?? 'Unknown Playground',
      equipmentCategories: categories,
      inspectorName: json['inspectorName'] as String? ?? 'Inspector',
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      results: results,
      overallNotes: json['overallNotes'] as String? ?? '',
      scorePercent: (json['scorePercent'] as num?)?.toInt() ?? 0,
      verdict: InspectionVerdict.fromName(json['verdict'] as String?),
    );
  }
}

class HazardReport {
  const HazardReport({
    required this.id,
    required this.playgroundId,
    required this.playgroundName,
    this.inspectionId,
    required this.category,
    required this.title,
    required this.description,
    required this.severity,
    required this.status,
    this.photoPath,
    required this.reportedAt,
    this.resolvedAt,
    this.resolutionNote = '',
  });

  final String id;
  final String playgroundId;
  final String playgroundName;
  final String? inspectionId;
  final EquipmentCategory category;
  final String title;
  final String description;
  final SafetySeverity severity;
  final HazardStatus status;
  final String? photoPath;
  final DateTime reportedAt;
  final DateTime? resolvedAt;
  final String resolutionNote;

  HazardReport copyWith({
    HazardStatus? status,
    DateTime? resolvedAt,
    bool clearResolvedAt = false,
    String? resolutionNote,
    SafetySeverity? severity,
    String? description,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return HazardReport(
      id: id,
      playgroundId: playgroundId,
      playgroundName: playgroundName,
      inspectionId: inspectionId,
      category: category,
      title: title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      reportedAt: reportedAt,
      resolvedAt: clearResolvedAt ? null : (resolvedAt ?? this.resolvedAt),
      resolutionNote: resolutionNote ?? this.resolutionNote,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'playgroundId': playgroundId,
    'playgroundName': playgroundName,
    'inspectionId': inspectionId,
    'category': category.name,
    'title': title,
    'description': description,
    'severity': severity.name,
    'status': status.name,
    'photoPath': photoPath,
    'reportedAt': reportedAt.toIso8601String(),
    'resolvedAt': resolvedAt?.toIso8601String(),
    'resolutionNote': resolutionNote,
  };

  factory HazardReport.fromJson(Map<String, dynamic> json) {
    return HazardReport(
      id: json['id'] as String? ?? '',
      playgroundId: json['playgroundId'] as String? ?? '',
      playgroundName: json['playgroundName'] as String? ?? 'Unknown Playground',
      inspectionId: json['inspectionId'] as String?,
      category: EquipmentCategory.fromName(json['category'] as String?),
      title: json['title'] as String? ?? 'Untitled hazard',
      description: json['description'] as String? ?? '',
      severity: SafetySeverity.fromName(json['severity'] as String?),
      status: HazardStatus.fromName(json['status'] as String?),
      photoPath: json['photoPath'] as String?,
      reportedAt:
          DateTime.tryParse(json['reportedAt'] as String? ?? '') ??
          DateTime.now(),
      resolvedAt: json['resolvedAt'] != null
          ? DateTime.tryParse(json['resolvedAt'] as String)
          : null,
      resolutionNote: json['resolutionNote'] as String? ?? '',
    );
  }
}

class SafetyGuideTopic {
  const SafetyGuideTopic({
    required this.id,
    required this.title,
    required this.category,
    required this.keyMeasurement,
    required this.summary,
    required this.whyItMatters,
    required this.checkSteps,
    required this.icon,
  });

  final String id;
  final String title;
  final String category;
  final String keyMeasurement;
  final String summary;
  final String whyItMatters;
  final List<String> checkSteps;
  final IconData icon;
}

class SurfaceRequirement {
  const SurfaceRequirement({
    required this.name,
    required this.isLooseFill,
    required this.maxHeightFeetFor6In,
    required this.maxHeightFeetFor9In,
    required this.maxHeightFeetFor12In,
    required this.maintenanceTip,
  });

  final String name;
  final bool isLooseFill;
  final double maxHeightFeetFor6In;
  final double maxHeightFeetFor9In;
  final double maxHeightFeetFor12In;
  final String maintenanceTip;
}
