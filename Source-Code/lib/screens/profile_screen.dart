import 'package:material_ui/material_ui.dart';

import '../services/safety_store.dart';
import '../theme/app_theme.dart';
import '../widgets/report_dialog.dart';
import '../widgets/safety_badges.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.store,
    required this.onOpenPlaygrounds,
    required this.onOpenGuide,
    required this.onOpenLogin,
    required this.onOpenRegister,
    required this.onShowWelcome,
    required this.onLogout,
  });

  final SafetyStore store;
  final VoidCallback onOpenPlaygrounds;
  final VoidCallback onOpenGuide;
  final VoidCallback onOpenLogin;
  final VoidCallback onOpenRegister;
  final VoidCallback onShowWelcome;
  final VoidCallback onLogout;

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PL';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Future<void> _showEditNameDialog(BuildContext context) async {
    final saved = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: store.inspectorName),
    );
    if (saved != null && context.mounted) {
      store.setInspectorName(saved);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inspector name updated.')),
      );
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final palette = context.safetyColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout?'),
        content: const Text(
          'This clears your signed-in local profile details and returns to the Welcome screen. Your inspections and reports stay saved on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: palette.critical),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      store.logoutLocal();
      onLogout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;
    final hasAccount =
        store.accountEmail != null || store.accountPhone != null;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
        children: [
          Text(
            'Profile & Settings',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),

          // 1. User information
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'User Information',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [palette.heroMiddle, palette.heroEnd],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _initials(store.inspectorName),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              store.inspectorName,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            if (store.accountEmail != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                store.accountEmail!,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                            if (store.accountPhone != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                store.accountPhone!,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                            if (!hasAccount) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Local guest inspector profile',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit inspector name',
                        onPressed: () => _showEditNameDialog(context),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onOpenLogin,
                          icon: const Icon(Icons.login_rounded, size: 18),
                          label: Text(hasAccount ? 'Switch Login' : 'Login'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: onOpenRegister,
                          icon: const Icon(
                            Icons.person_add_alt_1_outlined,
                            size: 18,
                          ),
                          label: const Text('Register'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Quick profile stats
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
              child: Row(
                children: [
                  _ProfileStat(
                    value: '${store.totalInspectionCount}',
                    label: 'Inspections',
                    color: scheme.primary,
                  ),
                  Container(width: 1, height: 30, color: palette.subtleBorder),
                  _ProfileStat(
                    value: '${store.completedRepairCount}',
                    label: 'Repairs done',
                    color: palette.safe,
                  ),
                  Container(width: 1, height: 30, color: palette.subtleBorder),
                  _ProfileStat(
                    value: '${store.playgrounds.length}',
                    label: 'Playgrounds',
                    color: palette.infoAccent,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 2. Notification settings
          Text(
            'Notification Settings',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                SwitchListTile(
                  value: store.notifyDamageReports,
                  onChanged: (v) =>
                      store.setNotificationPreferences(damageReports: v),
                  title: const Text(
                    'New damage reports',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Alerts when equipment damage is logged'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: store.notifyPendingRepairs,
                  onChanged: (v) =>
                      store.setNotificationPreferences(pendingRepairs: v),
                  title: const Text(
                    'Pending repairs',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Updates for new and in-progress repair work',
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: store.notifyCompletedMaintenance,
                  onChanged: (v) =>
                      store.setNotificationPreferences(completedMaintenance: v),
                  title: const Text(
                    'Completed maintenance',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Confirmations when repairs finish'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Safety resources
          Text(
            'Safety Resources',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.park_outlined, color: scheme.primary),
                  title: const Text(
                    'Managed playgrounds',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${store.playgrounds.length} registered site${store.playgrounds.length == 1 ? '' : 's'}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenPlaygrounds,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.menu_book_outlined,
                    color: palette.infoAccent,
                  ),
                  title: const Text(
                    'Safety guide & calculators',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'Surfacing depth & head entrapment checker',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onOpenGuide,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.description_outlined,
                    color: palette.safe,
                  ),
                  title: const Text(
                    'Export open hazards report',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text('Copy formatted maintenance summary'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showSafetyReportDialog(
                    context,
                    title: 'Open Hazards Report',
                    reportText: store.formatOpenHazardsReport(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Appearance
          Text(
            'Appearance',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.brightness_auto_outlined),
                      label: Text('Auto'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_outlined),
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_outlined),
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {store.themeMode},
                  onSelectionChanged: (selection) =>
                      store.setThemeMode(selection.first),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // 3. App details
          Text(
            'App Details',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                const ListTile(
                  leading: PlaygroundLensLogo(size: 40),
                  title: Text(
                    'PlaygroundLens',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text('Playground equipment safety inspector'),
                ),
                const Divider(height: 1),
                const ListTile(
                  dense: true,
                  leading: Icon(Icons.info_outline_rounded, size: 20),
                  title: Text('Version'),
                  trailing: Text(
                    '1.0.0',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const Divider(height: 1),
                const ListTile(
                  dense: true,
                  leading: Icon(Icons.android_rounded, size: 20),
                  title: Text('Package ID'),
                  trailing: Text(
                    'com.example.playgroundlens',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                const Divider(height: 1),
                const ListTile(
                  dense: true,
                  leading: Icon(Icons.storage_rounded, size: 20),
                  title: Text('Storage mode'),
                  trailing: Text(
                    'Offline-first local',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.waving_hand_outlined),
                  title: const Text('View welcome page'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: onShowWelcome,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.restart_alt_rounded),
                  title: const Text('Reset sample data'),
                  subtitle: const Text('Restore demo playgrounds & inspections'),
                  onTap: () {
                    store.resetDemoData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Demo safety data restored.'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // 4. Logout option
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: palette.critical,
              side: BorderSide(
                color: palette.critical.withValues(alpha: 0.45),
                width: 1.3,
              ),
              minimumSize: const Size(double.infinity, 50),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Inspector Name'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Inspector name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
