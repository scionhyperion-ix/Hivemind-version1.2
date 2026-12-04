import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:pointycastle/digests/sha256.dart';
import '../database/database.dart';
import 'encryption.dart';

class DataSnapshot {
  DataSnapshot(
    this.db,
    this.encryption,
    this.documents, {
    this.preferencePaths = const {},
  });
  final Set<String> preferencePaths;
  final AppDatabase db;
  final EncryptionService encryption;
  final Directory documents;
  static const assetFolders = [
    'avatars',
    'banners',
    'markdown_images',
    'hivemind_restored_assets',
  ];
  static const preferenceTypes = <String, String>{
    'members_sort': 'string',
    'members_show_fronting': 'bool',
    'sys_name': 'string',
    'sys_username': 'string',
    'sys_pronouns': 'string',
    'sys_description': 'string',
    'sys_avatar_path': 'string',
    'sys_banner_path': 'string',
    'sys_accent_color': 'int',
    'sys_created_date': 'int',
    'custom_front_statuses': 'list',
    'a11y_font_size': 'int',
    'a11y_open_dyslexic': 'bool',
    'a11y_high_contrast': 'bool',
    'a11y_accent_colour': 'int',
    'a11y_dark_mode': 'bool',
    'a11y_reduced_motion': 'bool',
    'a11y_hide_subsystem_members': 'bool',
    'a11y_back_opens_menu': 'bool',
    'fronting_notif_enabled': 'bool',
    'page_name_dashboard': 'string',
    'page_name_members': 'string',
    'page_name_fronting': 'string',
    'page_name_journal': 'string',
    'page_name_analytics': 'string',
    'page_name_stats': 'string',
    'page_name_inner_chat': 'string',
    'page_name_settings': 'string',
  };

  static String digest(List<int> bytes) => SHA256Digest()
      .process(Uint8List.fromList(bytes))
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();

  Future<List<File>> managedFiles({
    bool includePending = false,
    Set<String> additionalPaths = const {},
  }) async {
    final references = {
      ...preferencePaths,
      ...additionalPaths,
    }.map(p.normalize).toSet();
    for (final table in db.allTables) {
      final columns = table.$columns
          .where((c) => c.$name.endsWith('_path'))
          .toList();
      if (columns.isEmpty) continue;
      final rows = await db
          .customSelect(
            'SELECT ${columns.map((c) => '"${c.$name}"').join(',')} FROM "${table.actualTableName}"',
          )
          .get();
      for (final row in rows) {
        for (final value in row.data.values) {
          if (value is String) references.add(p.normalize(value));
        }
      }
    }
    final result = <File>[];
    for (final name in assetFolders) {
      final folder = Directory(p.join(documents.path, name));
      if (await FileSystemEntity.type(folder.path, followLinks: false) ==
          FileSystemEntityType.notFound) {
        continue;
      }
      if (await FileSystemEntity.type(folder.path, followLinks: false) !=
          FileSystemEntityType.directory) {
        throw const FormatException(
          'An image folder is not a regular directory.',
        );
      }
      await for (final entity in folder.list(
        recursive: true,
        followLinks: false,
      )) {
        final type = await FileSystemEntity.type(
          entity.path,
          followLinks: false,
        );
        if (type == FileSystemEntityType.link) {
          throw const FormatException('Linked image files are not supported.');
        }
        final basename = p.basename(entity.path);
        final owned = name == 'hivemind_restored_assets'
            ? RegExp(r'^[a-f0-9]{64}\.[a-z0-9]{1,10}$').hasMatch(basename)
            : name == 'markdown_images'
            ? RegExp(r'^[a-f0-9]{64}\.[a-zA-Z0-9]{1,10}$').hasMatch(basename)
            : references.contains(p.normalize(entity.path));
        if (type == FileSystemEntityType.file &&
            (owned ||
                (includePending &&
                    name == 'hivemind_restored_assets' &&
                    RegExp(
                      r'^[a-f0-9]{64}\.[a-z0-9]{1,10}\.\d+\.pending$',
                    ).hasMatch(basename)))) {
          result.add(File(entity.path));
        }
      }
    }
    return result;
  }

