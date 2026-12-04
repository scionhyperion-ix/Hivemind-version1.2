import 'package:drift/drift.dart';
import '../database/database.dart';
import 'data_maintenance.dart';

class SystemStatusService {
  final AppDatabase db;
  final int generation;
  SystemStatusService(this.db)
    : generation = DataMaintenance.instance.generation;

  Future<void> save({
    required int systemId,
    required String? expected,
    required String value,
  }) async {
    final status = value.trim();
    if (status.length > 200)
      throw const FormatException('Keep the status within 200 characters.');
    await db.transaction(() async {
      final maintenance = DataMaintenance.instance;
      if (maintenance.working ||
          maintenance.needsRecovery ||
          maintenance.generation != generation) {
        throw const FormatException(
          'Data has changed or is being restored. Reopen the status editor.',
        );
      }
      final system = await (db.select(
        db.systemTable,
      )..where((s) => s.systemId.equals(systemId))).getSingleOrNull();
      if (system == null || system.status != expected) {
        throw const FormatException(
          'The system status changed. Reopen the editor before saving.',
        );
      }
      await (db.update(
        db.systemTable,
      )..where((s) => s.systemId.equals(systemId))).write(
        SystemTableCompanion(status: Value(status.isEmpty ? null : status)),
      );
    });
  }
}
