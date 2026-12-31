import 'package:material_ui/material_ui.dart';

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
