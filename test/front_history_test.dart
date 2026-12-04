import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplicity/database/database.dart';
import 'package:multiplicity/services/fronting_service.dart';

void main() {
  late AppDatabase db;
  late FrontingService service;
  final now = DateTime.utc(2026, 9, 10);
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    service = FrontingService(db, clock: () => now);
    await db.customStatement(
      "INSERT INTO alters (alter_id, system_id, name) VALUES (1, 1, 'Alex'), (2, 1, 'Robin')",
    );
    for (var i = 0; i < 65; i++) {
      await db
          .into(db.frontEntries)
          .insert(
            FrontEntriesCompanion.insert(
              systemId: 1,
              alterId: i.isEven ? 1 : 2,
              startTime: now.subtract(Duration(hours: i + 2)),
              endTime: Value(now.subtract(Duration(hours: i + 1))),
              notes: const Value('Keep these notes'),
            ),
          );
    }
  });
  tearDown(() => db.close());

  test('history reaches beyond fifty and filters members', () async {
    expect(await service.history(systemId: 1).first, hasLength(51));
    final all = await service.history(systemId: 1, limit: 100).first;
    expect(all, hasLength(65));
    final member = await service
        .history(systemId: 1, memberId: 2, limit: 100)
        .first;
    expect(member, hasLength(32));
    expect(member.every((e) => e.alterId == 2), isTrue);
    expect(all.first.startTime.isAfter(all.last.startTime), isTrue);
  });

  test(
    'date range includes overlapping sessions and excludes boundary touches',
    () async {
      final rows = await service
          .history(
            systemId: 1,
            from: now.subtract(const Duration(hours: 4)),
            until: now.subtract(const Duration(hours: 2)),
            limit: 100,
          )
          .first;
      expect(rows, hasLength(2));
      final crossing = await service
          .history(
            systemId: 1,
            from: now.subtract(const Duration(minutes: 210)),
            until: now.subtract(const Duration(minutes: 150)),
          )
          .first;
      expect(crossing, hasLength(2));
    },
  );

  test('time correction preserves details and rejects stale edits', () async {
    final entry = (await service.history(systemId: 1).first).first;
    await service.editHistoryTime(
      expected: entry,
      start: entry.startTime.add(const Duration(minutes: 10)),
      end: entry.endTime!,
    );
    final changed = (await service.history(systemId: 1).first).first;
    expect(changed.entryId, entry.entryId);
    expect(changed.notes, entry.notes);
    await expectLater(
      service.editHistoryTime(
        expected: entry,
        start: entry.startTime,
        end: entry.endTime!,
      ),
      throwsFormatException,
    );
  });

  test('rejects reversed, future and overlapping corrections', () async {
    final entry = (await service.history(systemId: 1).first).first;
    await expectLater(
      service.editHistoryTime(
        expected: entry,
        start: entry.endTime!,
        end: entry.startTime,
      ),
      throwsFormatException,
    );
    await expectLater(
      service.editHistoryTime(
        expected: entry,
        start: entry.startTime,
        end: now.add(const Duration(minutes: 1)),
      ),
      throwsFormatException,
    );
    await expectLater(
      service.editHistoryTime(
        expected: entry,
        start: entry.startTime.subtract(const Duration(hours: 3)),
        end: entry.endTime!,
      ),
      throwsFormatException,
    );
    expect((await service.history(systemId: 1).first).first, entry);
  });
}
