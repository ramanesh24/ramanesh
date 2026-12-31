import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:playgroundlens/app.dart';
import 'package:playgroundlens/models/models.dart';
import 'package:playgroundlens/screens/damage_description_screen.dart';
import 'package:playgroundlens/screens/home_screen.dart';
import 'package:playgroundlens/screens/inspect_screen.dart';
import 'package:playgroundlens/screens/playground_details_screen.dart';
import 'package:playgroundlens/screens/profile_screen.dart';
import 'package:playgroundlens/screens/registration_screen.dart';
import 'package:playgroundlens/screens/repair_request_screen.dart';
import 'package:playgroundlens/screens/safety_inspection_screen.dart';
import 'package:playgroundlens/services/safety_store.dart';
import 'package:playgroundlens/widgets/safety_badges.dart';

void main() {
  Future<SafetyStore> buildStore() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return SafetyStore.createWithPrefs(prefs);
  }

  testWidgets('Splash screen transitions to Welcome screen on first launch', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(PlaygroundLensApp(store: store));
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.byType(PlaygroundLensLogo), findsOneWidget);
    expect(find.text('PlaygroundLens'), findsOneWidget);
    expect(
      find.text('Inspect equipment. Protect every play.'),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.text('Keep Every Playground Safe for Kids'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Welcome screen Get Started enters Home dashboard', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Keep Every Playground Safe for Kids'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(store.hasCompletedOnboarding, isTrue);
    expect(find.text('Start Equipment Inspection'), findsOneWidget);
  });

  testWidgets('Welcome screen Login button opens login and signs in locally', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'maya@park.org',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'safe1234',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(store.inspectorName, 'Maya');
    expect(store.accountEmail, 'maya@park.org');
    expect(store.hasCompletedOnboarding, isTrue);
    expect(find.text('Start Equipment Inspection'), findsOneWidget);
  });

  testWidgets('Login screen Forgot password opens reset dialog', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'alex@school.edu',
    );
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset Password'), findsOneWidget);
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Password reset requested for alex@school.edu'),
      findsOneWidget,
    );
  });

  testWidgets('Registration screen validates and creates local profile', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Join PlaygroundLens'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Elena Gomez',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'elena@community.org',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '+1 555 234 5678',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'safe2026',
    );

    final createBtn = find.widgetWithText(FilledButton, 'Create Account');
    final regScroll = find.descendant(
      of: find.byType(RegistrationScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(createBtn, 300, scrollable: regScroll.first);
    await tester.pumpAndSettle();
    await tester.tap(createBtn);
    await tester.pumpAndSettle();

    expect(store.inspectorName, 'Elena Gomez');
    expect(store.accountEmail, 'elena@community.org');
    expect(store.accountPhone, '+1 555 234 5678');
    expect(store.hasCompletedOnboarding, isTrue);
    expect(find.text('Start Equipment Inspection'), findsOneWidget);
  });

  testWidgets('Home dashboard displays PlaygroundLens branding and metrics', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
    );
    await tester.pumpAndSettle();

    expect(find.text('PlaygroundLens'), findsOneWidget);
    expect(find.text('Start Equipment Inspection'), findsOneWidget);

    final homeScroll = find.descendant(
      of: find.byType(HomeScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Total Inspections'),
      150,
      scrollable: homeScroll.first,
    );
    expect(find.text('Total Inspections'), findsOneWidget);
    expect(find.text('Damaged Equipment'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Pending Repairs'),
      150,
      scrollable: homeScroll.first,
    );
    expect(find.text('Pending Repairs'), findsOneWidget);
    expect(find.text('Completed Repairs'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Repair progress'),
      150,
      scrollable: homeScroll.first,
    );
    expect(find.text('Repair progress'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Needs attention'),
      150,
      scrollable: homeScroll.first,
    );
    expect(find.text('Needs attention'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recent inspections'),
      150,
      scrollable: homeScroll.first,
    );
    expect(find.text('Recent inspections'), findsOneWidget);
  });

  testWidgets(
    'Navigation switches across Home, Inspection, Reports, and Profile',
    (tester) async {
      final store = await buildStore();
      await tester.pumpWidget(
        PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Inspection'));
      await tester.pumpAndSettle();
      expect(find.text('Inspect Equipment'), findsOneWidget);
      expect(find.text('1. Playground site'), findsOneWidget);

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(find.text('Reports'), findsWidgets);
      expect(find.text('Report Hazard'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Profile & Settings'), findsOneWidget);
      final profileScroll = find.descendant(
        of: find.byType(ProfileScreen),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Safety guide & calculators'),
        220,
        scrollable: profileScroll.first,
      );
      expect(find.text('Safety guide & calculators'), findsOneWidget);
      expect(find.text('Managed playgrounds'), findsOneWidget);
    },
  );

  testWidgets('User can mark checklist items as Pass and save inspection', (
    tester,
  ) async {
    final store = await buildStore();
    final initialCount = store.inspections.length;

    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inspection'));
    await tester.pumpAndSettle();

    final inspectScroll = find.descendant(
      of: find.byType(InspectScreen),
      matching: find.byType(Scrollable),
    );
    final passRest = find.text('Pass rest');
    await tester.scrollUntilVisible(
      passRest,
      300,
      scrollable: inspectScroll.first,
    );
    await tester.pumpAndSettle();
    await tester.tap(passRest);
    await tester.pumpAndSettle();

    final saveButton = find.text('Save Safety Inspection');
    await tester.scrollUntilVisible(
      saveButton,
      450,
      scrollable: inspectScroll.first,
    );
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(store.inspections.length, initialCount + 1);
    expect(find.text('Inspection Report'), findsOneWidget);
  });

  testWidgets('Reports tab filters and searches reported hazards', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'gate');
    await tester.pumpAndSettle();

    expect(find.text('Slow self-closing gate latch'), findsOneWidget);
    expect(find.text('Worn S-hook on swing bay 2'), findsNothing);
  });

  testWidgets('Playground Details form saves name, location, address, and date', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inspection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New site'));
    await tester.pumpAndSettle();

    expect(find.text('Playground Details'), findsOneWidget);
    expect(find.text('Inspection date'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Playground name'),
      'Cedar Creek Park',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'South Riverfront',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address'),
      '501 Cedar Creek Rd',
    );

    final saveBtn = find.text('Add Playground Details');
    final detailsScroll = find.descendant(
      of: find.byType(PlaygroundDetailsScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      saveBtn,
      300,
      scrollable: detailsScroll.first,
    );
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    final savedSite = store.playgrounds.firstWhere(
      (p) => p.name == 'Cedar Creek Park',
    );
    expect(savedSite.location, 'South Riverfront');
    expect(savedSite.address, '501 Cedar Creek Rd');
    expect(savedSite.inspectionDate, isNotNull);
  });

  testWidgets(
    'Inspection checklist includes Swings, Slides, Seesaws, Climbing Frames, and Other Equipment',
    (tester) async {
      final store = await buildStore();
      await tester.pumpWidget(
        PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Inspection'));
      await tester.pumpAndSettle();

      final inspectScroll = find.descendant(
        of: find.byType(InspectScreen),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('2. Equipment zones to inspect'),
        150,
        scrollable: inspectScroll.first,
      );
      expect(find.text('Swings'), findsWidgets);
      expect(find.text('Slides'), findsWidgets);
      expect(find.text('Seesaws'), findsWidgets);
      expect(find.text('Climbing Frames'), findsWidgets);
      expect(find.text('Other Equipment'), findsWidgets);

      await tester.scrollUntilVisible(
        find.text('Bumper tires & shock absorbers'),
        250,
        scrollable: inspectScroll.first,
      );
      expect(find.text('Bumper tires & shock absorbers'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Spinners & merry-go-rounds balanced'),
        250,
        scrollable: inspectScroll.first,
      );
      expect(find.text('Spinners & merry-go-rounds balanced'), findsOneWidget);
    },
  );

  testWidgets('Checklist lets users mark Safe, Needs Repair, or Damaged', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Inspection'));
    await tester.pumpAndSettle();

    final inspectScroll = find.descendant(
      of: find.byType(InspectScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('S-hooks & shackles closed'),
      250,
      scrollable: inspectScroll.first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Safe'), findsWidgets);
    expect(find.text('Repair'), findsWidgets);
    expect(find.text('Damaged'), findsWidgets);

    await tester.tap(find.text('Repair').first);
    await tester.pumpAndSettle();

    expect(find.text('Needs Repair'), findsWidgets);
    expect(find.text('Hazard severity'), findsOneWidget);
    expect(find.text('Damage photo (Camera or Gallery)'), findsOneWidget);
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
  });

  testWidgets(
    'Damage Description form saves equipment name, details, and observations',
    (tester) async {
      final store = await buildStore();
      await tester.pumpWidget(
        PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Report Hazard'));
      await tester.pumpAndSettle();

      expect(find.text('Damage Description'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Equipment name'),
        'Blue Spiral Slide',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Damage details'),
        'Hairline crack along left sidewall near exit.',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Additional safety observations'),
        'Coned off landing zone until patched.',
      );

      final saveBtn = find.text('Save Damage Report');
      final formScroll = find.descendant(
        of: find.byType(DamageDescriptionScreen),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        saveBtn,
        300,
        scrollable: formScroll.first,
      );
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      final saved = store.hazards.firstWhere(
        (h) => h.equipmentName == 'Blue Spiral Slide',
      );
      expect(saved.description, 'Hairline crack along left sidewall near exit.');
      expect(
        saved.safetyObservations,
        'Coned off landing zone until patched.',
      );
      expect(
        find.text('Observations: Coned off landing zone until patched.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Safety Inspection screen checks all 5 core hazard items and saves',
    (tester) async {
      final store = await buildStore();
      final initialCount = store.inspections.length;

      await tester.pumpWidget(
        PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Inspection'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();

      expect(find.text('Safety Inspection'), findsOneWidget);
      expect(find.text('5-Point Hazard Checks'), findsOneWidget);

      final scroll = find.descendant(
        of: find.byType(SafetyInspectionScreen),
        matching: find.byType(Scrollable),
      );
      for (final label in [
        'Sharp edges',
        'Broken parts',
        'Loose bolts',
        'Damaged surfaces',
        'Unsafe playground areas',
      ]) {
        await tester.scrollUntilVisible(
          find.text(label),
          220,
          scrollable: scroll.first,
        );
        expect(find.text(label), findsOneWidget);
      }

      await tester.ensureVisible(find.text('Damaged').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Damaged').last);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Save Safety Inspection'),
        300,
        scrollable: scroll.first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Safety Inspection'));
      await tester.pumpAndSettle();

      expect(store.inspections.length, initialCount + 1);
      expect(find.text('Inspection Report'), findsOneWidget);
    },
  );

  testWidgets(
    'Repair Request form submits ticket with playground details and photo buttons',
    (tester) async {
      final store = await buildStore();
      final initialPending = store.pendingRepairCount;

      await tester.pumpWidget(
        PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('New repair request'));
      await tester.pumpAndSettle();

      expect(find.text('Repair Request'), findsOneWidget);
      expect(find.text('1. Playground details'), findsOneWidget);
      expect(find.text('Northwood District'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Equipment name'),
        'West Bay Belt Swing',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Damage description'),
        'Cracked rubber seat exposing metal core.',
      );

      final scroll = find.descendant(
        of: find.byType(RepairRequestScreen),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Repair priority'),
        200,
        scrollable: scroll.first,
      );
      expect(find.text('Low'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);
      expect(find.text('Urgent'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Urgent'),
        200,
        scrollable: scroll.first,
      );
      await tester.ensureVisible(find.text('Urgent'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Urgent'));
      await tester.pumpAndSettle();
      expect(
        find.text('Urgent: Immediate safety risk — restrict use'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('3. Uploaded photos'),
        250,
        scrollable: scroll.first,
      );
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text('Gallery'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Submit Repair Request'),
        250,
        scrollable: scroll.first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Repair Request'));
      await tester.pumpAndSettle();

      expect(store.pendingRepairCount, initialPending + 1);
      final ticket = store.openHazards.firstWhere(
        (h) => h.title == 'Repair Request: West Bay Belt Swing',
      );
      expect(ticket.repairPriority.label, 'Urgent');
      expect(ticket.severity, SafetySeverity.critical);
    },
  );

  testWidgets(
    'Inspection History displays previous inspections, dates, names, and condition',
    (tester) async {
      final store = await buildStore();
      await tester.pumpWidget(
        PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Reports'));
      await tester.pumpAndSettle();
      expect(find.text('Damaged'), findsWidgets);
      expect(find.text('Inspections'), findsOneWidget);
      expect(find.text('Requests'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);

      await tester.tap(find.text('Inspections'));
      await tester.pumpAndSettle();

      expect(find.text('Maple Grove Park'), findsOneWidget);
      expect(find.text('Oakwood Elementary Yard'), findsOneWidget);
      expect(find.textContaining('Safe'), findsWidgets);
      expect(find.textContaining('Needs Repair'), findsWidgets);
      expect(find.textContaining('Damaged'), findsWidgets);

      await tester.enterText(find.byType(TextField), 'oakwood');
      await tester.pumpAndSettle();

      expect(find.text('Oakwood Elementary Yard'), findsOneWidget);
      expect(find.text('Maple Grove Park'), findsNothing);
    },
  );

  testWidgets('Reports Completed tab displays resolved repairs', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(find.text('Missing bolt cover on climber deck'), findsOneWidget);
    expect(
      find.text('Resolution: New cap installed and torque verified.'),
      findsOneWidget,
    );
  });

  testWidgets('Users can update repair status across Pending, In Progress, and Completed', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    expect(find.text('Pending'), findsWidgets);
    await tester.tap(find.text('Update Status').first);
    await tester.pumpAndSettle();

    expect(find.text('In Progress'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);

    await tester.tap(find.text('In Progress'));
    await tester.pumpAndSettle();

    expect(store.inProgressRepairCount, 1);
    final reportsScroll = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('In Progress'),
      250,
      scrollable: reportsScroll.first,
    );
    expect(find.text('In Progress'), findsOneWidget);
  });

  testWidgets('Notifications screen shows alerts and marks all as read', (
    tester,
  ) async {
    final store = await buildStore();
    await tester.pumpWidget(
      PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
    );
    await tester.pumpAndSettle();

    expect(store.unreadNotificationCount, greaterThan(0));
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('New damage report logged'), findsOneWidget);
    expect(find.text('Pending repairs need attention'), findsOneWidget);
    expect(find.text('Maintenance work completed'), findsOneWidget);

    await tester.tap(find.byTooltip('Mark all read'));
    await tester.pumpAndSettle();

    expect(store.unreadNotificationCount, 0);
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets(
    'Profile & Settings displays user info, notification settings, app details, and Logout',
    (tester) async {
      final store = await buildStore();
      store.registerLocal(
        name: 'Jordan Lee',
        email: 'jordan@park.org',
        phone: '+1 555 987 6543',
      );

      await tester.pumpWidget(
        PlaygroundLensApp(store: store, showSplash: false, showWelcome: false),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Profile & Settings'), findsOneWidget);
      expect(find.text('User Information'), findsOneWidget);
      expect(find.text('Jordan Lee'), findsOneWidget);
      expect(find.text('jordan@park.org'), findsOneWidget);

      final scroll = find.descendant(
        of: find.byType(ProfileScreen),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Notification Settings'),
        220,
        scrollable: scroll.first,
      );
      expect(find.text('Notification Settings'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('App Details'),
        250,
        scrollable: scroll.first,
      );
      expect(find.text('App Details'), findsOneWidget);
      expect(find.text('1.0.0'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Logout'),
        250,
        scrollable: scroll.first,
      );
      await tester.ensureVisible(find.text('Logout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Logout?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Logout'));
      await tester.pumpAndSettle();

      expect(store.accountEmail, isNull);
      expect(find.text('Keep Every Playground Safe for Kids'), findsOneWidget);
    },
  );
}
