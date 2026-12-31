import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

abstract final class SafetyCatalog {
  static const surfaceTypes = <String>[
    'Engineered Wood Fiber',
    'Wood Mulch',
    'Pea Gravel',
    'Fine Sand',
    'Poured-in-Place Rubber',
    'Rubber Tiles',
    'Artificial Turf w/ Pad',
  ];

  static const ageGroups = <String>[
    '6–23 months',
    '2–5 years',
    '5–12 years',
    'All ages',
  ];

  static const checklistTemplates = <ChecklistTemplateItem>[
    // Swings
    ChecklistTemplateItem(
      id: 'sw-hooks',
      category: EquipmentCategory.swings,
      title: 'S-hooks & shackles closed',
      description: 'No gaps wider than a dime; fasteners secure without heavy wear.',
      inspectionTip: 'Look closely at top beam hangers and seat attachment links.',
      defaultSeverity: SafetySeverity.critical,
    ),
    ChecklistTemplateItem(
      id: 'sw-chains',
      category: EquipmentCategory.swings,
      title: 'Chains, ropes & straps intact',
      description: 'No frayed strands, deep rust, cracked links, or broken coatings.',
      inspectionTip: 'Tug gently along each chain and check pivot sleeves.',
      defaultSeverity: SafetySeverity.critical,
    ),
    ChecklistTemplateItem(
      id: 'sw-seats',
      category: EquipmentCategory.swings,
      title: 'Seats free of cracks or sharp edges',
      description: 'Flexible belt and toddler bucket seats have no tears or exposed metal.',
      inspectionTip: 'Check edges and crotch straps on infant/toddler swings.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'sw-clearance',
      category: EquipmentCategory.swings,
      title: 'Clear swing fall zone',
      description: 'No benches, trees, or walkways within 2× pivot height front and back.',
      inspectionTip: 'Verify at least 24 inches between swings and 30 inches to side frames.',
      defaultSeverity: SafetySeverity.high,
    ),

    // Slides
    ChecklistTemplateItem(
      id: 'sl-chute',
      category: EquipmentCategory.slide,
      title: 'Slide bed smooth & undamaged',
      description: 'No cracks, warping, lifted seams, sharp rivets, or protruding bolts.',
      inspectionTip: 'Scan down the entire chute and sidewalls for splits or debris.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'sl-heat',
      category: EquipmentCategory.slide,
      title: 'Surface temperature safe',
      description: 'Slide bed and handrails are not dangerously hot in direct sun.',
      inspectionTip: 'Use the back of your hand cautiously before children climb on.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'sl-steps',
      category: EquipmentCategory.slide,
      title: 'Steps & guardrails sturdy',
      description: 'Non-slip treads intact; side rails and entry barriers tight with no wobble.',
      inspectionTip: 'Check transition platform where children sit down to slide.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'sl-landing',
      category: EquipmentCategory.slide,
      title: 'Soft, level landing area',
      description: 'No deep kick-out pit, pooled water, or exposed concrete at slide exit.',
      inspectionTip: 'Loose-fill surfacing should be raked back to recommended depth.',
      defaultSeverity: SafetySeverity.high,
    ),

    // Climbers
    ChecklistTemplateItem(
      id: 'cl-guardrails',
      category: EquipmentCategory.climber,
      title: 'Guardrails & barriers complete',
      description: 'Elevated platforms have continuous railings with no missing rungs.',
      inspectionTip: 'Look for openings wider than 3.5 in where a head could enter.',
      defaultSeverity: SafetySeverity.critical,
    ),
    ChecklistTemplateItem(
      id: 'cl-entrapment',
      category: EquipmentCategory.climber,
      title: 'No head/neck entrapment gaps',
      description: 'Openings are smaller than 3.5 in (8.9 cm) or larger than 9 in (22.9 cm).',
      inspectionTip: 'Check ladders, cargo nets, and spaces between deck rails.',
      defaultSeverity: SafetySeverity.critical,
    ),
    ChecklistTemplateItem(
      id: 'cl-anchors',
      category: EquipmentCategory.climber,
      title: 'Footings & posts firmly anchored',
      description: 'Zero wobble when pushed; concrete anchors fully buried beneath surfacing.',
      inspectionTip: 'Check base of all vertical support posts at ground level.',
      defaultSeverity: SafetySeverity.critical,
    ),
    ChecklistTemplateItem(
      id: 'cl-entanglement',
      category: EquipmentCategory.climber,
      title: 'No snag or entanglement points',
      description: 'No open bolts, V-shaped gaps, or protruding hooks at the top of decks.',
      inspectionTip: 'Check where drawstrings or backpack straps could catch.',
      defaultSeverity: SafetySeverity.high,
    ),

    // Surfacing
    ChecklistTemplateItem(
      id: 'sf-depth',
      category: EquipmentCategory.surfacing,
      title: 'Adequate shock-absorbing depth',
      description: 'Loose-fill depth meets height rating (typically 9–12 in) across fall zones.',
      inspectionTip: 'Measure beneath swings, slide exits, and highest climbing decks.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'sf-compaction',
      category: EquipmentCategory.surfacing,
      title: 'Surface loose, intact & trip-free',
      description: 'No curled rubber seams, potholes, tree roots, or hardened compacted spots.',
      inspectionTip: 'Check edges where surfacing meets borders or paved paths.',
      defaultSeverity: SafetySeverity.medium,
    ),
    ChecklistTemplateItem(
      id: 'sf-hazards',
      category: EquipmentCategory.surfacing,
      title: 'Free of glass & sharp debris',
      description: 'No broken glass, nails, animal waste, needles, or loose stones.',
      inspectionTip: 'Walk the entire perimeter and under shaded decks.',
      defaultSeverity: SafetySeverity.critical,
    ),
    ChecklistTemplateItem(
      id: 'sf-drainage',
      category: EquipmentCategory.surfacing,
      title: 'Proper drainage & no standing water',
      description: 'Surfacing drains well with no muddy troughs or slippery algae buildup.',
      inspectionTip: 'Inspect low spots after rain or near irrigation sprinklers.',
      defaultSeverity: SafetySeverity.medium,
    ),

    // Seesaws
    ChecklistTemplateItem(
      id: 'ss-pinch',
      category: EquipmentCategory.seesawSpinner,
      title: 'Crush & pinch guards intact',
      description: 'Fulcrum joints, springs, and bearings are shielded from small fingers.',
      inspectionTip: 'Inspect underside mechanisms and pivot covers on seesaws.',
      defaultSeverity: SafetySeverity.critical,
    ),
    ChecklistTemplateItem(
      id: 'ss-handles',
      category: EquipmentCategory.seesawSpinner,
      title: 'Handles & seats secure',
      description: 'Handgrips and seats firmly attached with no missing caps or sharp ends.',
      inspectionTip: 'Give each handle a firm twist and check weld seams.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'ss-bumpers',
      category: EquipmentCategory.seesawSpinner,
      title: 'Bumper tires & shock absorbers',
      description: 'Impact cushions under each seesaw end are intact and firmly anchored.',
      inspectionTip: 'Ensure seats stop above ground without hard metal-to-ground impact.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'ss-rotation',
      category: EquipmentCategory.seesawSpinner,
      title: 'Smooth, balanced pivot motion',
      description: 'No grinding bearings, bent beams, or excessive side-to-side play.',
      inspectionTip: 'Lower each end gently to verify steady, controlled balance.',
      defaultSeverity: SafetySeverity.medium,
    ),

    // Other Equipment (spinners, spring riders, balance beams, monkey bars)
    ChecklistTemplateItem(
      id: 'ot-spinners',
      category: EquipmentCategory.otherEquipment,
      title: 'Spinners & merry-go-rounds balanced',
      description: 'Platforms turn smoothly with no bent shafts, sharp rims, or pinched gaps.',
      inspectionTip: 'Verify underside clearance stays safe while rotating slowly.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'ot-springs',
      category: EquipmentCategory.otherEquipment,
      title: 'Spring riders & coil guards safe',
      description: 'No cracked fiberglass seats, bent coils, or loose mounting plates.',
      inspectionTip: 'Check coil springs and footrest caps for small-finger pinch points.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'ot-balance',
      category: EquipmentCategory.otherEquipment,
      title: 'Balance beams & stepping pods stable',
      description: 'Non-slip tops intact with zero wobble and clear landing space around.',
      inspectionTip: 'Test each stepping pod or beam end for shifting footings.',
      defaultSeverity: SafetySeverity.medium,
    ),
    ChecklistTemplateItem(
      id: 'ot-monkeybars',
      category: EquipmentCategory.otherEquipment,
      title: 'Overhead bars & grips intact',
      description: 'Monkey bar rungs free of rust flaking, sharp burrs, or loose welds.',
      inspectionTip: 'Verify shock-absorbing surfacing underneath covers the full fall zone.',
      defaultSeverity: SafetySeverity.high,
    ),

    // Fencing & Gates
    ChecklistTemplateItem(
      id: 'fg-latch',
      category: EquipmentCategory.fencingGate,
      title: 'Gates close & latch properly',
      description: 'Self-closing hinges and child-resistant latches work reliably.',
      inspectionTip: 'Open gate partway and verify it swings shut and latches cleanly.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'fg-panels',
      category: EquipmentCategory.fencingGate,
      title: 'No broken pickets or sharp wire',
      description: 'Perimeter fencing has no gaps large enough for a child to slip through.',
      inspectionTip: 'Check bottom edges near roadways, water, or parking lots.',
      defaultSeverity: SafetySeverity.high,
    ),

    // Sandbox
    ChecklistTemplateItem(
      id: 'sb-clean',
      category: EquipmentCategory.sandbox,
      title: 'Sand clean & free of waste',
      description: 'No animal feces, glass, litter, insects, or unpleasant odors.',
      inspectionTip: 'Rake corners and inspect near shaded borders.',
      defaultSeverity: SafetySeverity.high,
    ),
    ChecklistTemplateItem(
      id: 'sb-cover',
      category: EquipmentCategory.sandbox,
      title: 'Cover & borders in good shape',
      description: 'Wooden edges free of rot/splinters; fitted cover available for night.',
      inspectionTip: 'Run eyes along bench corners for popped nails or flaking paint.',
      defaultSeverity: SafetySeverity.medium,
    ),

    // General Area
    ChecklistTemplateItem(
      id: 'gn-age-signage',
      category: EquipmentCategory.general,
      title: 'Age-appropriate zones & signage',
      description: 'Clear signs separate 2–5 and 5–12 play areas with contact info visible.',
      inspectionTip: 'Check whether maintenance hotline or park ID is readable.',
      defaultSeverity: SafetySeverity.low,
    ),
    ChecklistTemplateItem(
      id: 'gn-hardware',
      category: EquipmentCategory.general,
      title: 'No missing caps or rusted hardware',
      description: 'Plastic bolt covers in place; wooden structures free of heavy splinters.',
      inspectionTip: 'Pay attention to decks and handrails at child eye level.',
      defaultSeverity: SafetySeverity.medium,
    ),
    ChecklistTemplateItem(
      id: 'gn-visibility',
      category: EquipmentCategory.general,
      title: 'Clear sightlines & safe shade',
      description: 'Adults can supervise all zones; no low broken branches overhead.',
      inspectionTip: 'Check dead tree limbs above swings and seating after windy days.',
      defaultSeverity: SafetySeverity.medium,
    ),
    ChecklistTemplateItem(
      id: 'gn-benches',
      category: EquipmentCategory.general,
      title: 'Benches, bins & water safe',
      description: 'Seating anchored firmly; trash bins covered away from bee/wasp swarms.',
      inspectionTip: 'Check around drinking fountains for slippery algae or pooling.',
      defaultSeverity: SafetySeverity.low,
    ),
  ];

