import 'package:material_ui/material_ui.dart';

enum NotificationType {
  damageReport('Damage Report', Icons.report_problem_rounded),
  pendingRepair('Pending Repair', Icons.pending_actions_rounded),
  completedMaintenance('Completed', Icons.task_alt_rounded);

  const NotificationType(this.label, this.icon);

  final String label;
  final IconData icon;

  static NotificationType fromName(String? value) {
    return NotificationType.values.firstWhere(
      (item) => item.name == value,
      orElse: () => NotificationType.pendingRepair,
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.playgroundName,
    required this.timestamp,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final String title;
  final String message;
  final String playgroundName;
  final DateTime timestamp;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      playgroundName: playgroundName,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'title': title,
    'message': message,
    'playgroundName': playgroundName,
    'timestamp': timestamp.toIso8601String(),
    'isRead': isRead,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String? ?? '',
      type: NotificationType.fromName(json['type'] as String?),
      title: json['title'] as String? ?? 'Safety update',
      message: json['message'] as String? ?? '',
      playgroundName: json['playgroundName'] as String? ?? '',
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}
