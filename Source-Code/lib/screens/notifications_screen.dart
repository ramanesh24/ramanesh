import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/safety_badges.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.store,
    this.onOpenReports,
  });

  final SafetyStore store;
  final VoidCallback? onOpenReports;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'All';

  static const _filters = [
    'All',
    'Unread',
    'Damage',
    'Repairs',
    'Completed',
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final scheme = Theme.of(context).colorScheme;
        final palette = context.safetyColors;
        final all = widget.store.notifications;
        final unread = widget.store.unreadNotificationCount;

        final filtered = all.where((n) {
          return switch (_filter) {
            'Unread' => !n.isRead,
            'Damage' => n.type == NotificationType.damageReport,
            'Repairs' => n.type == NotificationType.pendingRepair,
            'Completed' => n.type == NotificationType.completedMaintenance,
            _ => true,
          };
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(unread > 0 ? 'Notifications ($unread)' : 'Notifications'),
            actions: [
              if (unread > 0)
                IconButton(
                  tooltip: 'Mark all read',
                  onPressed: widget.store.markAllNotificationsRead,
                  icon: const Icon(Icons.done_all_rounded),
                ),
              if (all.isNotEmpty)
                IconButton(
                  tooltip: 'Clear all',
                  onPressed: widget.store.clearNotifications,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filter),
                          selected: _filter == filter,
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  EmptyStateCard(
                    icon: Icons.notifications_none_rounded,
                    title: 'No notifications',
                    message: _filter == 'Unread'
                        ? 'You\'re all caught up on playground safety alerts.'
                        : 'New damage reports, pending repairs, and completed maintenance updates will appear here.',
                  )
                else
                  ...filtered.map((item) {
                    final (fg, bg) = switch (item.type) {
                      NotificationType.damageReport => (
                        palette.critical,
                        palette.criticalContainer,
                      ),
                      NotificationType.pendingRepair => (
                        palette.medium,
                        palette.mediumContainer,
                      ),
                      NotificationType.completedMaintenance => (
                        palette.safe,
                        palette.safeContainer,
                      ),
                    };

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        color: item.isRead
                            ? null
                            : scheme.primaryContainer.withValues(alpha: 0.25),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            widget.store.markNotificationRead(item.id);
                            if (widget.onOpenReports != null) {
                              Navigator.pop(context);
                              widget.onOpenReports!();
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    item.type.icon,
                                    size: 20,
                                    color: fg,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item.title,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    fontWeight: item.isRead
                                                        ? FontWeight.w700
                                                        : FontWeight.w800,
                                                  ),
                                            ),
                                          ),
                                          if (!item.isRead)
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color: scheme.primary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        item.message,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                              height: 1.38,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Text(
                                            item.playgroundName,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color: scheme.primary,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          Text(
                                            ' · ${SafetyFormatters.relativeTime(item.timestamp)}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelSmall
                                                ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Dismiss',
                                  onPressed: () =>
                                      widget.store.deleteNotification(item.id),
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 18,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}
