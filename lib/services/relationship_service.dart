import 'package:drift/drift.dart';
import '../database/database.dart';
import 'data_maintenance.dart';

class RelationshipService {
  RelationshipService(this.db);
  final AppDatabase db;

  Stream<List<DirectRelationship>> watch() {
    final r = db.directRelationships;
    return (db.select(r).join([
            innerJoin(db.alters, db.alters.alterId.equalsExp(r.fromAlterId)),
          ])
          ..where(r.systemId.equals(1))
          ..orderBy([
            OrderingTerm.desc(r.createdAt),
            OrderingTerm.desc(r.relationshipId),
          ]))
        .watch()
        .map((rows) => rows.map((row) => row.readTable(r)).toList());
  }

  void _available() {
    final state = DataMaintenance.instance;
    if (state.working || state.needsRecovery || state.notice != null) {
      throw const FormatException('Please finish the data operation first.');
    }
  }

  Future<void> save({
    DirectRelationship? expected,
    required int fromId,
    required int toId,
    required String label,
    required bool mutual,
    String? notes,
  }) async {
    _available();
    label = label.trim();
    if (fromId == toId || label.isEmpty) {
      throw const FormatException(
        'Choose two different members and enter a relationship label.',
      );
    }
    await db.transaction(() async {
      _available();
      if (expected != null) {
        final current =
            await (db.select(db.directRelationships)..where(
                  (r) => r.relationshipId.equals(expected.relationshipId),
                ))
                .getSingleOrNull();
        if (current != expected) {
          throw const FormatException(
            'This relationship changed. Close and reopen the editor.',
          );
        }
      }
      final members =
          await (db.select(db.alters)..where(
                (a) => a.alterId.isIn([fromId, toId]) & a.systemId.equals(1),
              ))
              .get();
      if (members.length != 2) {
        throw const FormatException('Choose two members from this system.');
      }
      final all = await (db.select(
        db.directRelationships,
      )..where((r) => r.systemId.equals(1))).get();
      final duplicate = all.any(
        (r) =>
            r.relationshipId != expected?.relationshipId &&
            r.label.toLowerCase() == label.toLowerCase() &&
            r.mutual == mutual &&
            ((r.fromAlterId == fromId && r.toAlterId == toId) ||
                (mutual && r.fromAlterId == toId && r.toAlterId == fromId)),
      );
      if (duplicate) {
        throw const FormatException('This relationship already exists.');
      }
      final values = DirectRelationshipsCompanion(
        systemId: const Value(1),
        fromAlterId: Value(fromId),
        toAlterId: Value(toId),
        label: Value(label),
        mutual: Value(mutual),
        notes: Value(
          notes == null || notes.trim().isEmpty ? null : notes.trim(),
        ),
      );
      if (expected == null) {
        await db.into(db.directRelationships).insert(values);
      } else {
        await (db.update(db.directRelationships)
              ..where((r) => r.relationshipId.equals(expected.relationshipId)))
            .write(values);
      }
    });
  }

  Future<void> delete(DirectRelationship expected) async {
    _available();
    await db.transaction(() async {
      _available();
      final current =
          await (db.select(
                db.directRelationships,
              )..where((r) => r.relationshipId.equals(expected.relationshipId)))
              .getSingleOrNull();
      if (current != expected) {
        throw const FormatException(
          'This relationship changed. Reopen it before deleting.',
        );
      }
      await (db.delete(
        db.directRelationships,
      )..where((r) => r.relationshipId.equals(expected.relationshipId))).go();
    });
  }
}
