import 'status_labels.dart';
import 'package:drift/drift.dart';
import '../database/database.dart';
import 'data_maintenance.dart';

class FrontingService {
  FrontingService(this.db, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;
  final AppDatabase db;
  final DateTime Function() clock;

  Future<List<FrontEntry>> active(int systemId) =>
      (db.select(db.frontEntries)
            ..where((f) => f.systemId.equals(systemId) & f.endTime.isNull())
            ..orderBy([(f) => OrderingTerm.asc(f.entryId)]))
          .get();

  Stream<List<FrontEntry>> history({
    required int systemId,
    int? memberId,
    DateTime? from,
    DateTime? until,
    int limit = 51,
  }) {
    return (db.select(db.frontEntries)
          ..where(
            (f) =>
                f.systemId.equals(systemId) &
                f.endTime.isNotNull() &
                (memberId == null
                    ? const Constant(true)
                    : f.alterId.equals(memberId)) &
                (from == null
                    ? const Constant(true)
                    : f.endTime.isBiggerThanValue(from.toUtc())) &
                (until == null
                    ? const Constant(true)
                    : f.startTime.isSmallerThanValue(until.toUtc())),
          )
          ..orderBy([
            (f) => OrderingTerm.desc(f.startTime),
            (f) => OrderingTerm.desc(f.entryId),
          ])
          ..limit(limit))
        .watch();
  }

  Future<void> editHistoryTime({
    required FrontEntry expected,
    required DateTime start,
    required DateTime end,
  }) async {
    _available();
    start = start.toUtc();
    end = end.toUtc();
    if (!start.isBefore(end) || end.isAfter(clock().toUtc())) {
      throw const FormatException(
        'The end must be after the start and cannot be in the future.',
      );
    }
    await db.transaction(() async {
      _available();
      final current = await (db.select(
        db.frontEntries,
      )..where((f) => f.entryId.equals(expected.entryId))).getSingleOrNull();
      if (current == null || current.endTime == null || current != expected) {
        throw const FormatException(
          'This entry changed. Please reopen it before editing.',
        );
      }
      if (start != current.startTime || end != current.endTime) {
        final overlaps =
            await (db.select(db.frontEntries)..where(
                  (f) =>
                      f.systemId.equals(current.systemId) &
                      f.alterId.equals(current.alterId) &
                      f.entryId.equals(current.entryId).not() &
                      f.startTime.isSmallerThanValue(end) &
                      (f.endTime.isNull() | f.endTime.isBiggerThanValue(start)),
                ))
                .get();
        if (overlaps.isNotEmpty) {
          throw const FormatException(
            'This would overlap another front for the same member.',
          );
        }
      }
      await (db.update(
        db.frontEntries,
      )..where((f) => f.entryId.equals(current.entryId))).write(
        FrontEntriesCompanion(startTime: Value(start), endTime: Value(end)),
      );
    });
  }

  Future<void> savePast({
    FrontEntry? expected,
    required int systemId,
    required int alterId,
    required DateTime startTime,
    required DateTime endTime,
    required bool isMainFronter,
    String? status,
    String? notes,
    int? mood,
    int? energy,
  }) async {
    _available();
    _ratings(mood, energy);
    final start = startTime.toUtc();
    final end = endTime.toUtc();
    if (!start.isBefore(end) || end.isAfter(clock().toUtc())) {
      throw const FormatException(
        'The end must be after the start and cannot be in the future.',
      );
    }
    await db.transaction(() async {
      _available();
      await _member(alterId, systemId, allowArchived: true);
      if (expected != null) {
        final current = await (db.select(
          db.frontEntries,
        )..where((f) => f.entryId.equals(expected.entryId))).getSingleOrNull();
        if (current != expected ||
            current?.endTime == null ||
            expected.systemId != systemId) {
          throw const FormatException(
            'This entry changed. Close and reopen the editor.',
          );
        }
      }
      if (expected == null ||
          expected.startTime != start ||
          expected.endTime != end ||
          expected.alterId != alterId) {
        final conflicts =
            await (db.select(db.frontEntries)..where(
                  (f) =>
                      f.systemId.equals(systemId) &
                      f.alterId.equals(alterId) &
                      (expected == null
                          ? const Constant(true)
                          : f.entryId.equals(expected.entryId).not()) &
                      f.startTime.isSmallerThanValue(end) &
                      (f.endTime.isNull() | f.endTime.isBiggerThanValue(start)),
                ))
                .get();
        if (conflicts.isNotEmpty) {
          throw const FormatException(
            'This overlaps another front for the same member. Correct its times or choose another member.',
          );
        }
      }
      final values = FrontEntriesCompanion(
        systemId: Value(systemId),
        alterId: Value(alterId),
        startTime: Value(start),
        endTime: Value(end),
        isMainFronter: Value(isMainFronter),
        status: Value(
          status == null || status.trim().isEmpty ? null : status.trim(),
        ),
        notes: Value(
          notes == null || notes.trim().isEmpty ? null : notes.trim(),
        ),
        mood: Value(mood),
        energy: Value(energy),
      );
      if (expected == null) {
        await db.into(db.frontEntries).insert(values);
      } else {
        await (db.update(
          db.frontEntries,
        )..where((f) => f.entryId.equals(expected.entryId))).write(values);
      }
    });
  }

  void _available() {
    final state = DataMaintenance.instance;
    if (state.working || state.needsRecovery || state.notice != null) {
      throw const FormatException('Please finish the data operation first.');
    }
  }

  void _ratings(int? mood, int? energy) {
    if ([mood, energy].any((v) => v != null && (v < 1 || v > 5))) {
      throw const FormatException('Mood and energy must be between 1 and 5.');
    }
  }

  Future<void> _member(
    int id,
    int systemId, {
    bool allowArchived = false,
  }) async {
    final member = await (db.select(
      db.alters,
    )..where((a) => a.alterId.equals(id))).getSingleOrNull();
    if (member == null ||
        member.systemId != systemId ||
        (member.isArchived && !allowArchived)) {
      throw const FormatException(
        'Choose an available member from this system.',
      );
    }
  }

  Future<void> edit({
    required FrontEntry expected,
    required int alterId,
    required DateTime startTime,
    required bool isMainFronter,
    required String? status,
    required String? notes,
    required int? mood,
    required int? energy,
  }) async {
    _available();
    _ratings(mood, energy);
    final start = startTime.toUtc();
    if (start.isAfter(clock().toUtc())) {
      throw const FormatException('The start time cannot be in the future.');
    }
    await db.transaction(() async {
      _available();
      final current = await (db.select(
        db.frontEntries,
      )..where((f) => f.entryId.equals(expected.entryId))).getSingleOrNull();
      if (current == null || current.endTime != null || current != expected) {
        throw const FormatException(
          'This front changed or ended while you were editing. Close and reopen the editor.',
        );
      }
      await _member(
        alterId,
        current.systemId,
        allowArchived: alterId == current.alterId,
      );
      if (alterId != current.alterId || start != current.startTime) {
        final overlaps =
            await (db.select(db.frontEntries)..where(
                  (f) =>
                      f.systemId.equals(current.systemId) &
                      f.alterId.equals(alterId) &
                      f.entryId.equals(current.entryId).not() &
                      (f.endTime.isNull() | f.endTime.isBiggerThanValue(start)),
                ))
                .get();
        if (overlaps.isNotEmpty) {
          throw const FormatException(
            'This would overlap another front for the same member. Choose a different start time or member.',
          );
        }
      }
      if (isMainFronter) {
        await (db.update(db.frontEntries)..where(
              (f) => f.systemId.equals(current.systemId) & f.endTime.isNull(),
            ))
            .write(const FrontEntriesCompanion(isMainFronter: Value(false)));
      }
      await (db.update(
        db.frontEntries,
      )..where((f) => f.entryId.equals(current.entryId))).write(
        FrontEntriesCompanion(
          alterId: Value(alterId),
          startTime: Value(start),
          isMainFronter: Value(isMainFronter),
          status: Value(StatusLabels.normalize(status)),
          notes: Value(_text(notes)),
          mood: Value(mood),
          energy: Value(energy),
        ),
      );
    });
  }

  Future<void> setFront({
    required int systemId,
    required List<FrontEntry> expected,
    required Set<int> selectedIds,
    required int? mainFronterId,
    DateTime? startTime,
    String? status,
    Map<int, String> memberStatuses = const {},
    String? notes,
    int? mood,
    int? energy,
  }) async {
    _available();
    _ratings(mood, energy);
    if (memberStatuses.keys.any((id) => !selectedIds.contains(id)))
      throw const FormatException(
        'Status choices must belong to selected members.',
      );
    final labels = {
      for (final entry in memberStatuses.entries)
        entry.key: StatusLabels.normalize(entry.value),
    };
    final defaultStatus = StatusLabels.normalize(status);
    if (mainFronterId != null && !selectedIds.contains(mainFronterId)) {
      throw const FormatException('The main fronter must be selected.');
    }
    await db.transaction(() async {
      _available();
      final current = await active(systemId);
      final before = {for (final entry in expected) entry.entryId: entry};
      if (before.length != expected.length ||
          current.length != before.length ||
          current.any((entry) => before[entry.entryId] != entry)) {
        throw const FormatException(
          'The current front changed. Close and reopen Switch Front before saving.',
        );
      }
      final byMember = {for (final entry in current) entry.alterId: entry};
      if (byMember.length != current.length) {
        throw const FormatException(
          'A member has duplicate active fronts. End the extra front first.',
        );
      }
      for (final id in selectedIds) {
        await _member(id, systemId, allowArchived: byMember.containsKey(id));
      }
      final now = clock().toUtc();
      if (current.any((entry) => entry.startTime.isAfter(now))) {
        throw const FormatException(
          'An active front starts in the future. Correct its start time first.',
        );
      }
      final start = startTime?.toUtc() ?? now;
      if (start.isAfter(now)) {
        throw const FormatException('The start time cannot be in the future.');
      }
      final newIds = selectedIds.difference(byMember.keys.toSet());
      for (final id in newIds) {
        final overlap =
            await (db.select(db.frontEntries)..where(
                  (f) =>
                      f.systemId.equals(systemId) &
                      f.alterId.equals(id) &
                      (f.endTime.isNull() | f.endTime.isBiggerThanValue(start)),
                ))
                .get();
        if (overlap.isNotEmpty) {
          throw const FormatException(
            'The start time overlaps another session for a selected member.',
          );
        }
      }
      for (final entry in current) {
        await (db.update(
          db.frontEntries,
        )..where((f) => f.entryId.equals(entry.entryId))).write(
          selectedIds.contains(entry.alterId)
              ? FrontEntriesCompanion(
                  isMainFronter: Value(entry.alterId == mainFronterId),
                  status: labels.containsKey(entry.alterId)
                      ? Value(labels[entry.alterId])
                      : const Value.absent(),
                )
              : FrontEntriesCompanion(endTime: Value(now)),
        );
      }
      for (final id in selectedIds.difference(byMember.keys.toSet())) {
        await db
            .into(db.frontEntries)
            .insert(
              FrontEntriesCompanion.insert(
                systemId: systemId,
                alterId: id,
                startTime: start,
                isMainFronter: Value(id == mainFronterId),
                status: Value(
                  labels.containsKey(id) ? labels[id] : defaultStatus,
                ),
                notes: Value(_text(notes)),
                mood: Value(mood),
                energy: Value(energy),
              ),
            );
      }
    });
  }

  String? _text(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
