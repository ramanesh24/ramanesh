import 'package:material_ui/material_ui.dart';

import '../services/safety_store.dart';
import '../widgets/report_dialog.dart';

Future<void> showSettingsSheet(
  BuildContext context,
  SafetyStore store, {
  VoidCallback? onShowWelcome,
}) {
  final nameCtrl = TextEditingController(text: store.inspectorName);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => ListenableBuilder(
      listenable: store,
      builder: (context, _) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              Text(
                'Appearance',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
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
              const SizedBox(height: 18),
              Text(
                'Default Inspector Name',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        hintText: 'e.g., Jordan Lee',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    onPressed: () {
                      store.setInspectorName(nameCtrl.text);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Default inspector name saved.'),
                        ),
                      );
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (store.accountEmail != null || store.accountPhone != null) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(store.inspectorName),
                  subtitle: Text(
                    [
                      if (store.accountEmail != null) store.accountEmail!,
                      if (store.accountPhone != null) store.accountPhone!,
                    ].join(' · '),
                  ),
                ),
                const Divider(),
              ],
              if (onShowWelcome != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.waving_hand_outlined),
                  title: const Text('View welcome page'),
                  subtitle: const Text('Playground safety overview & login'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    onShowWelcome();
                  },
                ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.description_outlined),
                title: const Text('Export open hazards summary'),
                subtitle: const Text('Copy plain-text list for maintenance'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  showSafetyReportDialog(
                    context,
                    title: 'Open Hazards Report',
                    reportText: store.formatOpenHazardsReport(),
                  );
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.restart_alt_rounded),
                title: const Text('Reset sample data'),
                subtitle: const Text('Restore demo playgrounds & inspections'),
                onTap: () {
                  store.resetDemoData();
                  Navigator.pop(sheetContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Demo safety data restored.')),
                  );
                },
              ),
              const SizedBox(height: 6),
              Text(
                'PlaygroundLens v1.0.0 · Offline-first local storage',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  ).whenComplete(nameCtrl.dispose);
}
