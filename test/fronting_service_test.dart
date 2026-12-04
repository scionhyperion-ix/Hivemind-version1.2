import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/services/data_maintenance.dart';
import 'package:multiplicity/services/fronting_service.dart';

void main() {
  late AppDatabase db;
  late FrontingService service;
  final now = DateTime.utc(2026, 9, 9, 12);
  setUp(() async {
    DataMaintenance.instance.working = false;
    DataMaintenance.instance.needsRecovery = false;
    DataMaintenance.instance.notice = null;
    db = AppDatabase.forTesting(NativeDatabase.memory());
    service = FrontingService(db, clock: () => now);
    await db.customStatement(
      "INSERT INTO alters (alter_id, system_id, name) VALUES (1, 1, 'Alex'), (2, 1, 'Robin'), (3, 1, 'Sam')",
    );
    for (final id in [1, 2]) {
      await db
          .into(db.frontEntries)
          .insert(
            FrontEntriesCompanion.insert(
              systemId: 1,
              alterId: id,
              startTime: now.subtract(Duration(hours: id)),
              isMainFronter: Value(id == 1),
              status: Value('status $id'),
              notes: Value('notes $id'),
              mood: Value(id),
              energy: Value(5 - id),
            ),
          );
    }
  });
  tearDown(() async {
    await db.close();
  });

  Future<void> edit(
    FrontEntry entry, {
    int? member,
    DateTime? start,
    bool? main,
  }) => service.edit(
    expected: entry,
    alterId: member ?? entry.alterId,
    startTime: start ?? entry.startTime,
    isMainFronter: main ?? entry.isMainFronter,
    status: 'co-conscious',
    notes: 'Updated notes',
    mood: null,
    energy: 4,
  );

  test(
    'per-member labels update retained fronts without restarting timers',
    () async {
      final before = await service.active(1);
      await service.setFront(
        systemId: 1,
        expected: before,
        selectedIds: {1, 2, 3},
        mainFronterId: 1,
        status: 'co-front; resting',
        memberStatuses: {1: 'main front; calm; Calm', 2: ''},
      );
      final after = await service.active(1);
      expect(
        after.firstWhere((f) => f.alterId == 1).status,
        'main front; calm',
      );
      expect(after.firstWhere((f) => f.alterId == 2).status, equals(null));
      expect(
        after.firstWhere((f) => f.alterId == 3).status,
        'co-front; resting',
      );
      for (final original in before) {
        expect(
          after.firstWhere((f) => f.alterId == original.alterId).startTime,
          original.startTime,
        );
      }
    },
  );

  test(
    'backdated additions preserve retained fronts and end removed fronts now',
    () async {
      final before = await service.active(1);
      final start = now.subtract(const Duration(minutes: 30));
      await service.setFront(
        systemId: 1,
        expected: before,
        selectedIds: {1, 3},
        mainFronterId: 1,
        startTime: start,
      );
      final after = await service.active(1);
      expect(
        after.firstWhere((e) => e.alterId == 1).startTime,
        before.firstWhere((e) => e.alterId == 1).startTime,
      );
      expect(after.firstWhere((e) => e.alterId == 3).startTime.toUtc(), start);
      final ended = await (db.select(
        db.frontEntries,
      )..where((f) => f.alterId.equals(2))).getSingle();
      expect(ended.endTime?.toUtc(), now);
    },
  );

  test('invalid new start times do not change existing fronts', () async {
    final before = await service.active(1);
    await db
        .into(db.frontEntries)
        .insert(
          FrontEntriesCompanion.insert(
            systemId: 1,
            alterId: 3,
            startTime: now.subtract(const Duration(hours: 3)),
            endTime: Value(now.subtract(const Duration(hours: 1))),
          ),
        );
    for (final start in [
      now.add(const Duration(minutes: 1)),
      now.subtract(const Duration(hours: 2)),
    ]) {
      await expectLater(
        service.setFront(
          systemId: 1,
          expected: before,
          selectedIds: {1, 3},
          mainFronterId: 1,
          startTime: start,
        ),
        throwsFormatException,
      );
      expect(await service.active(1), before);
    }
    await service.setFront(
      systemId: 1,
      expected: before,
      selectedIds: {1, 3},
      mainFronterId: 1,
      startTime: now.subtract(const Duration(hours: 1)),
    );
    expect((await service.active(1)).map((e) => e.alterId), contains(3));
  });

  test(
    'editing details and moving main marker preserve record IDs and timers',
    () async {
      final before = await service.active(1);
      await edit(before[1], main: true);
      final after = await service.active(1);
      expect(after.map((e) => e.entryId), before.map((e) => e.entryId));
      expect(after.map((e) => e.startTime), before.map((e) => e.startTime));
      expect(after[0], before[0].copyWith(isMainFronter: false));
      expect(after[1].isMainFronter, true);
      expect(after[1].status, 'co-conscious');
      expect(after[1].notes, 'Updated notes');
      expect(after[1].mood, null);
      expect(after[1].energy, 4);
      expect((await db.select(db.frontEntries).get()).length, 2);
    },
  );

  test(
    'correcting a member and backdating retains the same open session',
    () async {
      final entry = (await service.active(1)).first;
      final start = now.subtract(const Duration(hours: 3));
      await edit(entry, member: 3, start: start);
      final saved = (await service.active(1)).first;
      expect(saved.entryId, entry.entryId);
      expect(saved.alterId, 3);
      expect(saved.startTime.toUtc(), start);
      expect(saved.endTime, null);
    },
  );

  test(
    'retained fronters keep all details when another leaves or joins',
    () async {
      final before = await service.active(1);
      await service.setFront(
        systemId: 1,
        expected: before,
        selectedIds: {2, 3},
        mainFronterId: 2,
        status: 'New status',
        notes: 'New notes',
        mood: 5,
        energy: 5,
      );
      final rows = await db.select(db.frontEntries).get();
      expect(rows.length, 3);
      expect(rows[0].endTime!.toUtc(), now);
      expect(rows[0].startTime, before[0].startTime);
      expect(rows[1], before[1].copyWith(isMainFronter: true));
      expect(rows[2].startTime.toUtc(), now);
      expect(rows[2].status, 'New status');
      final current = await service.active(1);
      await service.setFront(
        systemId: 1,
        expected: current,
        selectedIds: {2, 3},
        mainFronterId: 2,
      );
      expect(await db.select(db.frontEntries).get(), rows);
    },
  );

  test(
    'deselecting everybody ends existing records without creating any',
    () async {
      final before = await service.active(1);
      await service.setFront(
        systemId: 1,
        expected: before,
        selectedIds: {},
        mainFronterId: null,
      );
      expect(await service.active(1), isEmpty);
      final rows = await db.select(db.frontEntries).get();
      expect(rows.length, 2);
      expect(rows.every((e) => e.endTime!.toUtc() == now), true);
    },
  );

  test(
    'future starts and collisions with active or historical fronts are rejected',
    () async {
      final entry = (await service.active(1)).first;
      await expectLater(
        edit(entry, start: now.add(const Duration(minutes: 1))),
        throwsFormatException,
      );
      await expectLater(edit(entry, member: 2), throwsFormatException);
      await db
          .into(db.frontEntries)
          .insert(
            FrontEntriesCompanion.insert(
              systemId: 1,
              alterId: 1,
              startTime: now.subtract(const Duration(hours: 4)),
              endTime: Value(now.subtract(const Duration(hours: 2))),
            ),
          );
      await expectLater(
        edit(entry, start: now.subtract(const Duration(hours: 3))),
        throwsFormatException,
      );
      expect((await service.active(1)).first, entry);
      await edit(entry, start: now.subtract(const Duration(hours: 2)));
      expect(
        (await service.active(1)).first.startTime.toUtc(),
        now.subtract(const Duration(hours: 2)),
      );
    },
  );

  test(
    'stale editors cannot overwrite newer changes or resurrect ended fronts',
    () async {
      final before = await service.active(1);
      await edit(before.first);
      await expectLater(edit(before.first), throwsFormatException);
      await expectLater(
        service.setFront(
          systemId: 1,
          expected: before,
          selectedIds: {3},
          mainFronterId: 3,
        ),
        throwsFormatException,
      );
      final current = await service.active(1);
      await service.setFront(
        systemId: 1,
        expected: current,
        selectedIds: {},
        mainFronterId: null,
      );
      await expectLater(edit(current.first), throwsFormatException);
      expect(await service.active(1), isEmpty);
    },
  );

  test(
    'invalid members and invalid main selections cannot partially mutate data',
    () async {
      final before = await service.active(1);
      await expectLater(
        service.setFront(
          systemId: 1,
          expected: before,
          selectedIds: {3, 999},
          mainFronterId: 3,
        ),
        throwsFormatException,
      );
      await expectLater(
        service.setFront(
          systemId: 1,
          expected: before,
          selectedIds: {3},
          mainFronterId: 2,
        ),
        throwsFormatException,
      );
      await expectLater(edit(before.first, member: 999), throwsFormatException);
      expect(await service.active(1), before);
    },
  );

  test(
    'database failure rolls back demotion of the other main fronter',
    () async {
      final before = await service.active(1);
      await db.customStatement(
        "CREATE TRIGGER reject_edit BEFORE UPDATE OF notes ON front_entries BEGIN SELECT RAISE(ABORT, 'Injected failure'); END",
      );
      await expectLater(edit(before[1], main: true), throwsA(anything));
      expect(await service.active(1), before);
    },
  );

  test(
    'maintenance blocks writes and unchanged archived fronters can be retained',
    () async {
      final before = await service.active(1);
      DataMaintenance.instance.working = true;
      await expectLater(edit(before.first), throwsFormatException);
      DataMaintenance.instance.working = false;
      await db.customStatement(
        'UPDATE alters SET is_archived = 1 WHERE alter_id = 1',
      );
      await service.setFront(
        systemId: 1,
        expected: before,
        selectedIds: {1, 2},
        mainFronterId: 1,
      );
      expect(await service.active(1), before);
      await db.customStatement(
        'UPDATE alters SET is_archived = 1 WHERE alter_id = 3',
      );
      await expectLater(edit(before.first, member: 3), throwsFormatException);
    },
  );
}
