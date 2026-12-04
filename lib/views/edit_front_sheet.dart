import '../services/status_labels.dart';
import 'dart:math' as math;
import 'package:drift/drift.dart' show OrderingTerm, Expression, Constant;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import '../services/fronting_service.dart';
import 'front_change_history.dart';

Future<void> showEditFrontSheet(BuildContext context, FrontEntry entry) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AccessibilityService.instance.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => EditFrontSheet(entry: entry),
    );

Future<void> showPastFrontSheet(
  BuildContext context, {
  FrontEntry? entry,
  int? memberId,
}) {
  final now = DateTime.now();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AccessibilityService.instance.cardBackground,
    builder: (_) => EditFrontSheet(
      createPast: entry == null,
      entry:
          entry ??
          FrontEntry(
            entryId: 0,
            systemId: 1,
            alterId: memberId ?? 0,
            startTime: now.subtract(const Duration(hours: 1)),
            endTime: now,
            isMainFronter: false,
          ),
    ),
  );
}

class EditFrontSheet extends StatefulWidget {
  const EditFrontSheet({
    super.key,
    required this.entry,
    this.createPast = false,
  });
  final FrontEntry entry;
  final bool createPast;

  @override
  State<EditFrontSheet> createState() => _EditFrontSheetState();
}

