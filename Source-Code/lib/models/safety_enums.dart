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
  pass('Safe'),
  needsRepair('Needs Repair'),
  issue('Damaged'),
  na('N/A');

  const CheckStatus(this.label);

  final String label;

  bool get isFlagged =>
      this == CheckStatus.needsRepair || this == CheckStatus.issue;

  static CheckStatus fromName(String? value) {
    if (value == 'safe') return CheckStatus.pass;
    if (value == 'damaged') return CheckStatus.issue;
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
  seesawSpinner('Seesaws', Icons.balance_rounded),
  climber('Climbing Frames', Icons.grid_4x4_rounded),
  otherEquipment('Other Equipment', Icons.toys_outlined),
  surfacing('Surfacing', Icons.layers_outlined),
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