  static List<ChecklistTemplateItem> templatesForCategories(
    Iterable<EquipmentCategory> categories,
  ) {
    final selected = categories.toSet();
    return checklistTemplates
        .where((item) => selected.contains(item.category))
        .toList();
  }

  static const surfaceRequirements = <SurfaceRequirement>[
    SurfaceRequirement(
      name: 'Engineered Wood Fiber',
      isLooseFill: true,
      maxHeightFeetFor6In: 6,
      maxHeightFeetFor9In: 7,
      maxHeightFeetFor12In: 12,
      maintenanceTip: 'Rake weekly to fill kick-out depressions under swings and slides.',
    ),
    SurfaceRequirement(
      name: 'Wood Mulch (double shredded)',
      isLooseFill: true,
      maxHeightFeetFor6In: 6,
      maxHeightFeetFor9In: 10,
      maxHeightFeetFor12In: 11,
      maintenanceTip: 'Avoid bark nuggets containing twigs, nails, or sharp wood chips.',
    ),
    SurfaceRequirement(
      name: 'Pea Gravel',
      isLooseFill: true,
      maxHeightFeetFor6In: 5,
      maxHeightFeetFor9In: 5,
      maxHeightFeetFor12In: 6,
      maintenanceTip: 'Not ideal for toddlers (choking hazard) or wheelchair access.',
    ),
    SurfaceRequirement(
      name: 'Fine Sand',
      isLooseFill: true,
      maxHeightFeetFor6In: 4,
      maxHeightFeetFor9In: 4,
      maxHeightFeetFor12In: 5,
      maintenanceTip: 'Check frequently for animal waste, compacted moisture, and sharp debris.',
    ),
    SurfaceRequirement(
      name: 'Poured-in-Place Rubber',
      isLooseFill: false,
      maxHeightFeetFor6In: 10,
      maxHeightFeetFor9In: 12,
      maxHeightFeetFor12In: 12,
      maintenanceTip: 'Inspect seams, perimeter edges, and hot-weather surface temperatures.',
    ),
  ];

