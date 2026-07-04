import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:terminplanner/src/app_shell.dart';
import 'package:terminplanner/src/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows sign in screen', (tester) async {
    final store = PlannerStore(enableReminderTimer: false);
    await tester.pumpWidget(PlannerApp(store: store));
    await tester.pump();

    expect(
      find.descendant(of: find.byType(FilledButton), matching: find.text('Sign in')),
      findsOneWidget,
    );
  });
}
