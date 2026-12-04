import 'dart:io';
import 'dart:ui';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:workmanager/workmanager.dart';
import '../database/database.dart';
import 'data_snapshot.dart';
import 'backup_codec.dart';
import 'encryption.dart';
import 'data_operation_lock.dart';

@pragma('vm:entry-point')
void scheduledBackupDispatcher() {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  Workmanager().executeTask((task, input) async {
    if (task != ScheduledBackupService.task) return true;
    return ScheduledBackupService.runDue();
  });
}

class ScheduledBackupService {
  static const task = 'hivemind.encrypted.backup';
  static const _storage = FlutterSecureStorage();
  static bool get supported => Platform.isAndroid;
  static Future<void> initialize() async {
    if (supported) await Workmanager().initialize(scheduledBackupDispatcher);
  }

  static Future<void> configure(int days, String password) async {
    if (!supported)
      throw const FormatException(
        'Background scheduling is available on Android.',
      );
    if (![1, 7].contains(days) || password.length < 12)
      throw const FormatException(
        'Choose daily or weekly and a password of at least 12 characters.',
      );
    await DataOperationLock.run(() async {
      await initialize();
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final previousDays = prefs.getInt('scheduled_backup_days');
      final previousPassword = await _storage.read(
        key: 'scheduled_backup_password',
      );
      await _storage.write(key: 'scheduled_backup_password', value: password);
      await prefs.setInt('scheduled_backup_days', days);
      try {
        await Workmanager().registerPeriodicTask(
          task,
          task,
          frequency: Duration(days: days),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
          constraints: Constraints(
            requiresBatteryNotLow: true,
            requiresStorageNotLow: true,
          ),
        );
      } catch (_) {
        if (previousDays == null) {
          await prefs.remove('scheduled_backup_days');
        } else {
          await prefs.setInt('scheduled_backup_days', previousDays);
        }
        if (previousPassword == null) {
          await _storage.delete(key: 'scheduled_backup_password');
        } else {
          await _storage.write(
            key: 'scheduled_backup_password',
            value: previousPassword,
          );
        }
        rethrow;
      }
    });
  }

  static Future<void> disable() async {
    if (supported) await Workmanager().cancelByUniqueName(task);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('scheduled_backup_days');
    await _storage.delete(key: 'scheduled_backup_password');
  }

  static Future<Directory> directory() async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory(
      p.join(root.path, 'hivemind_scheduled_backups'),
    );
    final type = await FileSystemEntity.type(
      directory.path,
      followLinks: false,
    );
    if (type != FileSystemEntityType.notFound &&
        type != FileSystemEntityType.directory)
      throw const FormatException('Backup folder is not a regular directory.');
    await directory.create(recursive: true);
    return directory;
  }

  static Future<List<File>> files() async {
    final folder = await directory();
    final result = <File>[];
    await for (final file in folder.list(followLinks: false)) {
      if (await FileSystemEntity.type(file.path, followLinks: false) ==
              FileSystemEntityType.file &&
          RegExp(r'^scheduled_\d+\.hivemind$').hasMatch(p.basename(file.path)))
        result.add(File(file.path));
    }
    result.sort((a, b) => b.path.compareTo(a.path));
    return result;
  }

  static Future<void> _clearPending() async {
    final folder = await directory();
    await for (final file in folder.list(followLinks: false)) {
      if (file is File &&
          RegExp(
            r'^scheduled_\d+\.hivemind\.pending$',
          ).hasMatch(p.basename(file.path))) {
        await file.delete();
      }
    }
  }

  static Future<void> clearAfterWipe() async {
    await disable();
    await _clearPending();
    for (final file in await files()) {
      await file.delete();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('scheduled_backup_last');
    await prefs.remove('scheduled_backup_error');
  }

  static Future<bool> runDue({
    bool force = false,
    AppDatabase? databaseOverride,
  }) async {
    try {
      return await DataOperationLock.run(() async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.reload();
        final days = prefs.getInt('scheduled_backup_days');
        if (days == null) return true;
        final last = prefs.getInt('scheduled_backup_last');
        if (!force &&
            last != null &&
            DateTime.now().millisecondsSinceEpoch - last <
                Duration(days: days).inMilliseconds)
          return true;
        final password = await _storage.read(key: 'scheduled_backup_password');
        if (password == null)
          throw const FormatException(
            'The saved backup password is unavailable. Configure backups again.',
          );
        final database = databaseOverride ?? AppDatabase();
        try {
          return await database.transaction(() async {
            await database.customStatement(
              "INSERT OR REPLACE INTO app_metadata (key, value) VALUES ('scheduled_backup_lock', '1')",
            );
            final pending = await database
                .customSelect(
                  "SELECT key FROM app_metadata WHERE key IN ('wipe_pending', 'pending_preferences')",
                )
                .get();
            if (pending.isNotEmpty)
              throw const FormatException(
                'Finish data recovery before backing up.',
              );
            await _clearPending();
            await EncryptionService.instance.init();
            final root = await getApplicationDocumentsDirectory();
            final snapshot = DataSnapshot(
              database,
              EncryptionService.instance,
              root,
              preferencePaths: {
                for (final key in ['sys_avatar_path', 'sys_banner_path'])
                  if (prefs.getString(key) != null) prefs.getString(key)!,
              },
            );
            final payload = await snapshot.capture({
              for (final key in DataSnapshot.preferenceTypes.keys)
                if (prefs.containsKey(key)) key: prefs.get(key),
            });
            await snapshot.validate(payload);
            final bytes = await BackupCodec.encode(payload, password);
            final folder = await directory();
            final file = File(
              p.join(
                folder.path,
                'scheduled_${DateTime.now().microsecondsSinceEpoch}.hivemind',
              ),
            );
            final staging = File('${file.path}.pending');
            try {
              await staging.writeAsBytes(bytes, flush: true);
              await staging.rename(file.path);
            } finally {
              if (await staging.exists()) await staging.delete();
            }
            await prefs.setInt(
              'scheduled_backup_last',
              DateTime.now().millisecondsSinceEpoch,
            );
            await prefs.remove('scheduled_backup_error');
            for (final old in (await files()).skip(7)) {
              await old.delete();
            }
            await database.customStatement(
              "DELETE FROM app_metadata WHERE key = 'scheduled_backup_lock'",
            );
            return true;
          });
        } finally {
          if (databaseOverride == null) await database.close();
        }
      });
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'scheduled_backup_error',
        'The last backup could not finish. Check storage and your backup settings, then retry.',
      );
      return false;
    }
  }
}
