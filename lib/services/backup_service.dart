import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart' show Value, Expression;
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../database/database.dart';
import '../main.dart';

const _backupVersion = 1;

class BackupService {
  static BackupService? _instance;
  static BackupService get instance => _instance ??= BackupService._();
  BackupService._();

  // ── Export ───────────────────────────────────────────────────────────────

  Future<BackupResult> exportBackup() async {
    try {
      // System
      final system = await db.select(db.systemTable).getSingleOrNull();

      // Subsystems
      final subsystems = await db.select(db.subsystems).get();

      // Alters
      final alters = await db.select(db.alters).get();

      // Tags
      final tags = await db.select(db.tags).get();

      // AlterTags
      final alterTags = await db.select(db.alterTags).get();

      // FrontEntries
      final frontEntries = await db.select(db.frontEntries).get();

      // JournalEntries
      final journals = await db.select(db.journalEntries).get();

      // CustomFields
      final customFields = await db.select(db.customFields).get();

      final backup = {
        'backup_version': _backupVersion,
        'exported_at': DateTime.now().toIso8601String(),
        'app': 'multiplicity',
        'encryption_warning':
            'Journal entries in this backup are encrypted. '
            'They can only be decrypted on a device that has the same '
            'encryption key. If you are restoring to a new device, '
            'journal content will be unreadable without transferring '
            'your encryption key manually.',
        'system': system == null
            ? null
            : {
                'system_id': system.systemId,
                'name': system.name,
                'description': system.description,
                'created_at': system.createdAt.toIso8601String(),
                'updated_at': system.updatedAt.toIso8601String(),
              },
        'subsystems': subsystems
            .map((s) => {
                  'subsystem_id': s.subsystemId,
                  'system_id': s.systemId,
                  'name': s.name,
                  'description': s.description,
                  'colour': s.colour,
                  'created_at': s.createdAt.toIso8601String(),
                  'updated_at': s.updatedAt.toIso8601String(),
                })
            .toList(),
        'alters': await Future.wait(alters.map((a) async {
          String? avatarB64;
          String? bannerB64;

          if (a.avatarPath != null) {
            final f = File(a.avatarPath!);
            if (await f.exists()) avatarB64 = base64Encode(await f.readAsBytes());
          }
          if (a.bannerPath != null) {
            final f = File(a.bannerPath!);
            if (await f.exists()) bannerB64 = base64Encode(await f.readAsBytes());
          }

          return {
            'alter_id': a.alterId,
            'system_id': a.systemId,
            'subsystem_id': a.subsystemId,
            'name': a.name,
            'display_name': a.displayName,
            'pronouns': a.pronouns,
            'description': a.description,
            'avatar_url': a.avatarUrl,
            'colour': a.colour,
            'is_archived': a.isArchived,
            'is_pinned': a.isPinned,
            'created_at': a.createdAt.toIso8601String(),
            'updated_at': a.updatedAt.toIso8601String(),
            'avatar_data': avatarB64,
            'banner_data': bannerB64,
          };
        })),
        'tags': tags
            .map((t) => {
                  'tag_id': t.tagId,
                  'system_id': t.systemId,
                  'name': t.name,
                  'colour': t.colour,
                })
            .toList(),
        'alter_tags': alterTags
            .map((at) => {
                  'alter_id': at.alterId,
                  'tag_id': at.tagId,
                })
            .toList(),
        'front_entries': frontEntries
            .map((f) => {
                  'entry_id': f.entryId,
                  'system_id': f.systemId,
                  'alter_id': f.alterId,
                  'start_time': f.startTime.toIso8601String(),
                  'end_time': f.endTime?.toIso8601String(),
                  'is_main_fronter': f.isMainFronter,
                  'status': f.status,
                  'notes': f.notes,
                })
            .toList(),
        'journal_entries': journals
            .map((j) => {
                  'journal_id': j.journalId,
                  'system_id': j.systemId,
                  'alter_id': j.alterId,
                  'title': j.title,
                  'content': base64Encode(j.content),
                  'content_iv': j.contentIv != null
                      ? base64Encode(j.contentIv!)
                      : null,
                  'is_private': j.isPrivate,
                  'is_system_journal': j.isSystemJournal,
                  'content_warning': j.contentWarning,
                  'created_at': j.createdAt.toIso8601String(),
                  'updated_at': j.updatedAt.toIso8601String(),
                })
            .toList(),
        'custom_fields': customFields
            .map((cf) => {
                  'field_id': cf.fieldId,
                  'alter_id': cf.alterId,
                  'field_name': cf.fieldName,
                  'field_value': cf.fieldValue,
                  'field_type': cf.fieldType,
                  'is_private': cf.isPrivate,
                })
            .toList(),
      };

      final jsonString =
          const JsonEncoder.withIndent('  ').convert(backup);
      final fileName =
          'multiplicity_backup_${DateTime.now().millisecondsSinceEpoch}.json';

      // ── Save to Downloads (Android) or Documents (iOS) ──────────────
      Directory? saveDir;
      if (Platform.isAndroid) {
        saveDir = Directory('/storage/emulated/0/Download');
        if (!await saveDir.exists()) {
          saveDir = await getApplicationDocumentsDirectory();
        }
      } else {
        saveDir = await getApplicationDocumentsDirectory();
      }

      final file = File(p.join(saveDir.path, fileName));
      await file.writeAsString(jsonString, encoding: utf8);

      final memberCount = alters.length;
      final journalCount = journals.length;
      return BackupResult(
        success: true,
        message:
            'Backup saved to ${Platform.isAndroid ? 'Downloads' : 'Documents'}'
            '$memberCount members, $journalCount journal entries.\n\nFile: $fileName',
        savedPath: file.path,
      );
    } catch (e) {
      return BackupResult(
        success: false,
        message: 'Export failed: ${e.toString()}',
      );
    }
  }

