import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import '../main.dart';

class ExportService {
  static ExportService? _instance;
  static ExportService get instance => _instance ??= ExportService._();
  ExportService._();

  Future<ExportResult> exportForDiscordBot() async {
    try {
      // ── Fetch system ────────────────────────────────────────────────
      final system = await db.select(db.systemTable).getSingleOrNull();
      final systemName = system?.name ?? 'My System';

      // ── Fetch all non-archived members ──────────────────────────────
      final alters = await (db.select(db.alters)
            ..where((a) => a.isArchived.equals(false)))
          .get();

      // ── Fetch current front ─────────────────────────────────────────
      final activeFront = await (db.select(db.frontEntries)
            ..where((f) => f.endTime.isNull()))
          .get();

      // ── Fetch tags ──────────────────────────────────────────────────
      final allTags = await db.select(db.tags).get();
      final allAlterTags = await db.select(db.alterTags).get();

      // ── Fetch subsystems ────────────────────────────────────────────
      final allSubsystems = await db.select(db.subsystems).get();

      // ── Fetch custom fields (public only) ───────────────────────────
      final allCustomFields = await (db.select(db.customFields)
            ..where((cf) => cf.isPrivate.equals(false)))
          .get();

      // ── Build members array ─────────────────────────────────────────
      final membersJson = alters.map((alter) {
        final alterTagIds = allAlterTags
            .where((at) => at.alterId == alter.alterId)
            .map((at) => at.tagId)
            .toSet();
        final tagNames = allTags
            .where((t) => alterTagIds.contains(t.tagId))
            .map((t) => t.name)
            .toList();
        final subsystem = allSubsystems
            .where((s) => s.subsystemId == alter.subsystemId)
            .map((s) => s.name)
            .firstOrNull;
        final fields = allCustomFields
            .where((cf) => cf.alterId == alter.alterId)
            .map((cf) => {
                  'name': cf.fieldName,
                  'value': cf.fieldValue ?? '',
                })
            .where((cf) => (cf['value'] as String).isNotEmpty)
            .toList();
        final avatarUrl = alter.avatarUrl;

        return {
          'id': alter.alterId,
          'name': alter.name,
          'display_name': alter.displayName,
          'pronouns': alter.pronouns,
          'description': alter.description,
          'colour': alter.colour,
          'avatar_url': avatarUrl,
          'is_pinned': alter.isPinned,
          'subsystem': subsystem,
          'tags': tagNames,
          'custom_fields': fields,
        };
      }).toList();

      // ── Build current_front array ───────────────────────────────────
      final frontJson = activeFront.map((entry) => {
            'alter_id': entry.alterId,
            'since': entry.startTime.toIso8601String(),
            'is_main_fronter': entry.isMainFronter,
            'status': entry.status,
          }).toList();

      // ── Assemble final JSON ─────────────────────────────────────────
      final export = {
        'exported_at': DateTime.now().toIso8601String(),
        'system_name': systemName,
        'members': membersJson,
        'current_front': frontJson,
      };

      // ── Save to file ────────────────────────────────────────────────
      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'multiplicity_export.json'));
      await file.writeAsString(
        const JsonEncoder.withIndent('  ').convert(export),
        encoding: utf8,
      );

      // ── Share / save via system share sheet ─────────────────────────
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/json')],
        subject: 'Multiplicity Discord Bot Export',
      );

      return ExportResult(
        success: true,
        message: 'Exported ${alters.length} members successfully!',
        filePath: file.path,
      );
    } catch (e) {
      return ExportResult(
        success: false,
        message: 'Export failed: ${e.toString()}',
      );
    }
  }
}

class ExportResult {
  final bool success;
  final String message;
  final String? filePath;
  ExportResult({required this.success, required this.message, this.filePath});
}