  static dynamic transform(dynamic value, Map<String, String> replacements) {
    if (value is String) {
      value = replacements[value] ?? replacements[p.normalize(value)] ?? value;
      value = value.replaceAllMapped(RegExp(r'!\[([^\]]*)\]\(([^)]+)\)'), (
        match,
      ) {
        final source = match[2]!;
        final fragment = source.indexOf('#');
        final path = fragment < 0 ? source : source.substring(0, fragment);
        final suffix = fragment < 0 ? '' : source.substring(fragment);
        final replacement =
            replacements[path] ?? replacements[p.normalize(path)];
        return replacement == null
            ? match[0]!
            : '![${match[1]}]($replacement$suffix)';
      });
      for (final entry in replacements.entries) {
        value = value.replaceAll(entry.key, entry.value);
      }
      return value;
    }
    if (value is List) {
      return value.map((v) => transform(v, replacements)).toList();
    }
    if (value is Map) {
      return value.map((key, val) {
        if (key == 'custom_fields_json' && val is String) {
          return MapEntry(
            key,
            jsonEncode(transform(jsonDecode(val), replacements)),
          );
        }
        return MapEntry(key, transform(val, replacements));
      });
    }
    return value;
  }

  Future<Map<String, dynamic>> capture(
    Map<String, dynamic> preferences, {
    String? recoveryReason,
  }) async {
    final tables = <String, dynamic>{};
    await db.transaction(() async {
      for (final table in db.allTables) {
        final name = table.actualTableName;
        final rows = await db.customSelect('SELECT * FROM "$name"').get();
        tables[name] = rows.map((r) {
          final row = Map<String, dynamic>.from(r.data);
          if (name == 'journal_entries' && recoveryReason == null) {
            try {
              row['content'] = utf8.decode(
                encryption.decryptForBackup(row['content'] as Uint8List),
              );
              row['content_iv'] = null;
            } catch (_) {
              throw const FormatException(
                'A journal could not be decrypted. Export stopped to avoid creating an unusable backup.',
              );
            }
          }
          if (recoveryReason != null) {
            return row.map(
              (key, value) => MapEntry(
                key,
                value is Uint8List
                    ? {'blob_base64': base64Encode(value)}
                    : value,
              ),
            );
          }
          return row;
        }).toList();
      }
      tables['import_records'] =
          (await db.customSelect('SELECT * FROM import_records').get())
              .map((r) => Map<String, dynamic>.from(r.data))
              .toList();
    });
    final assets = <String, String>{};
    final replacements = <String, String>{};
    var total = 0;
    final files = await managedFiles(
      additionalPaths: {
        for (final key in ['sys_avatar_path', 'sys_banner_path'])
          if (preferences[key] is String) preferences[key] as String,
      },
    );
    if (files.length > 2000) {
      throw const FormatException('Too many image files for one backup.');
    }
    for (final file in files) {
      final length = await file.length();
      total += length;
      if (length > 20 * 1024 * 1024 || total > 48 * 1024 * 1024) {
        throw const FormatException(
          'Local images exceed the backup size limit.',
        );
      }
      final bytes = await file.readAsBytes();
      var extension = p.extension(file.path).toLowerCase();
      if (!RegExp(r'^\.[a-z0-9]{1,10}$').hasMatch(extension)) {
        extension = '.bin';
      }
      final id = '${digest(bytes)}$extension';
      assets[id] = base64Encode(bytes);
      replacements[file.uri.toString()] = 'hivemind-asset://$id';
      replacements[file.path] = 'hivemind-asset://$id';
      replacements[p.normalize(file.path)] = 'hivemind-asset://$id';
      replacements[file.path.replaceAll('\\', '/')] = 'hivemind-asset://$id';
    }
    if (recoveryReason != null) {
      return {
        'archive_type': 'damaged_data_recovery_v1',
        'schema_version': db.schemaVersion,
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'reason': recoveryReason,
        'tables': tables,
        'preferences': preferences,
        'journal_key_base64': encryption.recoveryKey(),
        'assets': assets,
        'asset_paths': replacements,
      };
    }
    final payload = Map<String, dynamic>.from(
      transform({
            'schema_version': db.schemaVersion,
            'exported_at': DateTime.now().toUtc().toIso8601String(),
            'tables': tables,
            'preferences': preferences,
          }, replacements)
          as Map,
    );
    payload['assets'] = assets;
    return payload;
  }