  // ── Import ───────────────────────────────────────────────────────────────

  Future<BackupResult> importBackup() async {
  try {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'gz'], // ← added gz
      withData: false,
    );

    if (picked == null || picked.files.isEmpty) {
      return BackupResult(success: false, message: 'No file selected.');
    }

    final pickedFile = picked.files.single;
    final isGzip = pickedFile.name.toLowerCase().endsWith('.gz');
    String jsonString;

    if (pickedFile.path != null) {
      final bytes = await File(pickedFile.path!).readAsBytes();
      final decodedBytes = isGzip ? GZipCodec().decode(bytes) : bytes;
      jsonString = utf8.decode(decodedBytes);
    } else if (pickedFile.bytes != null) {
      final decodedBytes = isGzip
          ? GZipCodec().decode(pickedFile.bytes!)
          : pickedFile.bytes!;
      jsonString = utf8.decode(decodedBytes);
    } else {
      return BackupResult(
        success: false,
        message: 'Could not read the selected file.',
      );
    }

      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      if (data['app'] != 'multiplicity') {
        return BackupResult(
          success: false,
          message: 'This doesn\'t look like a Multiplicity backup file.',
        );
      }

      final version = data['backup_version'] as int? ?? 1;
      if (version > _backupVersion) {
        return BackupResult(
          success: false,
          message:
              'This backup was made with a newer version of Multiplicity. '
              'Please update the app and try again.',
        );
      }

      int imported = 0;
      int skipped = 0;

      final appDir = await getApplicationDocumentsDirectory();

      // ── Subsystems ──────────────────────────────────────────────────
      final subsystems = (data['subsystems'] as List<dynamic>? ?? []);
      final Map<int, int> subsystemIdMap = {};
      for (final s in subsystems) {
        final existing = await (db.select(db.subsystems)
              ..where((sub) => sub.name.equals(s['name'] as String)))
            .getSingleOrNull();
        if (existing != null) {
          subsystemIdMap[s['subsystem_id'] as int] = existing.subsystemId;
          skipped++;
        } else {
          final newId = await db.into(db.subsystems).insert(
                SubsystemsCompanion(
                  systemId: const Value(1),
                  name: Value(s['name'] as String),
                  description: Value(s['description'] as String?),
                  colour: Value(s['colour'] as String?),
                ),
              );
          subsystemIdMap[s['subsystem_id'] as int] = newId;
          imported++;
        }
      }

