import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/main.dart' as app;
import 'package:multiplicity/services/backup_codec.dart';
import 'package:multiplicity/services/data_maintenance.dart';
import 'package:multiplicity/services/encryption.dart';
import 'package:multiplicity/services/scheduled_backup_service.dart';

class TemporaryPaths extends PathProviderPlatform {
  final String root;
  TemporaryPaths(this.root);
  @override
  Future<String?> getApplicationDocumentsPath() async => '$root/documents';
  @override
  Future<String?> getApplicationSupportPath() async => '$root/support';
  @override
  Future<String?> getTemporaryPath() async => '$root/cache';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory root;
  late PathProviderPlatform previous;
  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    root = await Directory.systemTemp.createTemp('hivemind_recovery_');
    for (final folder in ['documents', 'support', 'cache']) {
      await Directory('${root.path}/$folder').create();
    }
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = TemporaryPaths(root.path);
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    app.db = AppDatabase.forTesting(NativeDatabase.memory());
    await app.db.customSelect('SELECT 1').get();
    await EncryptionService.instance.init();
    DataMaintenance.instance.working = false;
    DataMaintenance.instance.needsRecovery = false;
    DataMaintenance.instance.notice = null;
  });
  tearDown(() async {
    await app.db.close();
    PathProviderPlatform.instance = previous;
    debugDefaultTargetPlatformOverride = null;
    await root.delete(recursive: true);
  });

  test(
    'scheduled backup encrypts data, keeps seven copies, and respects recovery',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('scheduled_backup_days', 1);
      await const FlutterSecureStorage().write(
        key: 'scheduled_backup_password',
        value: 'test backup password',
      );
      await app.db.customStatement(
        "UPDATE system_table SET status = 'Resting'",
      );
      final folder = await ScheduledBackupService.directory();
      final interrupted = File('${folder.path}/scheduled_99.hivemind.pending');
      await interrupted.writeAsString('interrupted');
      for (var i = 0; i < 7; i++) {
        await File(
          '${folder.path}/scheduled_${1000 + i}.hivemind',
        ).writeAsString('old copy');
      }
      expect(
        await ScheduledBackupService.runDue(
          force: true,
          databaseOverride: app.db,
        ),
        true,
      );
      expect(await interrupted.exists(), false);
      final files = await ScheduledBackupService.files();
      expect(files, hasLength(7));
      final payload = await BackupCodec.decode(
        await files.first.readAsBytes(),
        'test backup password',
      );
      expect(
        ((payload['tables'] as Map)['system_table'] as List).single['status'],
        'Resting',
      );
      expect(
        await ScheduledBackupService.runDue(databaseOverride: app.db),
        true,
      );
      expect(
        (await ScheduledBackupService.files()).first.path,
        files.first.path,
      );
      await app.db.customStatement(
        "INSERT INTO app_metadata (key, value) VALUES ('pending_preferences', '{}')",
      );
      expect(
        await ScheduledBackupService.runDue(
          force: true,
          databaseOverride: app.db,
        ),
        false,
      );
      expect(
        (await ScheduledBackupService.files()).first.path,
        files.first.path,
      );
      expect(prefs.getString('scheduled_backup_error'), isNot(equals(null)));
      await ScheduledBackupService.clearAfterWipe();
      expect(await ScheduledBackupService.files(), isEmpty);
      expect(prefs.containsKey('scheduled_backup_days'), false);
      expect(
        await const FlutterSecureStorage().read(
          key: 'scheduled_backup_password',
        ),
        null,
      );
    },
  );
}
