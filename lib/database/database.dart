import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

// SYSTEM
class SystemTable extends Table {
  TextColumn get status => text().nullable()();
  IntColumn get systemId => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// SUBSYSTEMS
class Subsystems extends Table {
  IntColumn get subsystemId => integer().autoIncrement()();
  IntColumn get systemId => integer().references(SystemTable, #systemId)();
  IntColumn get parentSubsystemId =>
      integer().nullable().references(Subsystems, #subsystemId)();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get colour => text().nullable()();
  TextColumn get profileText => text().nullable()();
  TextColumn get avatarPath => text().nullable()();
  TextColumn get bannerPath => text().nullable()();
  BoolColumn get showOnMap => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// ALTERS
class Alters extends Table {
  IntColumn get alterId => integer().autoIncrement()();
  IntColumn get systemId => integer().references(SystemTable, #systemId)();
  IntColumn get subsystemId =>
      integer().nullable().references(Subsystems, #subsystemId)();
  TextColumn get name => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get pronouns => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get avatarPath => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get bannerPath => text().nullable()();
  TextColumn get bannerUrl => text().nullable()();
  TextColumn get colour => text().nullable()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// TAGS
class Tags extends Table {
  IntColumn get tagId => integer().autoIncrement()();
  IntColumn get systemId => integer().references(SystemTable, #systemId)();
  TextColumn get name => text()();
  TextColumn get colour => text().nullable()();
}

// ALTER_TAGS
class AlterTags extends Table {
  IntColumn get alterId => integer().references(Alters, #alterId)();
  IntColumn get tagId => integer().references(Tags, #tagId)();

  @override
  Set<Column> get primaryKey => {alterId, tagId};
}

// ALTER_SUBSYSTEMS
class AlterSubsystems extends Table {
  IntColumn get alterId => integer().references(Alters, #alterId)();
  IntColumn get subsystemId => integer().references(Subsystems, #subsystemId)();

  @override
  Set<Column> get primaryKey => {alterId, subsystemId};
}

// FRONT_ENTRIES
class FrontEntries extends Table {
  IntColumn get entryId => integer().autoIncrement()();
  IntColumn get systemId => integer().references(SystemTable, #systemId)();
  IntColumn get alterId => integer().references(Alters, #alterId)();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime().nullable()();
  BoolColumn get isMainFronter =>
      boolean().withDefault(const Constant(false))();
  TextColumn get status => text().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get mood => integer().nullable()();
  IntColumn get energy => integer().nullable()();
}

class FrontChanges extends Table {
  IntColumn get changeId => integer().autoIncrement()();
  IntColumn get entryId => integer().references(FrontEntries, #entryId)();
  DateTimeColumn get recordedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get initial => boolean().withDefault(const Constant(false))();
  TextColumn get previousStatus => text().nullable()();
  IntColumn get previousMood => integer().nullable()();
  IntColumn get previousEnergy => integer().nullable()();
  TextColumn get status => text().nullable()();
  IntColumn get mood => integer().nullable()();
  IntColumn get energy => integer().nullable()();
}

// JOURNAL_ENTRIES
class JournalEntries extends Table {
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  IntColumn get journalId => integer().autoIncrement()();
  IntColumn get systemId => integer().references(SystemTable, #systemId)();
  IntColumn get alterId => integer().nullable().references(Alters, #alterId)();
  TextColumn get title => text().nullable()();
  BlobColumn get content => blob()();
  BlobColumn get contentIv => blob().nullable()();
  BoolColumn get isPrivate => boolean().withDefault(const Constant(false))();
  BoolColumn get isSystemJournal =>
      boolean().withDefault(const Constant(true))();
  TextColumn get contentWarning => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// CUSTOM_FIELDS
class CustomFields extends Table {
  IntColumn get fieldId => integer().autoIncrement()();
  IntColumn get alterId => integer()();
  TextColumn get fieldName => text()();
  TextColumn get fieldValue => text().nullable()();
  TextColumn get fieldType => text().withDefault(const Constant('text'))();
  BoolColumn get isPrivate => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

// JOURNAL_TAGS
class JournalTags extends Table {
  IntColumn get journalId => integer().references(JournalEntries, #journalId)();
  IntColumn get tagId => integer().references(Tags, #tagId)();

  @override
  Set<Column> get primaryKey => {journalId, tagId};
}

// ALTER_RELATIONSHIPS
class RelationshipGroups extends Table {
  IntColumn get relationshipGroupId => integer().autoIncrement()();
  IntColumn get systemId => integer().withDefault(const Constant(1))();
  TextColumn get name => text()();
  TextColumn get label => text().nullable()();
  TextColumn get colour => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get avatarPath => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get bannerPath => text().nullable()();
  TextColumn get bannerUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

class DirectRelationships extends Table {
  IntColumn get relationshipId => integer().autoIncrement()();
  IntColumn get systemId => integer().references(SystemTable, #systemId)();
  @ReferenceName('outgoingRelationships')
  IntColumn get fromAlterId => integer().references(Alters, #alterId)();
  @ReferenceName('incomingRelationships')
  IntColumn get toAlterId => integer().references(Alters, #alterId)();
  TextColumn get label => text()();
  BoolColumn get mutual => boolean().withDefault(const Constant(true))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class RelationshipMembers extends Table {
  IntColumn get memberId => integer().autoIncrement()();
  IntColumn get groupId => integer()();
  IntColumn get alterId => integer()();
  TextColumn get role => text().nullable()();
}

class RelationshipNotes extends Table {
  IntColumn get noteId => integer().autoIncrement()();
  IntColumn get groupId => integer()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime()();
}

// CHAT_ROOMS
class ChatRooms extends Table {
  IntColumn get roomId => integer().autoIncrement()();
  IntColumn get systemId => integer().references(SystemTable, #systemId)();
  TextColumn get name => text()();
  TextColumn get emoji => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// CHAT_MESSAGES
class ChatMessages extends Table {
  IntColumn get messageId => integer().autoIncrement()();
  IntColumn get systemId => integer().references(SystemTable, #systemId)();
  IntColumn get roomId => integer().nullable().references(ChatRooms, #roomId)();
  IntColumn get alterId => integer().nullable().references(Alters, #alterId)();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

// ALTER_TEMPLATES
class AlterTemplates extends Table {
  IntColumn get templateId => integer().autoIncrement()();
  TextColumn get templateName => text()();
  TextColumn get role => text().nullable()();
  TextColumn get pronouns => text().nullable()();
  TextColumn get description => text().nullable()();
  TextColumn get colour => text().nullable()();
  TextColumn get customFieldsJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class TextTemplates extends Table {
  IntColumn get templateId => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(
  tables: [
    SystemTable,
    Subsystems,
    Alters,
    Tags,
    AlterTags,
    AlterSubsystems,
    FrontEntries,
    JournalEntries,
    CustomFields,
    JournalTags,
    RelationshipGroups,
    RelationshipMembers,
    RelationshipNotes,
    DirectRelationships,
    ChatRooms,
    ChatMessages,
    AlterTemplates,
    TextTemplates,
    FrontChanges,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 25;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
        await createTransferMetadata();
        await seedDefaults();
      },
      onUpgrade: (m, from, to) async {
        await transaction(() async {
          for (final table in allTables) {
            final exists = await customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
              variables: [Variable.withString(table.actualTableName)],
            ).get();
            if (exists.isEmpty) {
              await m.createTable(table);
            } else {
              final columns = await customSelect(
                'PRAGMA table_info("${table.actualTableName}")',
              ).get();
              final names = columns
                  .map((row) => row.read<String>('name'))
                  .toSet();
              for (final column in table.$columns) {
                if (!names.contains(column.$name)) {
                  await m.addColumn(table, column);
                }
              }
            }
          }
          await createTransferMetadata();
          if (from < 18) {
            await customStatement("""
              INSERT OR IGNORE INTO alter_subsystems (alter_id, subsystem_id)
              SELECT alter_id, subsystem_id FROM alters
              WHERE subsystem_id IN (SELECT subsystem_id FROM subsystems)
            """);
          }
          await seedDefaults();
          await repairChatRooms();
        });
      },
      beforeOpen: (_) async {
        await customStatement('PRAGMA secure_delete = ON');
        await customStatement("""
          CREATE TRIGGER IF NOT EXISTS record_front_initial AFTER INSERT ON front_entries
          WHEN NOT EXISTS (SELECT 1 FROM app_metadata WHERE key = 'suppress_front_changes')
          BEGIN
            INSERT INTO front_changes (entry_id, initial, status, mood, energy)
            VALUES (NEW.entry_id, 1, NEW.status, NEW.mood, NEW.energy);
          END
        """);
        await customStatement("""
          CREATE TRIGGER IF NOT EXISTS record_front_change AFTER UPDATE OF status, mood, energy ON front_entries
          WHEN (OLD.status IS NOT NEW.status OR OLD.mood IS NOT NEW.mood OR OLD.energy IS NOT NEW.energy)
          AND NOT EXISTS (SELECT 1 FROM app_metadata WHERE key = 'suppress_front_changes')
          BEGIN
            INSERT INTO front_changes (entry_id, previous_status, previous_mood, previous_energy, status, mood, energy)
            VALUES (NEW.entry_id, OLD.status, OLD.mood, OLD.energy, NEW.status, NEW.mood, NEW.energy);
          END
        """);
        await customStatement(
          'CREATE TRIGGER IF NOT EXISTS delete_front_changes AFTER DELETE ON front_entries BEGIN DELETE FROM front_changes WHERE entry_id = OLD.entry_id; END',
        );
        await customStatement(
          'CREATE TRIGGER IF NOT EXISTS delete_direct_relationships AFTER DELETE ON alters BEGIN DELETE FROM direct_relationships WHERE from_alter_id = OLD.alter_id OR to_alter_id = OLD.alter_id; END',
        );
      },
    );
  }

  Future<void> createTransferMetadata() async {
    await customStatement(
      'CREATE TABLE IF NOT EXISTS app_metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
    );
    await customStatement("""
      CREATE TABLE IF NOT EXISTS import_records (
        source TEXT NOT NULL, entity TEXT NOT NULL, remote_id TEXT NOT NULL,
        local_id INTEGER NOT NULL, PRIMARY KEY (source, entity, remote_id)
      )
    """);
  }

  Future<void> seedDefaults() async {
    await customStatement(
      "INSERT OR IGNORE INTO system_table (system_id, name) VALUES (1, 'My System')",
    );
    final rooms = await (select(
      chatRooms,
    )..where((r) => r.systemId.equals(1))).get();
    if (rooms.isEmpty) {
      await into(chatRooms).insert(
        ChatRoomsCompanion.insert(
          systemId: 1,
          name: 'General',
          emoji: const Value('💬'),
        ),
      );
    }
  }

  Future<void> repairChatRooms() async {
    final systems = await select(systemTable).get();
    for (final system in systems) {
      final hidden = await customSelect(
        """
        SELECT message_id FROM chat_messages
        WHERE system_id = ? AND (room_id IS NULL OR room_id NOT IN (
          SELECT room_id FROM chat_rooms WHERE system_id = ?
        ))
      """,
        variables: [
          Variable.withInt(system.systemId),
          Variable.withInt(system.systemId),
        ],
      ).get();
      if (hidden.isEmpty) continue;
      final rooms =
          await (select(chatRooms)
                ..where(
                  (r) =>
                      r.systemId.equals(system.systemId) &
                      r.name.equals('General'),
                )
                ..orderBy([(r) => OrderingTerm.asc(r.roomId)])
                ..limit(1))
              .get();
      final roomId = rooms.isEmpty
          ? await into(chatRooms).insert(
              ChatRoomsCompanion.insert(
                systemId: system.systemId,
                name: 'General',
                emoji: const Value('💬'),
              ),
            )
          : rooms.first.roomId;
      await customStatement(
        """
        UPDATE chat_messages SET room_id = ?
        WHERE system_id = ? AND (room_id IS NULL OR room_id NOT IN (
          SELECT room_id FROM chat_rooms WHERE system_id = ?
        ))
      """,
        [roomId, system.systemId, system.systemId],
      );
    }
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(name: 'multiplicity');
}
