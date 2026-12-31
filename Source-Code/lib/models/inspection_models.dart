import 'safety_enums.dart';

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
  int get safeCount => passCount;
  int get needsRepairCount =>
      results.where((r) => r.status == CheckStatus.needsRepair).length;
  int get damagedCount =>
      results.where((r) => r.status == CheckStatus.issue).length;
  int get issueCount => results.where((r) => r.status.isFlagged).length;
  int get naCount => results.where((r) => r.status == CheckStatus.na).length;
  int get criticalIssueCount => results
      .where(
        (r) => r.status.isFlagged && r.severity == SafetySeverity.critical,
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