  Map<String, dynamic> convertLegacy(Map<String, dynamic> legacy) {
    if (legacy['app'] != 'multiplicity' ||
        (legacy['backup_version'] ?? 1) != 1) {
      throw const FormatException('Unsupported legacy backup.');
    }
    final tables = <String, dynamic>{
      for (final table in db.allTables) table.actualTableName: <dynamic>[],
    };
    tables['import_records'] = <dynamic>[];
    final assets = <String, String>{};
    for (final name in [
      'subsystems',
      'alters',
      'tags',
      'alter_tags',
      'front_entries',
      'journal_entries',
      'custom_fields',
    ]) {
      tables[name] = (legacy[name] as List? ?? []).map((value) {
        final row = Map<String, dynamic>.from(value as Map);
        for (final key in row.keys.toList()) {
          final value = row[key];
          if (value is bool) row[key] = value ? 1 : 0;
          if (value is String &&
              [
                'created_at',
                'updated_at',
                'start_time',
                'end_time',
              ].contains(key)) {
            row[key] = DateTime.parse(value).millisecondsSinceEpoch ~/ 1000;
          }
        }
        if (name == 'alters') {
          for (final kind in ['avatar', 'banner']) {
            final data = row.remove('${kind}_data');
            if (data != null) {
              final bytes = base64Decode(data as String);
              final id = '${digest(bytes)}.bin';
              assets[id] = data;
              row['${kind}_path'] = 'hivemind-asset://$id';
            }
          }
        }
        if (name == 'journal_entries') {
          try {
            row['content'] = utf8.decode(
              encryption.decryptForBackup(
                base64Decode(row['content'] as String),
              ),
            );
            row['content_iv'] = null;
          } catch (_) {
            throw const FormatException(
              'This older backup needs the original device journal key. Open it on that device and create a new password-protected backup. No data was changed.',
            );
          }
        }
        return row;
      }).toList();
    }
    final system = Map<String, dynamic>.from(
      legacy['system'] as Map? ?? {'system_id': 1, 'name': 'My System'},
    );
    for (final key in ['created_at', 'updated_at']) {
      if (system[key] is String) {
        system[key] =
            DateTime.parse(system[key] as String).millisecondsSinceEpoch ~/
            1000;
      }
    }
    tables['system_table'] = [system];
    tables['alter_subsystems'] = (tables['alters'] as List)
        .where((a) => a['subsystem_id'] != null)
        .map(
          (a) => {'alter_id': a['alter_id'], 'subsystem_id': a['subsystem_id']},
        )
        .toList();
    return {
      'schema_version': db.schemaVersion,
      'legacy': true,
      'tables': tables,
      'preferences': <String, dynamic>{},
      'assets': assets,
    };
  }

