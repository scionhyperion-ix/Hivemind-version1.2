import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';

class FrontChangeHistoryPage extends StatelessWidget {
  const FrontChangeHistoryPage({super.key, required this.entryId});
  final int entryId;

  String _value(Object? value) => value == null ? 'Not set' : '$value';

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final changes = db.frontChanges;
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(title: const Text('Session changes')),
      body: StreamBuilder<List<FrontChange>>(
        stream:
            (db.select(changes).join([
                    innerJoin(
                      db.frontEntries,
                      db.frontEntries.entryId.equalsExp(changes.entryId),
                    ),
                  ])
                  ..where(changes.entryId.equals(entryId))
                  ..orderBy([
                    OrderingTerm.desc(changes.recordedAt),
                    OrderingTerm.desc(changes.changeId),
                  ]))
                .watch()
                .map(
                  (rows) => rows.map((row) => row.readTable(changes)).toList(),
                ),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Could not load changes. Please reopen this page.'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final rows = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: rows.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    rows.isEmpty
                        ? 'No changes recorded yet. Earlier changes cannot be reconstructed.'
                        : 'Times show when details were saved, including corrections to past sessions. Earlier changes cannot be reconstructed.',
                  ),
                );
              }
              final row = rows[index - 1];
              final at = row.recordedAt.toLocal();
              final lines = <String>[];
              if (row.initial || row.previousStatus != row.status) {
                lines.add(
                  row.initial
                      ? 'Status: ${_value(row.status)}'
                      : 'Status: ${_value(row.previousStatus)} to ${_value(row.status)}',
                );
              }
              if (row.initial || row.previousMood != row.mood) {
                lines.add(
                  row.initial
                      ? 'Mood: ${_value(row.mood)}'
                      : 'Mood: ${_value(row.previousMood)} to ${_value(row.mood)}',
                );
              }
              if (row.initial || row.previousEnergy != row.energy) {
                lines.add(
                  row.initial
                      ? 'Energy: ${_value(row.energy)}'
                      : 'Energy: ${_value(row.previousEnergy)} to ${_value(row.energy)}',
                );
              }
              return Card(
                key: ValueKey(row.changeId),
                color: a11y.cardBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.initial ? 'Session recorded' : 'Details updated',
                        style: TextStyle(
                          color: a11y.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${MaterialLocalizations.of(context).formatFullDate(at)} ${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}:${at.second.toString().padLeft(2, '0')}',
                        style: TextStyle(color: a11y.secondaryText),
                      ),
                      const SizedBox(height: 8),
                      for (final line in lines) Text(line),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