  /// Checks whether an opening width falls inside the classic head/neck entrapment zone.
  /// Based on standard CPSC playground safety guidance: < 3.5 in or > 9.0 in.
  static ({bool isHazard, String title, String message}) evaluateEntrapmentGap(
    double widthInches,
  ) {
    if (widthInches <= 0) {
      return (
        isHazard: false,
        title: 'Enter a measurement',
        message: 'Measure the smallest clear distance between bars, rungs, or rails.',
      );
    }
    if (widthInches < 3.5) {
      return (
        isHazard: false,
        title: 'Safe — Too Small for Head',
        message:
            'At ${widthInches.toStringAsFixed(1)} in, a child\'s torso and head cannot pass through. Still check for finger pinch points.',
      );
    }
    if (widthInches <= 9.0) {
      return (
        isHazard: true,
        title: 'Entrapment Hazard Zone!',
        message:
            '${widthInches.toStringAsFixed(1)} in is between 3.5 in and 9.0 in. A child\'s body can slip through while their head gets trapped. Flag as Critical immediately.',
      );
    }
    return (
      isHazard: false,
      title: 'Safe — Wide Enough to Pass',
      message:
          'At ${widthInches.toStringAsFixed(1)} in, openings exceed 9.0 in and allow head clearance. Confirm fall protection guardrails are still present.',
    );
  }

