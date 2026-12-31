import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:playgroundlens/database/database.dart';
import 'package:playgroundlens/models/models.dart';
import 'package:playgroundlens/services/safety_catalog.dart';
import 'package:playgroundlens/services/safety_store.dart';
import 'package:playgroundlens/utils/formatters.dart';

void main() {
  group('Safety scoring and tools', () {
    test('calculateScore marks critical issue as actionNeeded even with high score', () {
      final results = [
        const InspectionCheckResult(
          templateId: '1',
          title: 'Slide smooth',
          category: EquipmentCategory.slide,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        const InspectionCheckResult(
          templateId: '2',
          title: 'Swing seat',
          category: EquipmentCategory.swings,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        const InspectionCheckResult(
          templateId: '3',
          title: 'Clear zone',
          category: EquipmentCategory.swings,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        const InspectionCheckResult(
          templateId: '4',
          title: 'S-hooks closed',
          category: EquipmentCategory.swings,
          status: CheckStatus.issue,
          severity: SafetySeverity.critical,
        ),
      ];

      final scored = SafetyFormatters.calculateScore(results);
      expect(scored.scorePercent, 75);
      expect(scored.verdict, InspectionVerdict.actionNeeded);
    });

    test('calculateScore marks clean checklist as safe', () {
      final results = [
        const InspectionCheckResult(
          templateId: '1',
          title: 'Check 1',
          category: EquipmentCategory.climber,
          status: CheckStatus.pass,
          severity: SafetySeverity.critical,
        ),
        const InspectionCheckResult(
          templateId: '2',
          title: 'Check 2',
          category: EquipmentCategory.surfacing,
          status: CheckStatus.na,
          severity: SafetySeverity.low,
        ),
      ];
      final scored = SafetyFormatters.calculateScore(results);
      expect(scored.scorePercent, 100);
      expect(scored.verdict, InspectionVerdict.safe);
    });

    test('calculateScore handles Safe, Needs Repair, and Damaged conditions', () {
      final results = [
        const InspectionCheckResult(
          templateId: '1',
          title: 'Swing seat',
          category: EquipmentCategory.swings,
          status: CheckStatus.pass,
          severity: SafetySeverity.high,
        ),
        const InspectionCheckResult(
          templateId: '2',
          title: 'Seesaw handle',
          category: EquipmentCategory.seesawSpinner,
          status: CheckStatus.needsRepair,
          severity: SafetySeverity.medium,
        ),
      ];
      final scored = SafetyFormatters.calculateScore(results);
      expect(scored.scorePercent, 75);
      expect(scored.verdict, InspectionVerdict.monitor);
      expect(CheckStatus.fromName('safe'), CheckStatus.pass);
      expect(CheckStatus.fromName('damaged'), CheckStatus.issue);
      expect(CheckStatus.fromName('needsRepair'), CheckStatus.needsRepair);
    });

    test('evaluateEntrapmentGap flags 3.5 to 9.0 inch danger zone', () {
      expect(SafetyCatalog.evaluateEntrapmentGap(3.0).isHazard, isFalse);
      expect(SafetyCatalog.evaluateEntrapmentGap(3.5).isHazard, isTrue);
      expect(SafetyCatalog.evaluateEntrapmentGap(6.0).isHazard, isTrue);
      expect(SafetyCatalog.evaluateEntrapmentGap(9.0).isHazard, isTrue);
      expect(SafetyCatalog.evaluateEntrapmentGap(9.5).isHazard, isFalse);
    });

    test('evaluateSurfaceDepth checks loose-fill recommendations', () {
      final woodFiber = SafetyCatalog.surfaceRequirements.first;
      final tooShallow = SafetyCatalog.evaluateSurfaceDepth(
        surface: woodFiber,
        fallHeightFeet: 7,
        measuredInches: 6,
      );
      expect(tooShallow.meetsStandard, isFalse);
      expect(tooShallow.recommendedInches, 9);

      final adequate = SafetyCatalog.evaluateSurfaceDepth(
        surface: woodFiber,
        fallHeightFeet: 7,
        measuredInches: 10,
      );
      expect(adequate.meetsStandard, isTrue);
      expect(adequate.recommendedInches, 9);
    });
  });

  group('SafetyStore persistence and workflows', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('seeds demo data and persists new inspection with auto-logged hazards', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = await SafetyStore.createWithPrefs(prefs);

      expect(store.playgrounds.length, greaterThanOrEqualTo(3));
      final initialHazards = store.openHazardCount;
      final site = store.playgrounds.first;

      final record = store.saveInspection(
        playground: site,
        equipmentCategories: const [EquipmentCategory.swings],
        inspectorName: 'Alex Rivera',
        results: const [
          InspectionCheckResult(
            templateId: 'sw-hooks',
            title: 'S-hooks & shackles closed',
            category: EquipmentCategory.swings,
            status: CheckStatus.issue,
            severity: SafetySeverity.critical,
            note: 'Hook bent open slightly.',
          ),
          InspectionCheckResult(
            templateId: 'sw-chains',
            title: 'Chains, ropes & straps intact',
            category: EquipmentCategory.swings,
            status: CheckStatus.pass,
            severity: SafetySeverity.critical,
          ),
        ],
        createHazardsFromIssues: true,
      );

      expect(record.scorePercent, 50);
      expect(record.verdict, InspectionVerdict.actionNeeded);
      expect(store.openHazardCount, initialHazards + 1);

      final report = store.formatInspectionReport(record);
      expect(report, contains('PLAYGROUNDLENS SAFETY INSPECTION REPORT'));
      expect(report, contains('Hook bent open slightly.'));

      // Verify reload from SharedPreferences
      final reloaded = await SafetyStore.createWithPrefs(prefs);
      expect(reloaded.inspections.first.id, record.id);
      expect(reloaded.openHazardCount, initialHazards + 1);
    });

    test('resolves and reopens hazards cleanly', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = await SafetyStore.createWithPrefs(prefs);
      final target = store.openHazards.first;

      store.resolveHazard(target.id, resolutionNote: 'Replaced part');
      expect(
        store.hazards.firstWhere((h) => h.id == target.id).status,
        HazardStatus.resolved,
      );
      expect(
        store.hazards.firstWhere((h) => h.id == target.id).resolutionNote,
        'Replaced part',
      );

      store.reopenHazard(target.id);
      expect(
        store.hazards.firstWhere((h) => h.id == target.id).status,
        HazardStatus.open,
      );

      store.updateHazardStatus(target.id, HazardStatus.inProgress);
      expect(store.inProgressRepairCount, 1);
      expect(
        store.hazards.firstWhere((h) => h.id == target.id).status.label,
        'In Progress',
      );
      expect(HazardStatus.fromName('pending'), HazardStatus.open);
      expect(HazardStatus.fromName('inProgress'), HazardStatus.inProgress);
      expect(HazardStatus.fromName('completed'), HazardStatus.resolved);
    });

    test('Dashboard KPIs track inspections, damaged equipment, and repairs', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = await SafetyStore.createWithPrefs(prefs);

      expect(store.totalInspectionCount, 2);
      expect(store.damagedEquipmentCount, 3);
      expect(store.pendingRepairCount, 3);
      expect(store.completedRepairCount, 1);
      expect(store.repairCompletionRate, closeTo(0.25, 0.001));

      store.resolveHazard(store.openHazards.first.id, resolutionNote: 'Fixed');
      expect(store.pendingRepairCount, 2);
      expect(store.completedRepairCount, 2);
      expect(store.repairCompletionRate, closeTo(0.5, 0.001));
    });

    test('LocalDatabase recovers from corrupt JSON by reseeding', () async {
      SharedPreferences.setMockInitialValues({
        LocalDatabase.storageKey: '{not valid json',
      });
      final prefs = await SharedPreferences.getInstance();
      final db = LocalDatabase(prefs);
      final snapshot = db.loadOrSeed();

      expect(snapshot.schemaVersion, DatabaseSnapshot.currentSchemaVersion);
      expect(snapshot.playgrounds, isNotEmpty);
      expect(snapshot.inspections, isNotEmpty);
      expect(snapshot.hazards, isNotEmpty);
      expect(snapshot.notifications, isNotEmpty);
    });

    test('Notifications emit for damage reports, pending repairs, and completions', () async {
      final prefs = await SharedPreferences.getInstance();
      final store = await SafetyStore.createWithPrefs(prefs);
      final initialNotifs = store.notifications.length;

      final site = store.playgrounds.first;
      final hazard = store.addHazard(
        playground: site,
        category: EquipmentCategory.slide,
        equipmentName: 'Red Chute',
        title: 'Cracked slide edge',
        description: 'Small fracture on sidewall.',
        severity: SafetySeverity.high,
      );
      expect(store.notifications.length, initialNotifs + 1);
      expect(
        store.notifications.first.type,
        NotificationType.damageReport,
      );

      store.updateHazardStatus(hazard.id, HazardStatus.inProgress);
      expect(
        store.notifications.first.type,
        NotificationType.pendingRepair,
      );

      store.resolveHazard(hazard.id, resolutionNote: 'Patched cleanly');
      expect(
        store.notifications.first.type,
        NotificationType.completedMaintenance,
      );

      store.markAllNotificationsRead();
      expect(store.unreadNotificationCount, 0);

      // Preference toggle suppresses matching alerts
      store.setNotificationPreferences(damageReports: false);
      final before = store.notifications.length;
      store.addHazard(
        playground: site,
        category: EquipmentCategory.swings,
        title: 'Muted hazard',
        description: 'Should not create notification.',
        severity: SafetySeverity.low,
      );
      expect(store.notifications.length, before);

      // logoutLocal clears signed-in account info and onboarding state
      store.registerLocal(
        name: 'Sam',
        email: 'sam@park.org',
        phone: '5551234567',
      );
      store.logoutLocal();
      expect(store.accountEmail, isNull);
      expect(store.accountPhone, isNull);
      expect(store.hasCompletedOnboarding, isFalse);
    });
  });
}
