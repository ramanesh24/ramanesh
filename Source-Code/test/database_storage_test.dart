import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:playgroundlens/database/database.dart';
import 'package:playgroundlens/models/models.dart';
import 'package:playgroundlens/services/safety_store.dart';

void main() {
  group('LocalDatabase full round-trip storage tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test(
      'persists playground details, inspection history, damage photos, repair requests, and settings',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final store = await SafetyStore.createWithPrefs(prefs);
        final inspectDate = DateTime(2026, 12, 30);

        // 1. Store profile & notification preferences
        store.registerLocal(
          name: 'Taylor Morgan',
          email: 'taylor@parks.gov',
          phone: '+1 555 888 0101',
        );
        store.setNotificationPreferences(
          damageReports: true,
          pendingRepairs: true,
          completedMaintenance: true,
        );

        // 2. Store full playground details (name, location, address, inspection date)
        final site = store.addPlayground(
          name: 'Harborview Play Park',
          location: 'West Harborfront',
          address: '742 Harbor Blvd, Suite A',
          inspectionDate: inspectDate,
          ageGroup: '2–5 years',
          surfaceType: 'Poured-in-Place Rubber',
          notes: 'Check south gate latch weekly.',
        );

        // 3. Store inspection history with mixed conditions + damage photo
        final savedInspection = store.saveInspection(
          playground: site,
          equipmentCategories: const [
            EquipmentCategory.swings,
            EquipmentCategory.slide,
            EquipmentCategory.seesawSpinner,
            EquipmentCategory.climber,
            EquipmentCategory.otherEquipment,
          ],
          inspectorName: 'Taylor Morgan',
          overallNotes: 'Routine quarterly inspection complete.',
          results: const [
            InspectionCheckResult(
              templateId: 'sw-hooks',
              title: 'S-hooks & shackles closed',
              category: EquipmentCategory.swings,
              status: CheckStatus.pass,
              severity: SafetySeverity.critical,
            ),
            InspectionCheckResult(
              templateId: 'ss-bumpers',
              title: 'Bumper tires & shock absorbers',
              category: EquipmentCategory.seesawSpinner,
              status: CheckStatus.needsRepair,
              severity: SafetySeverity.medium,
              note: 'Right tire cushion worn unevenly.',
              photoPath: '/local/photos/seesaw_tire.jpg',
            ),
            InspectionCheckResult(
              templateId: 'sl-chute',
              title: 'Slide bed smooth & undamaged',
              category: EquipmentCategory.slide,
              status: CheckStatus.issue,
              severity: SafetySeverity.high,
              note: 'Small crack at lower left wall.',
              photoPath: '/local/photos/slide_crack.jpg',
            ),
          ],
          createHazardsFromIssues: true,
        );

        // 4. Store multi-photo Urgent repair request
        final request = store.addHazard(
          playground: site,
          category: EquipmentCategory.climber,
          equipmentName: 'Green Rope Climber',
          title: 'Repair Request: Green Rope Climber',
          description: 'Bottom net anchor bolt missing washer and loose.',
          safetyObservations: 'Taped off zone until tightened.',
          severity: RepairPriority.urgent.toSeverity,
          photoPath: '/local/photos/climber_1.jpg',
          extraPhotoPaths: const [
            '/local/photos/climber_2.jpg',
            '/local/photos/climber_3.jpg',
          ],
        );

        // Advance repair request status to In Progress
        store.updateHazardStatus(request.id, HazardStatus.inProgress);

        // 5. Simulate app restart by reopening LocalDatabase & SafetyStore
        final db = LocalDatabase(prefs);
        final snapshot = db.loadOrSeed();
        expect(snapshot.schemaVersion, DatabaseSnapshot.currentSchemaVersion);
        expect(snapshot.storedPhotoCount, 5);

        final reloaded = await SafetyStore.createWithPrefs(prefs);

        // Verify playground details survived
        final reloadedSite = reloaded.findPlayground(site.id)!;
        expect(reloadedSite.name, 'Harborview Play Park');
        expect(reloadedSite.location, 'West Harborfront');
        expect(reloadedSite.address, '742 Harbor Blvd, Suite A');
        expect(reloadedSite.inspectionDate, inspectDate);
        expect(reloadedSite.surfaceType, 'Poured-in-Place Rubber');

        // Verify inspection history survived with exact counts & photos
        final reloadedInspection = reloaded.inspections.firstWhere(
          (i) => i.id == savedInspection.id,
        );
        expect(reloadedInspection.safeCount, 1);
        expect(reloadedInspection.needsRepairCount, 1);
        expect(reloadedInspection.damagedCount, 1);
        expect(reloadedInspection.overallNotes, 'Routine quarterly inspection complete.');
        expect(
          reloadedInspection.results
              .where((r) => r.photoPath != null)
              .map((r) => r.photoPath)
              .toList(),
          ['/local/photos/seesaw_tire.jpg', '/local/photos/slide_crack.jpg'],
        );

        // Verify multi-photo urgent repair request survived
        final reloadedRequest = reloaded.hazards.firstWhere(
          (h) => h.id == request.id,
        );
        expect(reloadedRequest.equipmentName, 'Green Rope Climber');
        expect(reloadedRequest.repairPriority, RepairPriority.urgent);
        expect(reloadedRequest.status, HazardStatus.inProgress);
        expect(reloadedRequest.allPhotoPaths.length, 3);
        expect(
          reloadedRequest.safetyObservations,
          'Taped off zone until tightened.',
        );

        // Verify unique stored photo count matches (2 inspection + 3 request)
        expect(reloaded.storedPhotoCount, 5);

        // Verify profile & reports survived
        expect(reloaded.inspectorName, 'Taylor Morgan');
        expect(reloaded.accountEmail, 'taylor@parks.gov');
        expect(reloaded.accountPhone, '+1 555 888 0101');
        expect(
          reloaded.formatOpenHazardsReport(),
          contains('Photos attached: 3'),
        );
        expect(
          reloaded.formatInspectionReport(reloadedInspection),
          contains('Photo attached: 1'),
        );

        // Verify completing repair updates persisted state & emits completed notification
        reloaded.resolveHazard(
          reloadedRequest.id,
          resolutionNote: 'Replaced washer and torqued bolt.',
        );
        final afterComplete = await SafetyStore.createWithPrefs(prefs);
        final completed = afterComplete.hazards.firstWhere(
          (h) => h.id == request.id,
        );
        expect(completed.status, HazardStatus.resolved);
        expect(completed.resolutionNote, 'Replaced washer and torqued bolt.');
        expect(completed.resolvedAt, isNotNull);
        expect(
          afterComplete.notifications.first.type,
          NotificationType.completedMaintenance,
        );
      },
    );

    test(
      'preserves intentionally cleared records once onboarding is completed',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final db = LocalDatabase(prefs);
        await db.save(
          const DatabaseSnapshot(
            playgrounds: [],
            inspections: [],
            hazards: [],
            notifications: [],
            hasCompletedOnboarding: true,
          ),
        );

        final loaded = db.loadOrSeed();
        expect(loaded.playgrounds, isEmpty);
        expect(loaded.inspections, isEmpty);
        expect(loaded.hazards, isEmpty);
        expect(loaded.hasCompletedOnboarding, isTrue);
      },
    );
  });
}