  Future<void> validate(Map<String, dynamic> payload) async {
    if (payload['schema_version'] == 21 && db.schemaVersion >= 22) {
      final tables = Map<String, dynamic>.from(payload['tables'] as Map);
      if (tables.containsKey('direct_relationships')) {
        throw const FormatException(
          'Unexpected relationships in an older backup.',
        );
      }
      tables['direct_relationships'] = <dynamic>[];
      payload['tables'] = tables;
      payload['schema_version'] = 22;
    }
    if (payload['schema_version'] == 22 && db.schemaVersion >= 23) {
      final tables = Map<String, dynamic>.from(payload['tables'] as Map);
      if (tables.containsKey('front_changes')) {
        throw const FormatException(
          'Unexpected front changes in an older backup.',
        );
      }
      tables['front_changes'] = <dynamic>[];
      payload['tables'] = tables;
      payload['schema_version'] = 23;
    }
    if (payload['schema_version'] == 23 && db.schemaVersion >= 24) {
      final tables = Map<String, dynamic>.from(payload['tables'] as Map);
      tables['system_table'] = (tables['system_table'] as List)
          .map(
            (row) => {...Map<String, dynamic>.from(row as Map), 'status': null},
          )
          .toList();
      payload['tables'] = tables;
      payload['schema_version'] = 24;
    }
    if (payload['schema_version'] == 24 && db.schemaVersion == 25) {
      final tables = Map<String, dynamic>.from(payload['tables'] as Map);
      tables['journal_entries'] = (tables['journal_entries'] as List)
          .map(
            (row) => {...Map<String, dynamic>.from(row as Map), 'is_pinned': 0},
          )
          .toList();
      payload['tables'] = tables;
      payload['schema_version'] = 25;
    }
    if (payload['schema_version'] != db.schemaVersion) {
      throw const FormatException('This backup needs a different app version.');
    }
    final prefs = Map<String, dynamic>.from(payload['preferences'] as Map);
    for (final entry in prefs.entries) {
      final value = entry.value;
      final valid = switch (preferenceTypes[entry.key]) {
        'string' => value is String,
        'int' => value is int,
        'bool' => value is bool,
        'list' => value is List && value.every((v) => v is String),
        _ => false,
      };
      if (!valid) throw const FormatException('Invalid backup preferences.');
    }
    if (prefs.containsKey('a11y_font_size') &&
        ![0, 1, 2].contains(prefs['a11y_font_size'])) {
      throw const FormatException('Invalid font size in backup.');
    }
    final assets = Map<String, dynamic>.from(payload['assets'] as Map);
    var total = 0;
    if (assets.length > 2000) {
      throw const FormatException('Too many images in backup.');
    }
    for (final asset in assets.entries) {
      if (!RegExp(r'^[a-f0-9]{64}\.[a-z0-9]{1,10}$').hasMatch(asset.key)) {
        throw const FormatException('Invalid image name in backup.');
      }
      final bytes = base64Decode(asset.value as String);
      total += bytes.length;
      if (bytes.length > 20 * 1024 * 1024 ||
          total > 48 * 1024 * 1024 ||
          !asset.key.startsWith(digest(bytes))) {
        throw const FormatException('Invalid image data in backup.');
      }
    }
    void checkPaths(dynamic value) {
      if (value is Map) {
        for (final entry in value.entries) {
          if (entry.key.toString().endsWith('_path') &&
              entry.value != null &&
              !(entry.value is String &&
                  RegExp(
                    r'^hivemind-asset://[a-f0-9]{64}\.[a-z0-9]{1,10}$',
                  ).hasMatch(entry.value as String))) {
            throw const FormatException(
              'A local profile image is missing or outside the app image folders. Re-select or remove that image before exporting.',
            );
          }
          checkPaths(entry.value);
        }
      } else if (value is List) {
        for (final item in value) {
          checkPaths(item);
        }
      } else if (value is String) {
        for (final image in RegExp(
          r'!\[[^\]]*\]\(([^)]+)\)',
        ).allMatches(value)) {
          final path = image[1]!.trim();
          if (!path.startsWith('http://') &&
              !path.startsWith('https://') &&
              !RegExp(
                r'^hivemind-asset://[a-f0-9]{64}\.[a-z0-9]{1,10}(#[^/]*)?$',
              ).hasMatch(path)) {
            throw const FormatException(
              'A local image in formatted text is missing from the app image folders. Re-select or remove it before exporting.',
            );
          }
        }
      }
    }

    checkPaths(payload['tables']);
    checkPaths(prefs);
    final encoded = jsonEncode({
      'tables': payload['tables'],
      'preferences': prefs,
    });
    for (final match in RegExp(
      r'hivemind-asset://([a-f0-9]+\.[a-z0-9]+)',
    ).allMatches(encoded)) {
      if (!assets.containsKey(match[1])) {
        throw const FormatException('An image is missing from the backup.');
      }
    }
    final check = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await check.customSelect('SELECT 1').get();
      await _writeRows(check, payload, pendingPreferences: false);
    } finally {
      await check.close();
    }
  }

  Future<void> _writeRows(
    AppDatabase target,
    Map<String, dynamic> payload, {
    required bool pendingPreferences,
  }) async {
    final tables = Map<String, dynamic>.from(payload['tables'] as Map);
    final expected = {
      ...target.allTables.map((t) => t.actualTableName),
      'import_records',
    };
    if (tables.keys.toSet().difference(expected).isNotEmpty ||
        expected.difference(tables.keys.toSet()).isNotEmpty) {
      throw const FormatException('Backup tables are missing or unsupported.');
    }
    await target.transaction(() async {
      for (final table in target.allTables.toList().reversed) {
        await target.customStatement('DELETE FROM "${table.actualTableName}"');
      }
      await target.customStatement('DELETE FROM import_records');
      await target.customStatement('DELETE FROM app_metadata');
      await target.customStatement(
        "INSERT INTO app_metadata (key, value) VALUES ('suppress_front_changes', '1')",
      );
      for (final name in expected) {
        final schema = await target
            .customSelect('PRAGMA table_info("$name")')
            .get();
        final columns = {for (final c in schema) c.read<String>('name'): c};
        final rows = tables[name] as List;
        if (rows.length > 200000) {
          throw const FormatException('Too many records in backup.');
        }
        for (final value in rows) {
          final row = Map<String, dynamic>.from(value as Map);
          if (row.isEmpty ||
              row.keys.any((k) => !columns.containsKey(k)) ||
              (payload['legacy'] != true &&
                  columns.keys.any((k) => !row.containsKey(k)))) {
            throw const FormatException('Invalid record fields in backup.');
          }
          for (final entry in row.entries) {
            final type = columns[entry.key]!.read<String>('type').toUpperCase();
            final v = entry.value;
            if (v == null) continue;
            final valid = type == 'TEXT'
                ? v is String
                : type == 'INTEGER'
                ? v is int
                : type == 'BLOB'
                ? v is String
                : false;
            if (!valid) {
              throw const FormatException('Invalid record value in backup.');
            }
          }
          if (name == 'journal_entries') {
            row['content'] = encryption.encrypt(
              Uint8List.fromList(utf8.encode(row['content'] as String)),
            );
            row['content_iv'] = null;
          }
          final fields = row.keys.map((k) => '"$k"').join(',');
          final placeholders = List.filled(row.length, '?').join(',');
          await target.customStatement(
            'INSERT INTO "$name" ($fields) VALUES ($placeholders)',
            row.values.toList(),
          );
        }
      }
      await target.customStatement(
        "DELETE FROM app_metadata WHERE key = 'suppress_front_changes'",
      );
      final systems = await target.select(target.systemTable).get();
      if (systems.length != 1 || systems.single.systemId != 1) {
        throw const FormatException('Backup must contain the primary system.');
      }
      if ((await target.customSelect('PRAGMA foreign_key_check').get())
          .isNotEmpty) {
        throw const FormatException('Backup contains broken record links.');
      }
      for (final sql in [
        'SELECT 1 FROM front_changes WHERE initial NOT IN (0, 1) OR mood NOT BETWEEN 1 AND 5 OR energy NOT BETWEEN 1 AND 5 OR previous_mood NOT BETWEEN 1 AND 5 OR previous_energy NOT BETWEEN 1 AND 5',
        'SELECT 1 FROM custom_fields WHERE alter_id != 0 AND alter_id NOT IN (SELECT alter_id FROM alters)',
        "SELECT 1 FROM direct_relationships r JOIN alters a ON a.alter_id = r.from_alter_id JOIN alters b ON b.alter_id = r.to_alter_id WHERE r.from_alter_id = r.to_alter_id OR r.system_id != a.system_id OR r.system_id != b.system_id OR trim(r.label) = '' OR r.mutual NOT IN (0, 1)",
        'SELECT 1 FROM relationship_groups WHERE system_id NOT IN (SELECT system_id FROM system_table)',
        'SELECT 1 FROM relationship_members WHERE group_id NOT IN (SELECT relationship_group_id FROM relationship_groups) OR alter_id NOT IN (SELECT alter_id FROM alters)',
        'SELECT 1 FROM relationship_notes WHERE group_id NOT IN (SELECT relationship_group_id FROM relationship_groups)',
      ]) {
        if ((await target.customSelect('$sql LIMIT 1').get()).isNotEmpty) {
          throw const FormatException('Backup contains broken record links.');
        }
      }
      for (final row
          in await target.customSelect('SELECT * FROM import_records').get()) {
        final entity = row.read<String>('entity');
        final table = target.allTables
            .where((t) => t.actualTableName == entity)
            .firstOrNull;
        if (table == null || table.$primaryKey.length != 1) {
          throw const FormatException('Invalid import history.');
        }
      }
      final parents = {
        for (final sub in await target.select(target.subsystems).get())
          sub.subsystemId: sub.parentSubsystemId,
      };
      for (final start in parents.keys) {
        final visited = <int>{};
        int? current = start;
        while (current != null) {
          if (!visited.add(current)) {
            throw const FormatException(
              'Backup contains a circular subsystem hierarchy.',
            );
          }
          current = parents[current];
        }
      }
      await target.repairChatRooms();
      await target.seedDefaults();
      if (pendingPreferences) {
        await target.customStatement(
          'INSERT INTO app_metadata (key, value) VALUES (?, ?)',
          ['pending_preferences', jsonEncode(payload['preferences'])],
        );
      }
    });
    target.notifyUpdates({
      for (final t in target.allTables) TableUpdate(t.actualTableName),
    });
  }

  Future<Map<String, dynamic>> restore(Map<String, dynamic> payload) async {
    await validate(payload);
    final root = Directory(p.join(documents.path, 'hivemind_restored_assets'));
    final type = await FileSystemEntity.type(root.path, followLinks: false);
    if (type != FileSystemEntityType.notFound &&
        type != FileSystemEntityType.directory) {
      throw const FormatException(
        'The restore folder is not a regular directory.',
      );
    }
    await root.create(recursive: true);
    final created = <File>[];
    var committed = false;
    try {
      final replacements = <String, String>{};
      for (final entry in (payload['assets'] as Map).entries) {
        final file = File(p.join(root.path, entry.key as String));
        final type = await FileSystemEntity.type(file.path, followLinks: false);
        if (type == FileSystemEntityType.notFound) {
          final pending = File(
            '${file.path}.${DateTime.now().microsecondsSinceEpoch}.pending',
          );
          try {
            await pending.writeAsBytes(
              base64Decode(entry.value as String),
              flush: true,
            );
            await pending.rename(file.path);
            created.add(file);
          } finally {
            if (await pending.exists()) await pending.delete();
          }
        } else if (type != FileSystemEntityType.file ||
            digest(await file.readAsBytes()) !=
                (entry.key as String).split('.').first) {
          throw const FormatException(
            'An existing restore image could not be verified.',
          );
        }
        replacements['hivemind-asset://${entry.key}'] = file.path.replaceAll(
          '\\',
          '/',
        );
      }
      final restored = Map<String, dynamic>.from(
        transform(payload, replacements) as Map,
      );
      await _writeRows(db, restored, pendingPreferences: true);
      committed = true;
      return Map<String, dynamic>.from(restored['preferences'] as Map);
    } finally {
      if (!committed) {
        for (final file in created) {
          if (await file.exists()) await file.delete();
        }
      }
    }
  }

  Future<void> wipeDatabase() async {
    final files = await managedFiles(includePending: true);
    await db.transaction(() async {
      for (final table in db.allTables.toList().reversed) {
        await db.customStatement('DELETE FROM "${table.actualTableName}"');
      }
      await db.customStatement('DELETE FROM import_records');
      await db.customStatement('DELETE FROM app_metadata');
      await db.seedDefaults();
      await db.customStatement(
        'INSERT INTO app_metadata (key, value) VALUES (?, ?)',
        ['wipe_pending', 'true'],
      );
      await db.customStatement(
        'INSERT INTO app_metadata (key, value) VALUES (?, ?)',
        ['wipe_files', jsonEncode(files.map((f) => f.path).toList())],
      );
    });
    db.notifyUpdates({
      for (final t in db.allTables) TableUpdate(t.actualTableName),
    });
  }
}
