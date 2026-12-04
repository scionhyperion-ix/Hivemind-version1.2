import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplicity/database/database.dart';

void main() {
  late AppDatabase db;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement(
      "INSERT INTO alters (system_id, name) VALUES (1, 'Alex')",
    );
    await db.customStatement(
      "INSERT INTO front_entries (system_id, alter_id, start_time, status, mood, energy) VALUES (1, 1, 1000, 'Resting', 2, 3)",
    );
  });
  tearDown(() => db.close());

  test(
    'records initial details and timestamped changes including cleared values',
    () async {
      final initial = (await db.select(db.frontChanges).get()).single;
      expect(initial.initial, isTrue);
      expect(initial.status, 'Resting');
      expect(initial.recordedAt.year, DateTime.now().year);
      await db.customStatement(
        "UPDATE front_entries SET status = 'Co-front', mood = 4, energy = NULL",
      );
      final rows = await db.select(db.frontChanges).get();
      expect(rows, hasLength(2));
      final change = rows.last;
      expect(change.initial, isFalse);
      expect(change.previousStatus, 'Resting');
      expect(change.status, 'Co-front');
      expect(change.previousMood, 2);
      expect(change.mood, 4);
      expect(change.previousEnergy, 3);
      expect(change.energy, isNull);
      expect(rows.first, initial);
    },
  );
  test(
    'unchanged saves and edits to other details do not add log entries',
    () async {
      await db.customStatement(
        "UPDATE front_entries SET status = 'Resting', mood = 2, energy = 3, notes = 'A note', start_time = 900, end_time = 1200",
      );
      expect(await db.select(db.frontChanges).get(), hasLength(1));
    },
  );
  test('logging rolls back with a failed update', () async {
    await expectLater(
      db.transaction(() async {
        await db.customStatement('UPDATE front_entries SET mood = 5');
        throw StateError('abort');
      }),
      throwsStateError,
    );
    expect(await db.select(db.frontChanges).get(), hasLength(1));
    expect((await db.select(db.frontEntries).get()).single.mood, 2);
  });
  test('deleting a session deletes its change history', () async {
    await db.delete(db.frontEntries).go();
    expect(await db.select(db.frontChanges).get(), isEmpty);
  });
  test(
    'older sessions retain their previous value without a fabricated initial record',
    () async {
      await db.delete(db.frontChanges).go();
      await db.customStatement("UPDATE front_entries SET mood = 1");
      final row = (await db.select(db.frontChanges).get()).single;
      expect(row.initial, isFalse);
      expect(row.previousMood, 2);
      expect(row.mood, 1);
    },
  );
}