class _EditFrontSheetState extends State<EditFrontSheet> {
  late final _status = TextEditingController(text: widget.entry.status ?? '');
  late final _notes = TextEditingController(text: widget.entry.notes ?? '');
  late int _alterId = widget.entry.alterId;
  late DateTime _start = widget.entry.startTime.toLocal();
  late bool _main = widget.entry.isMainFronter;
  late int? _mood = widget.entry.mood;
  late int? _energy = widget.entry.energy;
  late DateTime? _end = widget.entry.endTime?.toLocal();
  bool get _past => _end != null;
  List<Alter>? _members;
  List<String> _statuses = [];
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final members =
          await (db.select(db.alters)
                ..where(
                  (a) => Expression.and([
                    a.systemId.equals(widget.entry.systemId),
                    Expression.or([
                      a.isArchived.equals(false),
                      if (_past) const Constant(true),
                      a.alterId.equals(widget.entry.alterId),
                    ]),
                  ]),
                )
                ..orderBy([(a) => OrderingTerm.asc(a.name)]))
              .get();
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _members = members;
        _statuses = {
          'main front',
          'co-front',
          'co-conscious',
          'background',
          'switching',
          ...?prefs.getStringList('custom_front_statuses'),
          if (_status.text.isNotEmpty) _status.text,
        }.toList();
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Unable to load this front. Please retry.');
      }
    }
  }

  @override
  void dispose() {
    _status.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _chooseMember() async {
    var query = '';
    final selected = await showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) {
          final members = _members!
              .where(
                (a) =>
                    a.name.toLowerCase().contains(query) ||
                    (a.displayName?.toLowerCase().contains(query) ?? false),
              )
              .toList();
          return AlertDialog(
            title: Text(widget.createPast ? 'Choose member' : 'Correct member'),
            content: SizedBox(
              width: 420,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    onChanged: (value) =>
                        refresh(() => query = value.toLowerCase().trim()),
                    decoration: const InputDecoration(
                      labelText: 'Search members',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: SizedBox(
                      height: 280,
                      child: members.isEmpty
                          ? const Center(child: Text('No matching members.'))
                          : ListView.builder(
                              itemCount: members.length,
                              itemBuilder: (context, index) {
                                final member = members[index];
                                return ListTile(
                                  title: Text(
                                    member.displayName ?? member.name,
                                  ),
                                  subtitle:
                                      member.displayName != null &&
                                          member.displayName != member.name
                                      ? Text(member.name)
                                      : null,
                                  selected: member.alterId == _alterId,
                                  onTap: () =>
                                      Navigator.pop(context, member.alterId),
                                );
                              },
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
    if (selected != null && mounted) setState(() => _alterId = selected);
  }

  Future<void> _chooseStart() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _start.isAfter(now) ? now : _start,
      firstDate: DateTime(math.min(1900, _start.year)),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_start),
    );
    if (time == null || !mounted) return;
    setState(
      () => _start = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _chooseEnd() async {
    final initial = _end!;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(math.min(1900, initial.year)),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(
      () => _end = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (_past) {
        await FrontingService(db).savePast(
          expected: widget.createPast ? null : widget.entry,
          systemId: widget.entry.systemId,
          alterId: _alterId,
          startTime: _start,
          endTime: _end!,
          isMainFronter: _main,
          status: _status.text,
          notes: _notes.text,
          mood: _mood,
          energy: _energy,
        );
      } else {
        await FrontingService(db).edit(
          expected: widget.entry,
          alterId: _alterId,
          startTime: _start,
          isMainFronter: _main,
          status: _status.text,
          notes: _notes.text,
          mood: _mood,
          energy: _energy,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error is FormatException
              ? error.message
              : 'Unable to save. Your changes have not been applied. Please retry.';
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _rating(String label, int? value, ValueChanged<int?> changed) =>
      DropdownButtonFormField<int>(
        initialValue: value,
        isExpanded: true,
        itemHeight: null,
        hint: const Text('Not tracked'),
        decoration: InputDecoration(labelText: label),
        items: [
          const DropdownMenuItem<int>(value: null, child: Text('Not tracked')),
          for (var i = 1; i <= 5; i++)
            DropdownMenuItem(value: i, child: Text('$i / 5')),
        ],
        onChanged: changed,
      );

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;
    final media = MediaQuery.of(context);
    final member = _members?.where((a) => a.alterId == _alterId).firstOrNull;
    final startLabel =
        '${MaterialLocalizations.of(context).formatMediumDate(_start)} '
        '${TimeOfDay.fromDateTime(_start).format(context)}';
    return PopScope(
      canPop: !_saving,
      child: Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: math.max(
              0,
              (media.size.height - media.viewInsets.bottom) * 0.9,
            ),
          ),
          child: AbsorbPointer(
            absorbing: _saving,
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  _past
                      ? (widget.createPast
                            ? 'Add past front'
                            : 'Edit past front')
                      : 'Edit ongoing front',
                  style: TextStyle(
                    color: a11y.primaryText,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _past
                      ? 'Record a completed session. Current fronts will stay unchanged.'
                      : 'Update this session without restarting its timer. Status, mood and energy changes are saved in its history.',
                ),
                if (!widget.createPast)
                  TextButton.icon(
                    onPressed: _saving
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FrontChangeHistoryPage(
                                entryId: widget.entry.entryId,
                              ),
                            ),
                          ),
                    icon: const Icon(Icons.history),
                    label: const Text('Session changes'),
                  ),
                const SizedBox(height: 20),
                if (_members == null && _error == null)
                  const Center(child: CircularProgressIndicator()),
                if (_members != null) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Member'),
                    subtitle: Text(
                      member == null
                          ? 'Choose a member'
                          : member.displayName ?? member.name,
                    ),
                    trailing: const Icon(Icons.edit_outlined),
                    onTap: _chooseMember,
                  ),
                  if (!widget.createPast && _alterId != widget.entry.alterId)
                    const Text(
                      'This corrects the member for the whole session, including its earlier time.',
                    ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Started'),
                    subtitle: Text(startLabel),
                    trailing: const Icon(Icons.schedule),
                    onTap: _chooseStart,
                  ),
                  if (_past)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Ended'),
                      subtitle: Text(
                        '${MaterialLocalizations.of(context).formatMediumDate(_end!)} ${TimeOfDay.fromDateTime(_end!).format(context)}',
                      ),
                      trailing: const Icon(Icons.schedule),
                      onTap: _chooseEnd,
                    ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Main fronter'),
                    subtitle: Text(
                      _past
                          ? 'Marks this member as a main fronter during this past session.'
                          : 'Making this the main front removes that marker from other current fronts. Their timers stay unchanged.',
                    ),
                    value: _main,
                    onChanged: (value) => setState(() => _main = value),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const ValueKey('front-status'),
                    controller: _status,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      helperText:
                          'Separate labels with semicolons. Leave blank to clear.',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final status in _statuses)
                        ActionChip(
                          label: Text(status),
                          onPressed: () => _status.text = StatusLabels.toggle(
                            _status.text,
                            status,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const ValueKey('front-notes'),
                    controller: _notes,
                    minLines: 3,
                    maxLines: 6,
                    decoration: const InputDecoration(labelText: 'Notes'),
                  ),
                  const SizedBox(height: 16),
                  _rating('Mood', _mood, (v) => setState(() => _mood = v)),
                  const SizedBox(height: 16),
                  _rating(
                    'Energy',
                    _energy,
                    (v) => setState(() => _energy = v),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (_members == null && _error != null)
                  TextButton(onPressed: _load, child: const Text('Retry')),
                if (_members != null)
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(
                      _saving
                          ? 'Saving...'
                          : (widget.createPast
                                ? 'Add past front'
                                : 'Save changes'),
                    ),
                  ),
                TextButton(
                  onPressed: _saving ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
