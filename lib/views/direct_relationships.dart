import 'relationship_map.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import '../services/relationship_service.dart';

Future<int?> pickRelationshipMember(BuildContext context, List<Alter> members) {
  var query = '';
  return showDialog<int>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, refresh) {
        final matches = members
            .where(
              (a) =>
                  a.name.toLowerCase().contains(query) ||
                  (a.displayName?.toLowerCase().contains(query) ?? false),
            )
            .toList();
        return AlertDialog(
          title: const Text('Choose member'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Search members',
                  ),
                  onChanged: (value) =>
                      refresh(() => query = value.trim().toLowerCase()),
                ),
                Flexible(
                  child: SizedBox(
                    height: 280,
                    child: ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, index) => ListTile(
                        title: Text(
                          matches[index].displayName ?? matches[index].name,
                        ),
                        subtitle: Text(
                          '${matches[index].name}${matches[index].isArchived ? ' (archived)' : ''}',
                        ),
                        onTap: () =>
                            Navigator.pop(context, matches[index].alterId),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    ),
  );
}

class DirectRelationshipsPage extends StatelessWidget {
  const DirectRelationshipsPage({super.key, this.memberId});
  final int? memberId;

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Direct relationships'),
        actions: [
          IconButton(
            tooltip: 'Relationship map',
            icon: const Icon(Icons.hub_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RelationshipMapPage(memberId: memberId),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add relationship',
        backgroundColor: a11y.primaryColor,
        onPressed: () => _edit(context, fromId: memberId),
        child: Icon(Icons.add, color: a11y.onPrimaryColor),
      ),
      body: StreamBuilder<List<DirectRelationship>>(
        stream: RelationshipService(db).watch(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Could not load relationships. Please reopen this page.',
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final rows = snapshot.data!
              .where(
                (r) =>
                    memberId == null ||
                    r.fromAlterId == memberId ||
                    r.toAlterId == memberId,
              )
              .toList();
          if (rows.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No direct relationships yet. Tap + to connect two members.',
                ),
              ),
            );
          }
          return StreamBuilder<List<Alter>>(
            stream: db.select(db.alters).watch(),
            builder: (context, members) {
              if (members.hasError) {
                return const Center(child: Text('Could not load members.'));
              }
              if (!members.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final names = {
                for (final a in members.data!)
                  a.alterId: a.displayName ?? a.name,
              };
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: rows.length,
                itemBuilder: (context, index) {
                  final r = rows[index];
                  return Card(
                    color: a11y.cardBackground,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      isThreeLine: true,
                      title: Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(names[r.fromAlterId] ?? 'Deleted member'),
                          Icon(
                            r.mutual
                                ? Icons.compare_arrows
                                : Icons.arrow_forward,
                            size: 18,
                            semanticLabel: r.mutual
                                ? 'Mutual relationship with'
                                : 'Relationship directed to',
                          ),
                          Text(names[r.toAlterId] ?? 'Deleted member'),
                        ],
                      ),
                      subtitle: Text(
                        '${r.label}\n${r.mutual ? 'Mutual' : 'One-way, from the first member to the second'}${r.notes == null ? '' : '\n${r.notes}'}',
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _edit(context, entry: r),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _edit(BuildContext context, {DirectRelationship? entry, int? fromId}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.read<AccessibilityService>().cardBackground,
      builder: (_) => DirectRelationshipEditor(entry: entry, fromId: fromId),
    );
  }
}

class DirectRelationshipEditor extends StatefulWidget {
  const DirectRelationshipEditor({super.key, this.entry, this.fromId});
  final DirectRelationship? entry;
  final int? fromId;
  @override
  State<DirectRelationshipEditor> createState() =>
      _DirectRelationshipEditorState();
}

class _DirectRelationshipEditorState extends State<DirectRelationshipEditor> {
  late int? _from = widget.entry?.fromAlterId ?? widget.fromId;
  late int? _to = widget.entry?.toAlterId;
  late bool _mutual = widget.entry?.mutual ?? true;
  late final _label = TextEditingController(text: widget.entry?.label);
  late final _notes = TextEditingController(text: widget.entry?.notes);
  late final _members =
      (db.select(db.alters)
            ..where((a) => a.systemId.equals(1))
            ..orderBy([(a) => OrderingTerm.asc(a.name)]))
          .get();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _label.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save({bool delete = false}) async {
    if (_busy) return;
    if (delete) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete this relationship?'),
          content: const Text('This cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      );
      if (yes != true || !mounted) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final service = RelationshipService(db);
      if (delete) {
        await service.delete(widget.entry!);
      } else {
        if (_from == null || _to == null) {
          throw const FormatException('Choose both members.');
        }
        await service.save(
          expected: widget.entry,
          fromId: _from!,
          toId: _to!,
          label: _label.text,
          mutual: _mutual,
          notes: _notes.text,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is FormatException
              ? error.message
              : 'Could not save. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: AbsorbPointer(
        absorbing: _busy,
        child: FutureBuilder<List<Alter>>(
          future: _members,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Could not load members. Close and reopen this editor.',
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final members = snapshot.data!;
            String name(int? id) =>
                members
                    .where((a) => a.alterId == id)
                    .map((a) => a.displayName ?? a.name)
                    .firstOrNull ??
                'Choose member';
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    widget.entry == null
                        ? 'Add relationship'
                        : 'Edit relationship',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('From'),
                    subtitle: Text(name(_from)),
                    trailing: const Icon(Icons.person_search_outlined),
                    onTap: () async {
                      final id = await pickRelationshipMember(context, members);
                      if (mounted && id != null) setState(() => _from = id);
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('To'),
                    subtitle: Text(name(_to)),
                    trailing: const Icon(Icons.person_search_outlined),
                    onTap: () async {
                      final id = await pickRelationshipMember(context, members);
                      if (mounted && id != null) setState(() => _to = id);
                    },
                  ),
                  TextButton.icon(
                    onPressed: () => setState(() {
                      final old = _from;
                      _from = _to;
                      _to = old;
                    }),
                    icon: const Icon(Icons.swap_vert),
                    label: const Text('Swap direction'),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mutual'),
                    subtitle: Text(
                      _mutual
                          ? 'The label applies in both directions.'
                          : 'The label applies from the first member to the second.',
                    ),
                    value: _mutual,
                    onChanged: (value) => setState(() => _mutual = value),
                  ),
                  TextField(
                    controller: _label,
                    decoration: const InputDecoration(
                      labelText: 'Relationship label',
                      hintText: 'e.g. friend, protects, sibling',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _notes,
                    minLines: 2,
                    maxLines: 6,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Semantics(liveRegion: true, child: Text(_error!)),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _busy ? null : _save,
                    child: Text(_busy ? 'Saving...' : 'Save relationship'),
                  ),
                  if (widget.entry != null)
                    TextButton(
                      onPressed: _busy ? null : () => _save(delete: true),
                      child: const Text('Delete relationship'),
                    ),
                  TextButton(
                    onPressed: _busy ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}
