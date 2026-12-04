import 'data_operation_lock.dart';
import 'scheduled_backup_service.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import 'accessibility_service.dart';
import 'backup_codec.dart';
import 'backup_reader.dart';
import 'data_maintenance.dart';
import 'data_snapshot.dart';
import 'encryption.dart';
import 'fronting_notification_service.dart';
import 'page_names_service.dart';
import 'pin_service.dart';

class BackupService {
  static final instance = BackupService._();
  BackupService._();

  Future<DataSnapshot> _snapshot() async {
    final prefs = await SharedPreferences.getInstance();
    return DataSnapshot(
      db,
      EncryptionService.instance,
      await getApplicationDocumentsDirectory(),
      preferencePaths: {
        for (final key in ['sys_avatar_path', 'sys_banner_path'])
          if (prefs.getString(key) != null) prefs.getString(key)!,
      },
    );
  }

  Future<Map<String, dynamic>> _preferences() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final key in DataSnapshot.preferenceTypes.keys)
        if (prefs.containsKey(key)) key: prefs.get(key),
    };
  }

  Future<({File file, bool recoveryArchive})> _saveSafetyCopy(
    String password,
  ) async {
    final snapshot = await _snapshot();
    final preferences = await _preferences();
    Map<String, dynamic> payload;
    var recoveryArchive = false;
    try {
      payload = await snapshot.capture(preferences);
      await snapshot.validate(payload);
    } on FormatException catch (error) {
      payload = await snapshot.capture(
        preferences,
        recoveryReason: error.message,
      );
      recoveryArchive = true;
    }
    final bytes = await BackupCodec.encode(payload, password);
    final dir = Directory(p.join(snapshot.documents.path, 'hivemind_backups'));
    final type = await FileSystemEntity.type(dir.path, followLinks: false);
    if (type != FileSystemEntityType.notFound &&
        type != FileSystemEntityType.directory) {
      throw const FormatException('Backup folder is not a regular directory.');
    }
    await dir.create(recursive: true);
    final file = File(
      p.join(
        dir.path,
        'before_restore_${DateTime.now().microsecondsSinceEpoch}.hivemind',
      ),
    );
    final pending = File('${file.path}.pending');
    try {
      await pending.writeAsBytes(bytes, flush: true);
      await pending.rename(file.path);
    } finally {
      if (await pending.exists()) await pending.delete();
    }
    return (file: file, recoveryArchive: recoveryArchive);
  }

  Future<BackupResult> exportBackup(String password) =>
      DataOperationLock.run(() => _exportBackup(password));

  Future<BackupResult> _exportBackup(String password) async {
    final state = DataMaintenance.instance;
    state.begin();
    try {
      final snapshot = await _snapshot();
      final payload = await snapshot.capture(await _preferences());
      await snapshot.validate(payload);
      final bytes = await BackupCodec.encode(payload, password);
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save encrypted backup',
        fileName:
            'hivemind_backup_${DateTime.now().millisecondsSinceEpoch}.hivemind',
        type: FileType.custom,
        allowedExtensions: ['hivemind'],
        bytes: bytes,
      );
      if (path == null) {
        return BackupResult(success: false, message: 'Export cancelled.');
      }
      if (!Platform.isAndroid && !Platform.isIOS) {
        final file = File(path);
        final staging = await file.parent.createTemp('.hivemind_export_');
        try {
          final complete = File(p.join(staging.path, 'backup.hivemind'));
          await complete.writeAsBytes(bytes, flush: true);
          await complete.rename(path);
        } finally {
          await staging.delete(recursive: true);
        }
      }
      return BackupResult(
        success: true,
        message: 'Encrypted backup saved. Keep its password separately.\n$path',
        savedPath: path,
      );
    } catch (error) {
      return BackupResult(
        success: false,
        message: _error(error, 'Export failed.'),
      );
    } finally {
      state.finish();
    }
  }

  Future<Uint8List?> pickBackup() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['hivemind', 'json', 'gz'],
      withReadStream: true,
      withData: false,
    );
    if (picked == null) return null;
    final file = picked.files.single;
    if (file.size > BackupCodec.maxBytes) {
      throw const FormatException('Backup exceeds the 128 MB limit.');
    }
    final source = file.path != null
        ? File(file.path!).openRead()
        : file.readStream ??
              (file.bytes == null
                  ? null
                  : Stream<List<int>>.value(file.bytes!));
    if (source == null) throw const FormatException('Unable to read backup.');
    return BackupReader.read(
      source,
      compressed: file.name.toLowerCase().endsWith('.gz'),
    );
  }

  bool isLegacy(Uint8List bytes) {
    if (bytes.length > BackupCodec.maxBytes) {
      throw const FormatException('Backup exceeds the 128 MB limit.');
    }
    final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    return (json['backup_version'] ?? 1) == 1;
  }

  Future<Map<String, dynamic>> prepareImport(
    Uint8List bytes,
    String password,
  ) async {
    final snapshot = await _snapshot();
    final payload = isLegacy(bytes)
        ? snapshot.convertLegacy(
            jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
          )
        : await BackupCodec.decode(bytes, password);
    if (payload['archive_type'] == 'damaged_data_recovery_v1') {
      throw const FormatException(
        'This is a recovery archive of damaged data, not a restorable backup. '
        'Keep it and its password for manual recovery. Use your healthy backup to restore the app.',
      );
    }
    await snapshot.validate(payload);
    return payload;
  }

  Future<BackupResult> importBackup(
    Map<String, dynamic> payload,
    String password,
  ) => DataOperationLock.run(() => _importBackup(payload, password));

  Future<BackupResult> _importBackup(
    Map<String, dynamic> payload,
    String password,
  ) async {
    final state = DataMaintenance.instance;
    state.begin();
    File? safety;
    var replacementStarted = false;
    var copyDescription = 'Your safety copy uses the same backup password.';
    try {
      final snapshot = await _snapshot();
      await snapshot.validate(payload);
      final copy = await _saveSafetyCopy(password);
      safety = copy.file;
      if (copy.recoveryArchive) {
        copyDescription =
            'Current data was damaged. An encrypted recovery archive preserves '
            'the original records and available app images using the same backup password. '
            'It requires manual recovery and cannot recreate missing images or repair unreadable journals.';
      }
      replacementStarted = true;
      await FrontingNotificationService.instance.suspend();
      await snapshot.restore(payload);
      await recoverPendingOperations();
      await _reload();
      state.notice = 'Backup restored. $copyDescription\n${safety.path}';
      state.finish(refresh: true);
      return BackupResult(
        success: true,
        message: 'Backup restored. $copyDescription\n${safety.path}',
        savedPath: safety.path,
      );
    } catch (error) {
      state.notice = safety == null ? null : 'Safety copy: ${safety.path}';
      state.finish(recovery: replacementStarted);
      return BackupResult(
        success: false,
        message:
            '${_error(error, 'Restore failed.')} '
            '${safety == null ? 'Existing data was not replaced.' : 'Safety copy: ${safety.path}'}',
      );
    }
  }

  Future<void> _applyPreferences(Map<String, dynamic> values) async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in DataSnapshot.preferenceTypes.keys) {
      final value = values[key];
      final bool ok;
      if (value == null) {
        ok = await prefs.remove(key);
      } else if (value is String) {
        ok = await prefs.setString(key, value);
      } else if (value is bool) {
        ok = await prefs.setBool(key, value);
      } else if (value is int) {
        ok = await prefs.setInt(key, value);
      } else {
        ok = await prefs.setStringList(key, (value as List).cast<String>());
      }
      if (!ok) throw StateError('Unable to save app preferences.');
    }
  }

  Future<void> recoverPendingOperations() =>
      DataOperationLock.run(_recoverPendingOperations);

  Future<void> _recoverPendingOperations() async {
    final wipe = await db
        .customSelect(
          "SELECT value FROM app_metadata WHERE key = 'wipe_pending'",
        )
        .get();
    if (wipe.isNotEmpty) {
      await ScheduledBackupService.clearAfterWipe();
      await FrontingNotificationService.instance.suspend();
      await DefaultCacheManager().emptyCache();
      final cache = await getTemporaryDirectory();
      await for (final entry in cache.list(followLinks: false)) {
        if (await FileSystemEntity.type(entry.path, followLinks: false) ==
                FileSystemEntityType.file &&
            RegExp(r'^crop_\d+\.jpg$').hasMatch(p.basename(entry.path))) {
          await File(entry.path).delete();
        }
      }
      final snapshot = await _snapshot();
      final manifest = await db
          .customSelect(
            "SELECT value FROM app_metadata WHERE key = 'wipe_files'",
          )
          .get();
      final recordedPaths = manifest.isEmpty
          ? <String>{}
          : (jsonDecode(manifest.single.read<String>('value')) as List)
                .cast<String>()
                .toSet();
      for (final file in await snapshot.managedFiles(
        includePending: true,
        additionalPaths: recordedPaths,
      )) {
        await file.delete();
      }
      final backups = Directory(
        p.join(snapshot.documents.path, 'hivemind_backups'),
      );
      final type = await FileSystemEntity.type(
        backups.path,
        followLinks: false,
      );
      if (type == FileSystemEntityType.directory) {
        await for (final entry in backups.list(followLinks: false)) {
          if (await FileSystemEntity.type(entry.path, followLinks: false) ==
                  FileSystemEntityType.file &&
              RegExp(
                r'^before_restore_\d+\.hivemind(?:\.pending)?$',
              ).hasMatch(p.basename(entry.path))) {
            await File(entry.path).delete();
          }
        }
      } else if (type != FileSystemEntityType.notFound) {
        throw const FormatException(
          'Backup folder is not a regular directory.',
        );
      }
      await _applyPreferences({});
      await EncryptionService.instance.resetAfterWipe();
      await PinService.instance.resetAfterWipe();
      await db.customStatement(
        "DELETE FROM app_metadata WHERE key IN ('wipe_pending', 'wipe_files')",
      );
      await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
      await db.customStatement('VACUUM');
    }
    final restore = await db
        .customSelect(
          "SELECT value FROM app_metadata WHERE key = 'pending_preferences'",
        )
        .get();
    if (restore.isNotEmpty) {
      await _applyPreferences(
        jsonDecode(restore.single.read<String>('value'))
            as Map<String, dynamic>,
      );
      await db.customStatement(
        "DELETE FROM app_metadata WHERE key = 'pending_preferences'",
      );
    }
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  Future<void> _reload() async {
    await AccessibilityService.instance.init();
    await PageNamesService.instance.init();
    await FrontingNotificationService.instance.init();
  }

  Future<void> retryRecovery() async {
    final state = DataMaintenance.instance;
    state.begin();
    try {
      await recoverPendingOperations();
      await _reload();
      state.finish(refresh: true);
    } catch (_) {
      state.finish(recovery: true);
    }
  }

  Future<BackupResult> wipeAllData() => DataOperationLock.run(_wipeAllData);

  Future<BackupResult> _wipeAllData() async {
    final state = DataMaintenance.instance;
    state.begin();
    try {
      await FrontingNotificationService.instance.suspend();
      final snapshot = await _snapshot();
      await snapshot.managedFiles();
      await snapshot.wipeDatabase();
      await recoverPendingOperations();
      await _reload();
      state.notice =
          'Local app data and internal safety copies were deleted. Exported backups outside the app remain.';
      state.finish(refresh: true);
      return BackupResult(
        success: true,
        message:
            'Local app data and internal safety copies were deleted. Exported backups outside the app remain.',
      );
    } catch (error) {
      state.finish(recovery: true);
      return BackupResult(
        success: false,
        message: _error(error, 'Deletion could not finish.'),
      );
    }
  }

  String _error(Object error, String fallback) => error is FormatException
      ? error.message
      : '$fallback Please check file access and available storage, then try again.';
}

class BackupResult {
  final bool success;
  final String message;
  final String? savedPath;
  BackupResult({required this.success, required this.message, this.savedPath});
}