  static ({bool meetsStandard, int recommendedInches, String message})
  evaluateSurfaceDepth({
    required SurfaceRequirement surface,
    required double fallHeightFeet,
    required double measuredInches,
  }) {
    if (!surface.isLooseFill) {
      return (
        meetsStandard: true,
        recommendedInches: 0,
        message:
            'Unitary rubber surfacing is rated by manufacturer drop-test thickness rather than loose-fill depth. Verify thickness documentation matches ${fallHeightFeet.toStringAsFixed(1)} ft and check for cracks or soft spots.',
      );
    }

    int recommended;
    if (fallHeightFeet <= surface.maxHeightFeetFor6In) {
      recommended = 6;
    } else if (fallHeightFeet <= surface.maxHeightFeetFor9In) {
      recommended = 9;
    } else {
      recommended = 12;
    }

    final exceedsMaterialLimit = fallHeightFeet > surface.maxHeightFeetFor12In;
    if (exceedsMaterialLimit) {
      return (
        meetsStandard: false,
        recommendedInches: 12,
        message:
            'Fall height (${fallHeightFeet.toStringAsFixed(1)} ft) exceeds the safe limit for ${surface.name} (max ~${surface.maxHeightFeetFor12In.toStringAsFixed(0)} ft at 12 in). Upgrade surfacing or reduce equipment height.',
      );
    }

    final ok = measuredInches >= recommended;
    return (
      meetsStandard: ok,
      recommendedInches: recommended,
      message: ok
          ? 'Measured ${measuredInches.toStringAsFixed(1)} in meets or exceeds the recommended $recommended in minimum for a ${fallHeightFeet.toStringAsFixed(1)} ft fall height.'
          : 'Measured ${measuredInches.toStringAsFixed(1)} in is below the recommended $recommended in minimum. Add and level ${(recommended - measuredInches).toStringAsFixed(1)} in of material.',
    );
  }

