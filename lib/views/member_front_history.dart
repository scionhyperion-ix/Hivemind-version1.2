import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'edit_front_sheet.dart';
import 'front_change_history.dart';

class MemberFrontHistoryPage extends StatefulWidget {
  const MemberFrontHistoryPage({super.key, required this.member});
  final Alter member;
  @override
  State<MemberFrontHistoryPage> createState() => _MemberFrontHistoryPageState();
}

class _MemberFrontHistoryPageState extends State<MemberFrontHistoryPage> {
  int _limit = 50;
  String _date(DateTime value) {
    final local = value.toLocal();
    return '${MaterialLocalizations.of(context).formatFullDate(local)} ${TimeOfDay.fromDateTime(local).format(context)}';
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(title: const Text('Member front history')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            showPastFrontSheet(context, memberId: widget.member.alterId),
        icon: const Icon(Icons.add),
        label: const Text('Add past front'),
      ),
      body: StreamBuilder<List<FrontEntry>>(
        stream:
            (db.select(db.frontEntries)
                  ..where(
                    (f) =>
                        f.alterId.equals(widget.member.alterId) &
                        f.systemId.equals(widget.member.systemId),
                  )
                  ..orderBy([
                    (f) => OrderingTerm.desc(f.endTime.isNull()),
                    (f) => OrderingTerm.desc(f.startTime),
                    (f) => OrderingTerm.desc(f.entryId),
                  ])
                  ..limit(_limit + 1))
                .watch(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Could not load front history. Please reopen this page.',
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = snapshot.data!.take(_limit).toList();
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: entries.length + 2,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    widget.member.displayName ?? widget.member.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                );
              }
              if (index == entries.length + 1) {
                return snapshot.data!.length > _limit
                    ? OutlinedButton(
                        onPressed: () => setState(() => _limit += 50),
                        child: const Text('Load older entries'),
                      )
                    : (entries.isEmpty
                          ? const Text(
                              'No front sessions recorded for this member.',
                            )
                          : const SizedBox());
              }
              final entry = entries[index - 1];
              return Card(
                key: ValueKey(entry.entryId),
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
                        entry.endTime == null
                            ? 'Ongoing front'
                            : 'Completed front',
                        style: TextStyle(
                          color: a11y.primaryText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text('Started: ${_date(entry.startTime)}'),
                      if (entry.endTime != null)
                        Text('Ended: ${_date(entry.endTime!)}'),
                      if (entry.isMainFronter) const Text('Main fronter'),
                      if (entry.status?.isNotEmpty == true)
                        Text('Status: ${entry.status}'),
                      if (entry.mood != null) Text('Mood: ${entry.mood} / 5'),
                      if (entry.energy != null)
                        Text('Energy: ${entry.energy} / 5'),
                      if (entry.notes?.isNotEmpty == true)
                        ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: const Text('Notes'),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: SelectableText(entry.notes!),
                            ),
                          ],
                        ),
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton.icon(
                            onPressed: () => entry.endTime == null
                                ? showEditFrontSheet(context, entry)
                                : showPastFrontSheet(context, entry: entry),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Edit session'),
                          ),
                          TextButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FrontChangeHistoryPage(
                                  entryId: entry.entryId,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.history),
                            label: const Text('Session changes'),
                          ),
                        ],
                      ),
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
