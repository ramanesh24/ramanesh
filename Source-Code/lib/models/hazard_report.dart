import 'safety_enums.dart';

class HazardReport {
  const HazardReport({
    required this.id,
    required this.playgroundId,
    required this.playgroundName,
    this.inspectionId,
    required this.category,
    this.equipmentName = '',
    required this.title,
    required this.description,
    this.safetyObservations = '',
    required this.severity,
    required this.status,
    this.photoPath,
    this.extraPhotoPaths = const [],
    required this.reportedAt,
    this.resolvedAt,
    this.resolutionNote = '',
  });

  final String id;
  final String playgroundId;
  final String playgroundName;
  final String? inspectionId;
  final EquipmentCategory category;
  final String equipmentName;
  final String title;
  final String description;
  final String safetyObservations;
  final SafetySeverity severity;
  final HazardStatus status;
  final String? photoPath;
  final List<String> extraPhotoPaths;
  final DateTime reportedAt;
  final DateTime? resolvedAt;
  final String resolutionNote;

  List<String> get allPhotoPaths => [
    if (photoPath != null && photoPath!.isNotEmpty) photoPath!,
    ...extraPhotoPaths,
  ];

  bool get isRepairRequest => title.startsWith('Repair Request:');
  RepairPriority get repairPriority => RepairPriority.fromSeverity(severity);

  HazardReport copyWith({
    String? equipmentName,
    HazardStatus? status,
    DateTime? resolvedAt,
    bool clearResolvedAt = false,
    String? resolutionNote,
    SafetySeverity? severity,
    String? description,
    String? safetyObservations,
    String? photoPath,
    List<String>? extraPhotoPaths,
    bool clearPhoto = false,
  }) {
    return HazardReport(
      id: id,
      playgroundId: playgroundId,
      playgroundName: playgroundName,
      inspectionId: inspectionId,
      category: category,
      equipmentName: equipmentName ?? this.equipmentName,
      title: title,
      description: description ?? this.description,
      safetyObservations: safetyObservations ?? this.safetyObservations,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      extraPhotoPaths: clearPhoto
          ? const []
          : (extraPhotoPaths ?? this.extraPhotoPaths),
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
    'equipmentName': equipmentName,
    'title': title,
    'description': description,
    'safetyObservations': safetyObservations,
    'severity': severity.name,
    'status': status.name,
    'photoPath': photoPath,
    'extraPhotoPaths': extraPhotoPaths,
    'reportedAt': reportedAt.toIso8601String(),
    'resolvedAt': resolvedAt?.toIso8601String(),
    'resolutionNote': resolutionNote,
  };

  factory HazardReport.fromJson(Map<String, dynamic> json) {
    final extras = (json['extraPhotoPaths'] as List<dynamic>? ?? [])
        .whereType<String>()
        .where((p) => p.isNotEmpty)
        .toList();
    return HazardReport(
      id: json['id'] as String? ?? '',
      playgroundId: json['playgroundId'] as String? ?? '',
      playgroundName: json['playgroundName'] as String? ?? 'Unknown Playground',
      inspectionId: json['inspectionId'] as String?,
      category: EquipmentCategory.fromName(json['category'] as String?),
      equipmentName: json['equipmentName'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled hazard',
      description: json['description'] as String? ?? '',
      safetyObservations: json['safetyObservations'] as String? ?? '',
      severity: SafetySeverity.fromName(json['severity'] as String?),
      status: HazardStatus.fromName(json['status'] as String?),
      photoPath: json['photoPath'] as String?,
      extraPhotoPaths: extras,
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
