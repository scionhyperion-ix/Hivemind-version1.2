import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

// SYSTEM
class SystemTable extends Table {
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
  IntColumn get parentSubsystemId => integer().nullable().references(Subsystems, #subsystemId)();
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
  BoolColumn get isArchived =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isPinned =>
      boolean().withDefault(const Constant(false))();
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

// JOURNAL_ENTRIES
class JournalEntries extends Table {
  IntColumn get journalId => integer().autoIncrement()();
  IntColumn get systemId => integer().references(SystemTable, #systemId)();
  IntColumn get alterId =>
      integer().nullable().references(Alters, #alterId)();
  TextColumn get title => text().nullable()();
  BlobColumn get content => blob()();
  BlobColumn get contentIv => blob().nullable()();
  BoolColumn get isPrivate =>
      boolean().withDefault(const Constant(false))();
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
  TextColumn get fieldType =>
      text().withDefault(const Constant('text'))();
  BoolColumn get isPrivate =>
      boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

// JOURNAL_TAGS
class JournalTags extends Table {
  IntColumn get journalId =>
      integer().references(JournalEntries, #journalId)();
  IntColumn get tagId => integer().references(Tags, #tagId)();

  @override
  Set<Column> get primaryKey => {journalId, tagId};
}

// ALTER_RELATIONSHIPS
class RelationshipGroups extends Table {
  IntColumn get relationshipGroupId =>
      integer().autoIncrement()();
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
  IntColumn get roomId =>
      integer().nullable().references(ChatRooms, #roomId)();
  IntColumn get alterId =>
      integer().nullable().references(Alters, #alterId)();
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

@DriftDatabase(tables: [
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
  ChatRooms,
  ChatMessages,
  AlterTemplates,
  TextTemplates,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 20;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
        await into(systemTable).insert(
          SystemTableCompanion.insert(name: 'My System'),
        );
        await into(chatRooms).insert(
          ChatRoomsCompanion.insert(
            systemId: 1,
            name: 'General',
            emoji: const Value('💬'),
          ),
        );
      },
      onUpgrade: (m, from, to) async {
        Future<void> tryAlter(String sql) async {
          try { await customStatement(sql); } catch (_) {}
        }
        if (from < 2) {
          await tryAlter('ALTER TABLE alters ADD COLUMN banner_path TEXT;');
        }
        if (from < 3) {
          await tryAlter('ALTER TABLE alters ADD COLUMN avatar_url TEXT;');
        }
        if (from < 4) {
          await tryAlter('ALTER TABLE front_entries ADD COLUMN mood INTEGER;');
          await tryAlter('ALTER TABLE front_entries ADD COLUMN energy INTEGER;');
        }
        if (from < 5) {
          try { await m.createTable(journalTags); } catch (_) {}
        }
        if (from < 7) {
          try { await m.createTable(chatMessages); } catch (_) {}
        }
        if (from < 8) {
          try { await m.createTable(alterTemplates); } catch (_) {}
        }
        if (from < 9) {
          await tryAlter('ALTER TABLE alters ADD COLUMN banner_url TEXT;');
        }
        if (from < 10) {
          await tryAlter('ALTER TABLE subsystems ADD COLUMN profile_text TEXT;');
          await tryAlter('ALTER TABLE subsystems ADD COLUMN avatar_path TEXT;');
          await tryAlter('ALTER TABLE subsystems ADD COLUMN banner_path TEXT;');
        }
        if (from < 11) {
          try {
            await m.createTable(chatRooms);
            await customStatement(
                "INSERT INTO chat_rooms (system_id, name, emoji) VALUES (1, 'General', '💬');");
          } catch (_) {}
        }
        if (from < 12) {
          await tryAlter('ALTER TABLE chat_messages ADD COLUMN room_id INTEGER REFERENCES chat_rooms(room_id);');
        }
        if (from < 13) {
          await tryAlter('ALTER TABLE subsystems ADD COLUMN parent_subsystem_id INTEGER REFERENCES subsystems(subsystem_id);');
        }
        if (from < 14) {
          await tryAlter('ALTER TABLE custom_fields ADD COLUMN sort_order INTEGER NOT NULL DEFAULT 0;');
        }
        if (from < 15) {
          await tryAlter('ALTER TABLE subsystems ADD COLUMN show_on_map INTEGER NOT NULL DEFAULT 1;');
        }
        if (from < 16) {
          await m.createTable(relationshipGroups);
          await m.createTable(relationshipMembers);
          await m.createTable(relationshipNotes);
        }
        if (from < 17) {
          try { await m.createTable(relationshipGroups); } catch (_) {}
          try { await m.createTable(relationshipMembers); } catch (_) {}
          try { await m.createTable(relationshipNotes); } catch (_) {}
        }
        if (from < 18) {
          try { await m.createTable(alterSubsystems); } catch (_) {}
          await customStatement('''
            INSERT OR IGNORE INTO alter_subsystems (alter_id, subsystem_id)
            SELECT alter_id, subsystem_id FROM alters
            WHERE subsystem_id IS NOT NULL
          ''');
        }
        if (from < 19) {
          await tryAlter('ALTER TABLE relationship_groups ADD COLUMN colour TEXT;');
        }
        if (from < 20) {
          try { await m.createTable(textTemplates); } catch (_) {}
        }
      },
    );
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(name: 'multiplicity');
}