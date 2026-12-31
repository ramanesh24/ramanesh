import '../models/models.dart';
import 'database_snapshot.dart';

abstract final class SeedData {
  static DatabaseSnapshot create({DateTime? now}) {
    final reference = now ?? DateTime.now();
    return DatabaseSnapshot(
      playgrounds: playgrounds(reference),
      inspections: inspections(reference),
      hazards: hazards(reference),
      notifications: notifications(reference),
    );
  }

  static List<AppNotification> notifications(DateTime now) => [
    AppNotification(
      id: 'notif-301',
      type: NotificationType.damageReport,
      title: 'New damage report logged',
      message: 'Worn S-hook on swing bay 2 flagged as Critical.',
      playgroundName: 'Maple Grove Park',
      timestamp: now.subtract(const Duration(hours: 2)),
      isRead: false,
    ),
    AppNotification(
      id: 'notif-302',
      type: NotificationType.pendingRepair,
      title: 'Pending repairs need attention',
      message: '3 active repair items are awaiting completion across playgrounds.',
      playgroundName: 'All Playgrounds',
      timestamp: now.subtract(const Duration(hours: 6)),
      isRead: false,
    ),
    AppNotification(
      id: 'notif-303',
      type: NotificationType.completedMaintenance,
      title: 'Maintenance work completed',
      message: 'Missing bolt cover on climber deck replaced and torque verified.',
      playgroundName: 'Oakwood Elementary Yard',
      timestamp: now.subtract(const Duration(days: 3)),
      isRead: true,
    ),
  ];

  static List<PlaygroundSite> playgrounds(DateTime now) => [
    PlaygroundSite(
      id: 'site-maple-grove',
      name: 'Maple Grove Park',
      location: 'Northwood District',
      address: '412 Northwood Ave & 4th St',
      inspectionDate: now.subtract(const Duration(days: 2)),
      ageGroup: 'All ages',
      surfaceType: 'Engineered Wood Fiber',
      notes: 'Separate toddler swing bay near the east pavilion.',
      createdAt: now.subtract(const Duration(days: 28)),
    ),
    PlaygroundSite(
      id: 'site-oakwood-school',
      name: 'Oakwood Elementary Yard',
      location: 'West Campus Play Zone',
      address: '210 Oakwood Dr',
      inspectionDate: now.subtract(const Duration(days: 5)),
      ageGroup: '5–12 years',
      surfaceType: 'Poured-in-Place Rubber',
      notes: 'Primary climbing structure inspected weekly before Monday recess.',
      createdAt: now.subtract(const Duration(days: 19)),
    ),
    PlaygroundSite(
      id: 'site-sunny-hill',
      name: 'Sunny Hill Toddler Area',
      location: 'East Park Entrance',
      address: '88 Sunny Hill Blvd',
      inspectionDate: now.subtract(const Duration(days: 1)),
      ageGroup: '2–5 years',
      surfaceType: 'Wood Mulch',
      notes: 'Fenced enclosure with covered sandbox; monitor gate latch.',
      createdAt: now.subtract(const Duration(days: 12)),
    ),
  ];

