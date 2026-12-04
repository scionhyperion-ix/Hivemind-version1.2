import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/services/fronting_service.dart';
import 'package:multiplicity/services/relationship_service.dart';
import 'package:multiplicity/services/data_maintenance.dart';

void main() {
  late AppDatabase db;
  late RelationshipService relationships;
  late FrontingService fronts;
  final now = DateTime.utc(2026, 9, 10, 12);
  setUp(() async {
    DataMaintenance.instance.working = false;
    DataMaintenance.instance.needsRecovery = false;
    DataMaintenance.instance.notice = null;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    relationships = RelationshipService(db);
    fronts = FrontingService(db, clock: () => now);
    await db.customStatement(
      "INSERT INTO alters (alter_id, system_id, name, is_archived) VALUES (1, 1, 'Alex', 0), (2, 1, 'Robin', 1)",
    );
  });
  tearDown(() => db.close());

  Future<void> past({
    int member = 1,
    int start = 3,
    int end = 2,
    FrontEntry? expected,
  }) => fronts.savePast(
    expected: expected,
    systemId: 1,
    alterId: member,
    startTime: now.subtract(Duration(hours: start)),
    endTime: now.subtract(Duration(hours: end)),
    isMainFronter: true,
    notes: 'A past note',
    mood: 3,
  );

  test(
    'past sessions preserve active fronts and allow archived members',
    () async {
      await db.customStatement(
        "INSERT INTO front_entries (system_id, alter_id, start_time, is_main_fronter) VALUES (1, 1, ${now.subtract(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000}, 1)",
      );
      final active = await fronts.active(1);
      await past();
      await past(member: 2);
      expect(await fronts.active(1), active);
      expect(await fronts.history(systemId: 1).first, hasLength(2));
    },
  );
  test(
    'past sessions reject duplicate overlap and invalid time but allow adjacency',
    () async {
      await past();
      await expectLater(past(), throwsFormatException);
      await expectLater(past(start: 1, end: 2), throwsFormatException);
      await expectLater(past(start: 1, end: -1), throwsFormatException);
      await past(start: 2, end: 1);
      expect(await fronts.history(systemId: 1).first, hasLength(2));
    },
  );
  test('past edits preserve identity and reject stale changes', () async {
    await past();
    final entry = (await fronts.history(systemId: 1).first).single;
    await past(member: 2, expected: entry);
    final edited = (await fronts.history(systemId: 1).first).single;
    expect(edited.entryId, entry.entryId);
    expect(edited.alterId, 2);
    await expectLater(past(expected: entry), throwsFormatException);
  });
  test(
    'mutual duplicates are symmetric and one-way relationships preserve direction',
    () async {
      await relationships.save(
        fromId: 1,
        toId: 2,
        label: 'friend',
        mutual: true,
      );
      await expectLater(
        relationships.save(fromId: 2, toId: 1, label: ' FRIEND ', mutual: true),
        throwsFormatException,
      );
      await relationships.save(
        fromId: 1,
        toId: 2,
        label: 'protects',
        mutual: false,
      );
      await relationships.save(
        fromId: 2,
        toId: 1,
        label: 'protects',
        mutual: false,
      );
      expect(await db.select(db.directRelationships).get(), hasLength(3));
    },
  );
  test('invalid relationships and stale edits cannot alter data', () async {
    await expectLater(
      relationships.save(fromId: 1, toId: 1, label: 'friend', mutual: true),
      throwsFormatException,
    );
    await expectLater(
      relationships.save(fromId: 1, toId: 999, label: 'friend', mutual: true),
      throwsFormatException,
    );
    await expectLater(
      relationships.save(fromId: 1, toId: 2, label: ' ', mutual: true),
      throwsFormatException,
    );
    await relationships.save(fromId: 1, toId: 2, label: 'friend', mutual: true);
    final entry = (await db.select(db.directRelationships).get()).single;
    await relationships.save(
      expected: entry,
      fromId: 1,
      toId: 2,
      label: 'sibling',
      mutual: true,
    );
    await expectLater(relationships.delete(entry), throwsFormatException);
    expect(
      (await db.select(db.directRelationships).get()).single.label,
      'sibling',
    );
  });
  test('member deletion removes its direct relationships', () async {
    await relationships.save(fromId: 1, toId: 2, label: 'friend', mutual: true);
    await (db.delete(db.alters)..where((a) => a.alterId.equals(2))).go();
    expect(await db.select(db.directRelationships).get(), isEmpty);
  });
  test('maintenance blocks relationship and past-session writes', () async {
    DataMaintenance.instance.working = true;
    await expectLater(past(), throwsFormatException);
    await expectLater(
      relationships.save(fromId: 1, toId: 2, label: 'friend', mutual: true),
      throwsFormatException,
    );
    DataMaintenance.instance.working = false;
    expect(await db.select(db.frontEntries).get(), isEmpty);
    expect(await db.select(db.directRelationships).get(), isEmpty);
  });
}
