import 'package:drift/drift.dart';
import '../database/database.dart';
import 'data_maintenance.dart';

class CustomFieldService {
  CustomFieldService(this.db);
  final AppDatabase db;

  void _available() {
    final state = DataMaintenance.instance;
    if (state.working || state.needsRecovery || state.notice != null) {
      throw const FormatException('Please finish the data operation first.');
    }
  }

  Future<List<CustomField>> globals() =>
      (db.select(db.customFields)
            ..where((f) => f.alterId.equals(0))
            ..orderBy([
              (f) => OrderingTerm.asc(f.sortOrder),
              (f) => OrderingTerm.asc(f.fieldId),
            ]))
          .get();

  Future<void> reorderGlobals(
    List<CustomField> expected,
    List<int> orderedIds,
  ) async {
    _available();
    await db.transaction(() async {
      _available();
      final current = await globals();
      if (current.length != expected.length ||
          current.any((f) => !expected.contains(f)) ||
          orderedIds.length != current.length ||
          orderedIds.toSet().length != current.length ||
          current.any((f) => !orderedIds.contains(f.fieldId))) {
        throw const FormatException(
          'The fields changed. Reopen the list before reordering.',
        );
      }
      for (var i = 0; i < orderedIds.length; i++) {
        await (db.update(db.customFields)
              ..where((f) => f.fieldId.equals(orderedIds[i])))
            .write(CustomFieldsCompanion(sortOrder: Value(i + 1)));
      }
    });
  }

  Future<void> saveGlobal({
    CustomField? expected,
    required String name,
    required String type,
  }) async {
    _available();
    name = name.trim();
    if (name.isEmpty || !['text', 'number', 'date', 'link'].contains(type)) {
      throw const FormatException(
        'Enter a field name and choose a supported type.',
      );
    }
    await db.transaction(() async {
      _available();
      final fields = await globals();
      if (expected != null && !fields.contains(expected)) {
        throw const FormatException(
          'This field changed. Close and reopen the editor.',
        );
      }
      if (fields.any(
        (f) =>
            f.fieldId != expected?.fieldId &&
            f.fieldName.toLowerCase() == name.toLowerCase(),
      )) {
        throw const FormatException(
          'A global field with this name already exists.',
        );
      }
      if (expected == null) {
        final order =
            fields.fold<int>(
              0,
              (value, f) => f.sortOrder > value ? f.sortOrder : value,
            ) +
            1;
        await db
            .into(db.customFields)
            .insert(
              CustomFieldsCompanion.insert(
                alterId: 0,
                fieldName: name,
                fieldType: Value(type),
                sortOrder: Value(order),
              ),
            );
        for (final member in await db.select(db.alters).get()) {
          final existing =
              await (db.select(db.customFields)..where(
                    (f) =>
                        f.alterId.equals(member.alterId) &
                        f.fieldName.equals(name),
                  ))
                  .get();
          if (existing.isEmpty) {
            await db
                .into(db.customFields)
                .insert(
                  CustomFieldsCompanion.insert(
                    alterId: member.alterId,
                    fieldName: name,
                    fieldType: Value(type),
                  ),
                );
          }
        }
      } else {
        await (db.update(
          db.customFields,
        )..where((f) => f.fieldName.equals(expected.fieldName))).write(
          CustomFieldsCompanion(fieldName: Value(name), fieldType: Value(type)),
        );
      }
    });
  }

  static DateTime? parseDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final match = RegExp(
      r'^(\d{1,2})/(\d{1,2})/(\d{4})$',
    ).firstMatch(value.trim());
    if (match == null) return DateTime.tryParse(value);
    final day = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final year = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    return date.year == year && date.month == month && date.day == day
        ? date
        : null;
  }

  Future<void> deleteField(CustomField expected) async {
    _available();
    await db.transaction(() async {
      _available();
      final current = await (db.select(
        db.customFields,
      )..where((f) => f.fieldId.equals(expected.fieldId))).getSingleOrNull();
      if (current != expected) {
        throw const FormatException(
          'This field changed. Reopen it before removing it.',
        );
      }
      await (db.delete(db.customFields)..where(
            (f) => expected.alterId == 0
                ? f.fieldName.equals(expected.fieldName)
                : f.fieldId.equals(expected.fieldId),
          ))
          .go();
    });
  }

  Future<void> createMemberFields(
    int memberId,
    List<Map<String, dynamic>> templateFields,
  ) async {
    _available();
    await db.transaction(() async {
      _available();
      final current = await (db.select(
        db.customFields,
      )..where((f) => f.alterId.equals(memberId))).get();
      if (current.isNotEmpty)
        throw const FormatException('This member already has custom fields.');
      final names = <String>{};
      for (var i = 0; i < templateFields.length; i++) {
        final field = templateFields[i];
        final name = field['fieldName'];
        final value = field['fieldValue'];
        final type = field['fieldType'] ?? 'text';
        final private = field['isPrivate'] ?? false;
        final order = field['sortOrder'] ?? i + 1;
        if (name is! String ||
            name.trim().isEmpty ||
            (value != null && value is! String) ||
            type is! String ||
            private is! bool ||
            order is! int ||
            order < 0) {
          throw const FormatException(
            'This template contains an invalid custom field.',
          );
        }
        names.add(name);
        await db
            .into(db.customFields)
            .insert(
              CustomFieldsCompanion.insert(
                alterId: memberId,
                fieldName: name,
                fieldValue: Value(value as String?),
                fieldType: Value(type),
                isPrivate: Value(private),
                sortOrder: Value(order),
              ),
            );
      }
      for (final field in await globals()) {
        if (!names.contains(field.fieldName)) {
          await db
              .into(db.customFields)
              .insert(
                CustomFieldsCompanion.insert(
                  alterId: memberId,
                  fieldName: field.fieldName,
                  fieldType: Value(field.fieldType),
                  isPrivate: Value(field.isPrivate),
                ),
              );
        }
      }
    });
  }
}
