import 'package:flutter/material.dart';

import 'src/app_shell.dart';
import 'src/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = PlannerStore();
  await store.load();
  runApp(PlannerApp(store: store));
}