  static const guideTopics = <SafetyGuideTopic>[
    SafetyGuideTopic(
      id: 'guide-entrapment',
      title: 'Head & Neck Entrapment',
      category: 'Critical Risk',
      keyMeasurement: 'Safe: < 3.5 in or > 9.0 in',
      summary:
          'Openings between 3.5 and 9 inches allow a child\'s feet or torso through while trapping the head.',
      whyItMatters:
          'Head and neck entrapment is one of the most severe preventable playground injuries, especially on elevated ladders, rails, and cargo nets.',
      checkSteps: [
        'Inspect spaces between ladder rungs, guardrail pickets, and deck edges.',
        'Check ropes and cargo net diamonds under gentle tension.',
        'Flag any V-shaped narrowing gap near the top of slides or platforms.',
        'Report any 3.5–9 in opening as Critical and restrict access until repaired.',
      ],
      icon: Icons.warning_amber_rounded,
    ),
    SafetyGuideTopic(
      id: 'guide-surfacing',
      title: 'Protective Fall Surfacing',
      category: 'Surfacing',
      keyMeasurement: '9–12 in loose-fill depth',
      summary:
          'Nearly 75% of playground injuries involve falls to the ground. Shock-absorbing surfacing cushions impacts.',
      whyItMatters:
          'Concrete, asphalt, packed dirt, and bare grass do not absorb fall energy sufficiently under climbing frames, slides, or swings.',
      checkSteps: [
        'Check depth in at least 3 spots: under swings, slide exits, and highest deck.',
        'Look for kick-out pits where mulch or sand has been pushed aside.',
        'Verify rubber tiles or poured surfaces have no lifted edges or gaps.',
        'Confirm fall zones extend at least 6 ft around most stationary equipment.',
      ],
      icon: Icons.layers_outlined,
    ),
    SafetyGuideTopic(
      id: 'guide-swings',
      title: 'Swing Safety & Clearances',
      category: 'Equipment',
      keyMeasurement: '2× pivot height front/back',
      summary:
          'Swings move at high speed and bear repeated stress on top hangers, chains, and attachment hooks.',
      whyItMatters:
          'A worn S-hook or cramped swing bay can cause sudden equipment failure or high-impact collisions with bystanders.',
      checkSteps: [
        'Check S-hooks and clevises are fully closed with minimal metal wear.',
        'Ensure at least 24 in between adjacent swings and 30 in to frame legs.',
        'Inspect toddler bucket seats for cracks and intact front barriers.',
        'Confirm no benches, fences, or pathways intrude into the swing arc.',
      ],
      icon: Icons.airline_seat_recline_normal,
    ),
    SafetyGuideTopic(
      id: 'guide-hardware',
      title: 'Hardware, Rust & Pinch Points',
      category: 'Maintenance',
      keyMeasurement: 'No gaps > 2 threads exposed',
      summary:
          'Loose bolts, cracked plastic caps, flaking rust, and exposed hinges create cuts, snags, and crush hazards.',
      whyItMatters:
          'Small fingers easily slip into unguarded seesaw joints, and drawstrings can catch on protruding bolts at the top of slides.',
      checkSteps: [
        'Scan decks and slide tops for exposed bolt threads or open hooks.',
        'Shake handrails, posts, and step ladders gently to spot loose anchors.',
        'Check wooden frames for rot, heavy splinters, and popped nails.',
        'Confirm moving parts on seesaws and spinners shield crush points.',
      ],
      icon: Icons.build_outlined,
    ),
    SafetyGuideTopic(
      id: 'guide-heat',
      title: 'Hot Surfaces & UV Protection',
      category: 'Seasonal',
      keyMeasurement: 'Test surface before play',
      summary:
          'Metal slides, dark rubber mats, and black swings can cause rapid contact burns even on mild sunny days.',
      whyItMatters:
          'Children\'s skin burns much faster than adults\', and hot surfacing frequently reaches 120°F–160°F (49°C–71°C) in direct afternoon sun.',
      checkSteps: [
        'Check bare-hand warmth on slides, platforms, handrails, and poured rubber.',
        'Prioritize shaded areas between 11 AM and 4 PM on sunny days.',
        'Inspect shade sails and canopies for tears, loose cables, or water pooling.',
        'Remind children to wear closed-toe shoes on hot dark surfaces.',
      ],
      icon: Icons.wb_sunny_outlined,
    ),
    SafetyGuideTopic(
      id: 'guide-age',
      title: 'Age-Appropriate Separation',
      category: 'Supervision',
      keyMeasurement: 'Separate 2–5 & 5–12 zones',
      summary:
          'Toddlers and older children have very different heights, balance, grip strength, and play speeds.',
      whyItMatters:
          'Younger children climbing structures built for ages 5–12 face higher fall heights, wider openings, and collision risks.',
      checkSteps: [
        'Confirm clear signage identifies intended age ranges.',
        'Check that toddler swings and low slides are physically separated from tall towers.',
        'Look for posted emergency/park maintenance contact information.',
        'Ensure adults have unobstructed sightlines from seating areas.',
      ],
      icon: Icons.groups_outlined,
    ),
    SafetyGuideTopic(
      id: 'guide-routine',
      title: '2-Minute Daily Visual Scan',
      category: 'Routine',
      keyMeasurement: 'Before every play session',
      summary:
          'A quick perimeter walk catches most sudden hazards like broken glass, overnight damage, or wet slick spots.',
      whyItMatters:
          'Even newly certified playgrounds can become hazardous overnight from weather, vandalism, litter, or wildlife.',
      checkSteps: [
        'Walk the landing zones first looking for glass, cans, nails, or waste.',
        'Glance up for broken tree branches or hanging debris.',
        'Check gate latches close behind you if near a street or water.',
        'Log anything unsafe in Hazards and keep kids clear until fixed.',
      ],
      icon: Icons.checklist_rtl_rounded,
    ),
  ];
}