      // ── Tags ────────────────────────────────────────────────────────
      final tags = (data['tags'] as List<dynamic>? ?? []);
      final Map<int, int> tagIdMap = {};
      for (final t in tags) {
        final existing = await (db.select(db.tags)
              ..where((tag) => tag.name.equals(t['name'] as String)))
            .getSingleOrNull();
        if (existing != null) {
          tagIdMap[t['tag_id'] as int] = existing.tagId;
          skipped++;
        } else {
          final newId = await db.into(db.tags).insert(
                TagsCompanion(
                  systemId: const Value(1),
                  name: Value(t['name'] as String),
                  colour: Value(t['colour'] as String?),
                ),
              );
          tagIdMap[t['tag_id'] as int] = newId;
          imported++;
        }
      }

      // ── Alters ──────────────────────────────────────────────────────
      final alters = (data['alters'] as List<dynamic>? ?? []);
      final Map<int, int> alterIdMap = {};
      for (final a in alters) {
        final existing = await (db.select(db.alters)
              ..where((alt) => alt.name.equals(a['name'] as String)))
            .getSingleOrNull();
        if (existing != null) {
          alterIdMap[a['alter_id'] as int] = existing.alterId;
          skipped++;
        } else {
          final remappedSubsystemId = a['subsystem_id'] != null
              ? subsystemIdMap[a['subsystem_id'] as int]
              : null;
          final newId = await db.into(db.alters).insert(
                AltersCompanion(
                  systemId: const Value(1),
                  subsystemId: Value(remappedSubsystemId),
                  name: Value(a['name'] as String),
                  displayName: Value(a['display_name'] as String?),
                  pronouns: Value(a['pronouns'] as String?),
                  description: Value(a['description'] as String?),
                  avatarUrl: Value(a['avatar_url'] as String?),
                  colour: Value(a['colour'] as String?),
                  isArchived: Value(a['is_archived'] as bool? ?? false),
                  isPinned: Value(a['is_pinned'] as bool? ?? false),
                ),
              );

          // ── Restore images ─────────────────────────────────────────
          String? savedAvatarPath;
          String? savedBannerPath;

          if (a['avatar_data'] != null) {
            final bytes = base64Decode(a['avatar_data'] as String);
            final file =
                File(p.join(appDir.path, 'avatars', '$newId.jpg'));
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes);
            savedAvatarPath = file.path;
          }
          if (a['banner_data'] != null) {
            final bytes = base64Decode(a['banner_data'] as String);
            final file =
                File(p.join(appDir.path, 'banners', '$newId.jpg'));
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes);
            savedBannerPath = file.path;
          }

          if (savedAvatarPath != null || savedBannerPath != null) {
            await (db.update(db.alters)
                  ..where((alt) => alt.alterId.equals(newId)))
                .write(AltersCompanion(
                  avatarPath: Value(savedAvatarPath),
                  bannerPath: Value(savedBannerPath),
                ));
          }

