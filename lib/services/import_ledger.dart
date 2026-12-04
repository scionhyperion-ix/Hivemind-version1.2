import 'dart:convert';
import 'package:drift/drift.dart';
import '../database/database.dart';
import 'data_snapshot.dart';

class ImportLedger {
  final AppDatabase db;
  ImportLedger(this.db);

  String identity(dynamic id, Map<String, dynamic> fields) {
    if (id is String && id.isNotEmpty || id is int) return '$id';
    final keys = fields.keys.toList()..sort();
    return 'content:${DataSnapshot.digest(utf8.encode(jsonEncode({for (final k in keys) k: fields[k]})))}';
  }

  Future<(int, bool)> insert(
    String source,
    String entity,
    String remoteId,
    Map<String, dynamic> fields,
  ) async {
    final table = db.allTables.singleWhere((t) => t.actualTableName == entity);
    final key = table.$primaryKey.single.$name;
    final links = await db
        .customSelect(
          'SELECT local_id FROM import_records WHERE source = ? AND entity = ? AND remote_id = ?',
          variables: [
            Variable.withString(source),
            Variable.withString(entity),
            Variable.withString(remoteId),
          ],
        )
        .get();
    if (links.isNotEmpty) {
      final id = links.single.read<int>('local_id');
      if ((await db
              .customSelect(
                'SELECT 1 FROM "$entity" WHERE "$key" = ?',
                variables: [Variable.withInt(id)],
              )
              .get())
          .isNotEmpty) {
        return (id, false);
      }
    }
    int? existing;
    final matches = await db
        .customSelect(
          'SELECT "$key" FROM "$entity" WHERE ${fields.keys.map((k) => '"$k" IS ?').join(' AND ')} '
          'AND "$key" NOT IN (SELECT local_id FROM import_records WHERE entity = ?) LIMIT 2',
          variables: [
            ...fields.values.map((v) => Variable(v)),
            Variable.withString(entity),
          ],
        )
        .get();
    if (matches.length == 1) existing = matches.single.read<int>(key);
    final id =
        existing ??
        await db.customInsert(
          'INSERT INTO "$entity" (${fields.keys.map((k) => '"$k"').join(',')}) VALUES (${List.filled(fields.length, '?').join(',')})',
          variables: fields.values.map((v) => Variable(v)).toList(),
          updates: {table},
        );
    await db.customStatement(
      'INSERT OR REPLACE INTO import_records (source, entity, remote_id, local_id) VALUES (?, ?, ?, ?)',
      [source, entity, remoteId, id],
    );
    return (id, existing == null);
  }
}
