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

enum RepairPriority {
  low('Low', 'Routine maintenance'),
  medium('Medium', 'Schedule this week'),
  high('High', 'Repair within 48 hrs'),
  urgent('Urgent', 'Immediate safety risk — restrict use');

  const RepairPriority(this.label, this.guidance);

  final String label;
  final String guidance;

  SafetySeverity get toSeverity => switch (this) {
    RepairPriority.low => SafetySeverity.low,
    RepairPriority.medium => SafetySeverity.medium,
    RepairPriority.high => SafetySeverity.high,
    RepairPriority.urgent => SafetySeverity.critical,
  };

  static RepairPriority fromSeverity(SafetySeverity severity) =>
      switch (severity) {
        SafetySeverity.low => RepairPriority.low,
        SafetySeverity.medium => RepairPriority.medium,
        SafetySeverity.high => RepairPriority.high,
        SafetySeverity.critical => RepairPriority.urgent,
      };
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
  open('Pending'),
  inProgress('In Progress'),
  resolved('Completed');

  const HazardStatus(this.label);

  final String label;

  bool get isActive => this != HazardStatus.resolved;

  static HazardStatus fromName(String? value) {
    if (value == 'pending') return HazardStatus.open;
    if (value == 'completed') return HazardStatus.resolved;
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
