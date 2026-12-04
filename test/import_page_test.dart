import 'dart:async';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/services/accessibility_service.dart';
import 'package:multiplicity/services/data_maintenance.dart';
import 'package:multiplicity/services/import_service.dart';

void main() {
  testWidgets(
    'closing an import page before its response does not update disposed state',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      DataMaintenance.instance.working = false;
      DataMaintenance.instance.needsRecovery = false;
      DataMaintenance.instance.notice = null;
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      final response = Completer<http.Response>();
      final finished = Completer<void>();
      final service = ImportService(
        database: database,
        client: MockClient((request) async {
          if (request.url.path.endsWith('/members')) {
            finished.complete();
            return http.Response('[]', 200);
          }
          return response.future;
        }),
      );
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: AccessibilityService.instance,
          child: MaterialApp(home: ImportPage(service: service)),
        ),
      );
      await tester.enterText(find.byType(TextField), 'test-token');
      await tester.ensureVisible(find.text('Import from PluralKit'));
      await tester.tap(find.text('Import from PluralKit'));
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
      response.complete(http.Response('{}', 200));
      await tester.runAsync(() async {
        await finished.future;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.runAsync(() => database.close());
    },
  );
}