          alterIdMap[a['alter_id'] as int] = newId;
          imported++;
        }
      }

      // ── AlterTags ───────────────────────────────────────────────────
      final alterTags = (data['alter_tags'] as List<dynamic>? ?? []);
      for (final at in alterTags) {
        final newAlterId = alterIdMap[at['alter_id'] as int];
        final newTagId = tagIdMap[at['tag_id'] as int];
        if (newAlterId == null || newTagId == null) continue;
        await db.into(db.alterTags).insertOnConflictUpdate(
              AlterTagsCompanion(
                alterId: Value(newAlterId),
                tagId: Value(newTagId),
              ),
            );
      }

      // ── Front entries ───────────────────────────────────────────────
      final frontEntries =
          (data['front_entries'] as List<dynamic>? ?? []);
      for (final f in frontEntries) {
        final newAlterId = alterIdMap[f['alter_id'] as int];
        if (newAlterId == null) continue;
        final startTime = DateTime.parse(f['start_time'] as String);
        final existing = await (db.select(db.frontEntries)
              ..where((fe) => Expression.and([
                    fe.alterId.equals(newAlterId),
                    fe.startTime.equals(startTime),
                  ])))
            .getSingleOrNull();
        if (existing != null) {
          skipped++;
          continue;
        }
        await db.into(db.frontEntries).insert(
              FrontEntriesCompanion(
                systemId: const Value(1),
                alterId: Value(newAlterId),
                startTime: Value(startTime),
                endTime: Value(f['end_time'] != null
                    ? DateTime.parse(f['end_time'] as String)
                    : null),
                isMainFronter:
                    Value(f['is_main_fronter'] as bool? ?? false),
                status: Value(f['status'] as String?),
                notes: Value(f['notes'] as String?),
              ),
            );
        imported++;
      }

      // ── Journal entries ─────────────────────────────────────────────
      final journals =
          (data['journal_entries'] as List<dynamic>? ?? []);
      int journalsImported = 0;
      for (final j in journals) {
        final newAlterId = j['alter_id'] != null
            ? alterIdMap[j['alter_id'] as int]
            : null;
        final createdAt = DateTime.parse(j['created_at'] as String);
        final existing = await (db.select(db.journalEntries)
              ..where((je) => je.createdAt.equals(createdAt)))
            .getSingleOrNull();
        if (existing != null) {
          skipped++;
          continue;
        }
        await db.into(db.journalEntries).insert(
              JournalEntriesCompanion(
                systemId: const Value(1),
                alterId: Value(newAlterId),
                title: Value(j['title'] as String?),
                content: Value(base64Decode(j['content'] as String)),
                contentIv: Value(j['content_iv'] != null
                    ? base64Decode(j['content_iv'] as String)
                    : null),
                isPrivate: Value(j['is_private'] as bool? ?? false),
                isSystemJournal:
                    Value(j['is_system_journal'] as bool? ?? true),
                contentWarning:
                    Value(j['content_warning'] as String?),
              ),
            );
        journalsImported++;
        imported++;
      }

      // ── Custom fields ───────────────────────────────────────────────
      final customFields =
          (data['custom_fields'] as List<dynamic>? ?? []);
      for (final cf in customFields) {
        final oldAlterId = cf['alter_id'] as int;
        final newAlterId =
            oldAlterId == 0 ? 0 : alterIdMap[oldAlterId];
        if (newAlterId == null) continue;
        final existing = await (db.select(db.customFields)
              ..where((f) => Expression.and([
                    f.alterId.equals(newAlterId),
                    f.fieldName.equals(cf['field_name'] as String),
                  ])))
            .getSingleOrNull();
        if (existing != null) {
          skipped++;
          continue;
        }
        await db.into(db.customFields).insert(
              CustomFieldsCompanion(
                alterId: Value(newAlterId),
                fieldName: Value(cf['field_name'] as String),
                fieldValue: Value(cf['field_value'] as String?),
                fieldType:
                    Value(cf['field_type'] as String? ?? 'text'),
                isPrivate: Value(cf['is_private'] as bool? ?? false),
              ),
            );
        imported++;
      }

      final journalNote = journalsImported > 0
          ? ' $journalsImported journal entries imported! ⚠️ journal content may be unreadable on this device if the encryption key differs.'
          : '';

      return BackupResult(
        success: true,
        message:
            'Import complete — $imported items added, $skipped already existed.$journalNote',
        hasJournalWarning: journalsImported > 0,
      );
    } catch (e) {
      return BackupResult(
        success: false,
        message: 'Import failed: ${e.toString()}',
      );
    }
  }

  // ── Wipe ─────────────────────────────────────────────────────────────────

  Future<BackupResult> wipeAllData() async {
    try {
      await db.delete(db.journalEntries).go();
      await db.delete(db.frontEntries).go();
      await db.delete(db.customFields).go();
      await db.delete(db.alterTags).go();
      await db.delete(db.alters).go();
      await db.delete(db.tags).go();
      await db.delete(db.subsystems).go();
      await db.delete(db.systemTable).go();
      return BackupResult(success: true, message: 'All data wiped.');
    } catch (e) {
      return BackupResult(
          success: false,
          message: 'Wipe failed: ${e.toString()}');
    }
  }
}

class BackupResult {
  final bool success;
  final String message;
  final bool hasJournalWarning;
  final String? savedPath;
  BackupResult({
    required this.success,
    required this.message,
    this.hasJournalWarning = false,
    this.savedPath,
  });
}