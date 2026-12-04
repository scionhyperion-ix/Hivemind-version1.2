import 'dart:convert';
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
import 'package:multiplicity/services/backup_service.dart';
import 'package:multiplicity/services/backup_codec.dart';
import 'package:multiplicity/services/data_maintenance.dart';
import 'package:multiplicity/services/data_snapshot.dart';
import 'package:multiplicity/services/encryption.dart';
import 'package:multiplicity/services/pin_service.dart';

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
    'pending preference restoration completes on restart and is repeatable',
    () async {
      SharedPreferences.setMockInitialValues({
        'sys_name': 'Old name',
        'sys_username': 'Old username',
        'unrelated_key': 'Keep',
      });
      await app.db.customStatement(
        'INSERT INTO app_metadata (key, value) VALUES (?, ?)',
        [
          'pending_preferences',
          jsonEncode({'sys_name': 'Restored name', 'a11y_font_size': 2}),
        ],
      );
      await BackupService.instance.recoverPendingOperations();
      await BackupService.instance.recoverPendingOperations();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('sys_name'), 'Restored name');
      expect(prefs.getString('sys_username'), null);
      expect(prefs.getString('unrelated_key'), 'Keep');
      expect(
        await app.db.customSelect('SELECT * FROM app_metadata').get(),
        isEmpty,
      );
    },
  );

  test(
    'interrupted wipe finishes files, preferences, credentials and safety copies',
    () async {
      SharedPreferences.setMockInitialValues({
        'sys_name': 'Private name',
        'custom_front_statuses': ['Private status'],
        'unrelated_key': 'Keep',
      });
      await PinService.instance.setPin('123456');
      final previousKey = await const FlutterSecureStorage().read(
        key: 'journal_encryption_key_v2',
      );
      final avatars = await Directory(
        '${root.path}/documents/avatars',
      ).create();
      final avatar = await File(
        '${avatars.path}/1234567890123.jpg',
      ).writeAsBytes([1, 2]);
      await app.db.customStatement(
        'INSERT INTO alters (system_id, name, avatar_path) VALUES (?, ?, ?)',
        [1, 'Alex', avatar.path],
      );
      final unrelated = await File(
        '${avatars.path}/9876543210123.jpg',
      ).writeAsString('Keep');
      final copies = await Directory(
        '${root.path}/documents/hivemind_backups',
      ).create();
      final safety = await File(
        '${copies.path}/before_restore_123.hivemind',
      ).writeAsString('Sensitive copy');
      final external = await File(
        '${root.path}/documents/exported.hivemind',
      ).writeAsString('User backup');
      final crop = await File(
        '${root.path}/cache/crop_123.jpg',
      ).writeAsBytes([3, 4]);
      final snapshot = DataSnapshot(
        app.db,
        EncryptionService.instance,
        Directory('${root.path}/documents'),
      );
      await snapshot.wipeDatabase();
      await BackupService.instance.recoverPendingOperations();
      await BackupService.instance.recoverPendingOperations();
      expect(await avatar.exists(), false);
      expect(await safety.exists(), false);
      expect(await crop.exists(), false);
      expect(await unrelated.readAsString(), 'Keep');
      expect(await external.exists(), true);
      expect(await PinService.instance.isLockEnabled(), false);
      expect(
        await const FlutterSecureStorage().read(
          key: 'journal_encryption_key_v2',
        ),
        isNot(previousKey),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('sys_name'), null);
      expect(prefs.getStringList('custom_front_statuses'), null);
      expect(prefs.getString('unrelated_key'), 'Keep');
      expect(
        await app.db.customSelect('SELECT * FROM app_metadata').get(),
        isEmpty,
      );
      expect(
        (await app.db.select(app.db.systemTable).get()).single.systemId,
        1,
      );
    },
  );
  test(
    'reviewed restore saves an encrypted safety copy and keeps the current PIN',
    () async {
      await PinService.instance.setPin('123456');
      await app.db.customStatement(
        "INSERT INTO alters (system_id, name) VALUES (1, 'Current member')",
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('sys_name', 'Current system');
      final snapshot = DataSnapshot(
        app.db,
        EncryptionService.instance,
        Directory('${root.path}/documents'),
      );
      final incoming = await snapshot.capture({'sys_name': 'Restored system'});
      ((incoming['tables'] as Map)['alters'] as List).single['name'] =
          'Restored member';
      final result = await BackupService.instance.importBackup(
        incoming,
        'separate backup password',
      );
      expect(result.success, true, reason: result.message);
      expect(
        (await app.db.select(app.db.alters).get()).single.name,
        'Restored member',
      );
      expect(prefs.getString('sys_name'), 'Restored system');
      expect(await PinService.instance.verifyPin('123456'), true);
      final safety = await BackupCodec.decode(
        await File(result.savedPath!).readAsBytes(),
        'separate backup password',
      );
      expect(
        ((safety['tables'] as Map)['alters'] as List).single['name'],
        'Current member',
      );
      expect((safety['preferences'] as Map)['sys_name'], 'Current system');
      expect(DataMaintenance.instance.needsRecovery, false);
      expect(
        await app.db.customSelect('SELECT * FROM app_metadata').get(),
        isEmpty,
      );
    },
  );
  for (final damage in ['missing image', 'unreadable journal']) {
    test(
      'healthy backup restores over $damage with original data preserved',
      () async {
        await app.db.customStatement(
          "INSERT INTO alters (system_id, name) VALUES (1, 'Current member')",
        );
        final snapshot = DataSnapshot(
          app.db,
          EncryptionService.instance,
          Directory('${root.path}/documents'),
        );
        final incoming = await snapshot.capture({});
        ((incoming['tables'] as Map)['alters'] as List).single['name'] =
            'Restored member';
        if (damage == 'missing image') {
          await app.db.customStatement(
            "UPDATE alters SET avatar_path = '/missing/image.jpg'",
          );
        } else {
          await app.db.customStatement(
            'INSERT INTO journal_entries (system_id, title, content, created_at, updated_at) VALUES (?, ?, ?, ?, ?)',
            [
              1,
              'Damaged journal',
              Uint8List.fromList([1, 2, 3]),
              100,
              100,
            ],
          );
        }
        final key = await const FlutterSecureStorage().read(
          key: 'journal_encryption_key_v2',
        );
        final result = await BackupService.instance.importBackup(
          incoming,
          'separate backup password',
        );
        expect(result.success, true, reason: result.message);
        expect(result.message, contains('requires manual recovery'));
        expect(
          (await app.db.select(app.db.alters).get()).single.name,
          'Restored member',
        );
        final bytes = await File(result.savedPath!).readAsBytes();
        final archive = await BackupCodec.decode(
          bytes,
          'separate backup password',
        );
        expect(archive['archive_type'], 'damaged_data_recovery_v1');
        expect(archive['journal_key_base64'], key);
        final tables = archive['tables'] as Map;
        expect((tables['alters'] as List).single['name'], 'Current member');
        if (damage == 'missing image') {
          expect(
            (tables['alters'] as List).single['avatar_path'],
            '/missing/image.jpg',
          );
        } else {
          expect(
            base64Decode(
              (tables['journal_entries'] as List)
                  .single['content']['blob_base64'],
            ),
            [1, 2, 3],
          );
        }
        await expectLater(
          BackupService.instance.prepareImport(
            bytes,
            'separate backup password',
          ),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              contains('manual recovery'),
            ),
          ),
        );
        expect(DataMaintenance.instance.needsRecovery, false);
      },
    );
  }

  test(
    'failure to save safety copy leaves current data accessible and unchanged',
    () async {
      await app.db.customStatement(
        "INSERT INTO alters (system_id, name) VALUES (1, 'Current member')",
      );
      final snapshot = DataSnapshot(
        app.db,
        EncryptionService.instance,
        Directory('${root.path}/documents'),
      );
      final incoming = await snapshot.capture({});
      ((incoming['tables'] as Map)['alters'] as List).single['name'] =
          'Restored member';
      await File(
        '${root.path}/documents/hivemind_backups',
      ).writeAsString('Obstruct backup folder');
      final result = await BackupService.instance.importBackup(
        incoming,
        'separate backup password',
      );
      expect(result.success, false);
      expect(result.savedPath, null);
      expect(
        (await app.db.select(app.db.alters).get()).single.name,
        'Current member',
      );
      expect(DataMaintenance.instance.needsRecovery, false);
      expect(DataMaintenance.instance.working, false);
    },
  );
}
