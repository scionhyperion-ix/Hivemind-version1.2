import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplicity/services/data_maintenance.dart';
import 'package:multiplicity/widgets/data_maintenance_gate.dart';

void main() {
  for (final mode in ['working', 'recovery', 'notice']) {
    testWidgets('$mode withdraws focus and the hidden text input connection', (
      tester,
    ) async {
      final state = DataMaintenance.instance;
      state.working = false;
      state.needsRecovery = false;
      state.notice = null;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: DataMaintenanceGate(
            child: Scaffold(body: TextField(focusNode: focus)),
          ),
        ),
      );
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, true);
      if (mode == 'working') {
        state.begin();
      } else if (mode == 'recovery') {
        state.finish(recovery: true);
      } else {
        state.notice = 'Done';
        state.finish();
      }
      await tester.pump();
      await tester.pump();
      expect(focus.hasFocus, false);
      expect(tester.testTextInput.hasAnyClients, false);
      focus.requestFocus();
      await tester.pump();
      expect(focus.hasFocus, false);
      state.notice = null;
      state.finish();
      await tester.pump();
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, true);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
