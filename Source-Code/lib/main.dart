import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/safety_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await SafetyStore.create();
  runApp(PlaygroundLensApp(store: store));
}