  static List<InspectionRecord> inspections(DateTime now) => [
    InspectionRecord(
      id: 'insp-101',
      playgroundId: 'site-maple-grove',
      playgroundName: 'Maple Grove Park',
      equipmentCategories: const [
        EquipmentCategory.swings,
        EquipmentCategory.slide,
        EquipmentCategory.surfacing,
      ],
      inspectorName: 'Community Inspector',
      timestamp: now.subtract(const Duration(days: 2, hours: 3)),
      overallNotes:
          'Main slide and surfacing in good shape. Bay 2 swing S-hook shows wear and needs replacement before weekend crowd.',
      scorePercent: 83,
      verdict: InspectionVerdict.actionNeeded,
      results: const [
        InspectionCheckResult(
          templateId: 'sw-hooks',
          title: 'S-hooks & shackles closed',
          category: EquipmentCategory.swings,
          status: CheckStatus.issue,
          severity: SafetySeverity.critical,
          note: 'Bay 2 left hanger S-hook has noticeable wear and slight gap.',
        ),
        InspectionCheckResult(
          templateId: 'sw-chains',
          title: 'Chains, ropes & straps intact',
          category: EquipmentCategory.swings,
          status: CheckStatus.pass,
          severity: SafetySeverity.critical,
        ),
        InspectionCheckResult(
          templateId: 'sw-seats',
          title: 'Seats free of cracks or sharp edges',
          category: EquipmentCategory.swings,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        InspectionCheckResult(
          templateId: 'sw-clearance',
          title: 'Clear swing fall zone',
          category: EquipmentCategory.swings,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        InspectionCheckResult(
          templateId: 'sl-chute',
          title: 'Slide bed smooth & undamaged',
          category: EquipmentCategory.slide,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        InspectionCheckResult(
          templateId: 'sl-heat',
          title: 'Surface temperature safe',
          category: EquipmentCategory.slide,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        InspectionCheckResult(
          templateId: 'sl-steps',
          title: 'Steps & guardrails sturdy',
          category: EquipmentCategory.slide,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        InspectionCheckResult(
          templateId: 'sl-landing',
          title: 'Soft, level landing area',
          category: EquipmentCategory.slide,
          status: CheckStatus.issue,
          severity: SafetySeverity.high,
          note: 'Kick-out trough at bottom of blue slide measures ~5 in deep.',
        ),
        InspectionCheckResult(
          templateId: 'sf-depth',
          title: 'Adequate shock-absorbing depth',
          category: EquipmentCategory.surfacing,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        InspectionCheckResult(
          templateId: 'sf-compaction',
          title: 'Surface loose, intact & trip-free',
          category: EquipmentCategory.surfacing,
          status: CheckStatus.pass,
          severity: SafetySeverity.medium,
        ),
        InspectionCheckResult(
          templateId: 'sf-hazards',
          title: 'Free of glass & sharp debris',
          category: EquipmentCategory.surfacing,
          status: CheckStatus.pass,
          severity: SafetySeverity.critical,
        ),
        InspectionCheckResult(
          templateId: 'sf-drainage',
          title: 'Proper drainage & no standing water',
          category: EquipmentCategory.surfacing,
          status: CheckStatus.pass,
          severity: SafetySeverity.medium,
        ),
      ],
    ),
    InspectionRecord(
      id: 'insp-102',
      playgroundId: 'site-oakwood-school',
      playgroundName: 'Oakwood Elementary Yard',
      equipmentCategories: const [
        EquipmentCategory.climber,
        EquipmentCategory.general,
      ],
      inspectorName: 'Community Inspector',
      timestamp: now.subtract(const Duration(days: 5)),
      overallNotes:
          'All climber railings and footings passed inspection. One bolt cap missing near upper platform.',
      scorePercent: 88,
      verdict: InspectionVerdict.monitor,
      results: const [
        InspectionCheckResult(
          templateId: 'cl-guardrails',
          title: 'Guardrails & barriers complete',
          category: EquipmentCategory.climber,
          status: CheckStatus.pass,
          severity: SafetySeverity.critical,
        ),
        InspectionCheckResult(
          templateId: 'cl-entrapment',
          title: 'No head/neck entrapment gaps',
          category: EquipmentCategory.climber,
          status: CheckStatus.pass,
          severity: SafetySeverity.critical,
        ),
        InspectionCheckResult(
          templateId: 'cl-anchors',
          title: 'Footings & posts firmly anchored',
          category: EquipmentCategory.climber,
          status: CheckStatus.pass,
          severity: SafetySeverity.critical,
        ),
        InspectionCheckResult(
          templateId: 'cl-entanglement',
          title: 'No snag or entanglement points',
          category: EquipmentCategory.climber,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        InspectionCheckResult(
          templateId: 'gn-age-signage',
          title: 'Age-appropriate zones & signage',
          category: EquipmentCategory.general,
          status: CheckStatus.pass,
          severity: SafetySeverity.low,
        ),
        InspectionCheckResult(
          templateId: 'gn-hardware',
          title: 'No missing caps or rusted hardware',
          category: EquipmentCategory.general,
          status: CheckStatus.issue,
          severity: SafetySeverity.medium,
          note: 'Missing plastic bolt cover on south deck corner post.',
        ),
        InspectionCheckResult(
          templateId: 'gn-visibility',
          title: 'Clear sightlines & safe shade',
          category: EquipmentCategory.general,
          status: CheckStatus.pass,
          severity: SafetySeverity.medium,
        ),
        InspectionCheckResult(
          templateId: 'gn-benches',
          title: 'Benches, bins & water safe',
          category: EquipmentCategory.general,
          status: CheckStatus.pass,
          severity: SafetySeverity.low,
        ),
      ],
    ),
  ];

  static List<HazardReport> hazards(DateTime now) => [
    HazardReport(
      id: 'haz-201',
      playgroundId: 'site-maple-grove',
      playgroundName: 'Maple Grove Park',
      inspectionId: 'insp-101',
      category: EquipmentCategory.swings,
      title: 'Worn S-hook on swing bay 2',
      description:
          'Left hanger S-hook shows thinning metal and a slight opening. Tag swing out of service until replaced.',
      severity: SafetySeverity.critical,
      status: HazardStatus.open,
      reportedAt: now.subtract(const Duration(days: 2, hours: 3)),
    ),
    HazardReport(
      id: 'haz-202',
      playgroundId: 'site-maple-grove',
      playgroundName: 'Maple Grove Park',
      inspectionId: 'insp-101',
      category: EquipmentCategory.slide,
      title: 'Compacted pit at slide landing',
      description:
          'Wood fiber displaced beneath blue spiral slide exit; measured depth is only 5 inches.',
      severity: SafetySeverity.high,
      status: HazardStatus.open,
      reportedAt: now.subtract(const Duration(days: 2, hours: 2)),
    ),
    HazardReport(
      id: 'haz-203',
      playgroundId: 'site-sunny-hill',
      playgroundName: 'Sunny Hill Toddler Area',
      category: EquipmentCategory.fencingGate,
      title: 'Slow self-closing gate latch',
      description:
          'North entry gate stops 2 inches short of latching on light release. Spring hinge needs tension adjustment.',
      severity: SafetySeverity.high,
      status: HazardStatus.open,
      reportedAt: now.subtract(const Duration(days: 1, hours: 6)),
    ),
    HazardReport(
      id: 'haz-204',
      playgroundId: 'site-oakwood-school',
      playgroundName: 'Oakwood Elementary Yard',
      inspectionId: 'insp-102',
      category: EquipmentCategory.general,
      title: 'Missing bolt cover on climber deck',
      description:
          'Blue plastic cap popped off south deck post bolt. Replaced from maintenance kit.',
      severity: SafetySeverity.medium,
      status: HazardStatus.resolved,
      reportedAt: now.subtract(const Duration(days: 5)),
      resolvedAt: now.subtract(const Duration(days: 3)),
      resolutionNote: 'New cap installed and torque verified.',
    ),
  ];
}
