import '../services/status_labels.dart';
import '../widgets/status_labels_dialog.dart';
import '../widgets/delete_action_card.dart';
import '../widgets/system_status_card.dart';
import 'dart:io';
import 'package:drift/drift.dart' show Value, OrderingTerm, Expression;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'fronting_section.dart';
import 'front_timeline.dart';
import 'edit_front_sheet.dart';
import '../services/fronting_service.dart';
import 'package:provider/provider.dart';

class FrontingPage extends StatefulWidget {
  const FrontingPage({super.key});

  @override
  State<FrontingPage> createState() => _FrontingPageState();
}

class _FrontingPageState extends State<FrontingPage> {
  int _historyLimit = 50;
  int? _historyMember;
  DateTimeRange? _historyDates;

  void _resetHistory() {
    _historyLimit = 50;
    _selectedEntryIds.clear();
    _selectMode = false;
  }

  Future<void> _chooseHistoryDates() async {
    final dates = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialDateRange: _historyDates,
    );
    if (!mounted || dates == null) return;
    setState(() {
      _historyDates = dates;
      _resetHistory();
    });
  }

  bool _selectMode = false;
  final Set<int> _selectedEntryIds = {};
  Stream<List<FrontEntry>> get _activeFrontersStream =>
      (db.select(db.frontEntries)
            ..where(
              (f) => Expression.and([f.systemId.equals(1), f.endTime.isNull()]),
            )
            ..orderBy([(f) => OrderingTerm.desc(f.startTime)]))
          .watch();

  Stream<List<FrontEntry>> get _historyStream => FrontingService(db).history(
    systemId: 1,
    memberId: _historyMember,
    from: _historyDates?.start,
    until: _historyDates == null
        ? null
        : DateTime(
            _historyDates!.end.year,
            _historyDates!.end.month,
            _historyDates!.end.day + 1,
          ),
    limit: _historyLimit + 1,
  );

  Future<Map<int, Alter>> _getAltersMap(List<FrontEntry> entries) async {
    final ids = entries.map((e) => e.alterId).toSet().toList();
    final alters = await (db.select(
      db.alters,
    )..where((a) => a.alterId.isIn(ids))).get();
    return {for (final a in alters) a.alterId: a};
  }

  Future<void> _bulkDeleteSelected() async {
    final a11y = context.read<AccessibilityService>();
    final count = _selectedEntryIds.length;
    if (count == 0) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text(
          'Delete $count front ${count == 1 ? 'entry' : 'entries'}?',
          style: TextStyle(color: a11y.primaryText),
        ),
        content: Text(
          'This cannot be undone.',
          style: TextStyle(color: a11y.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: a11y.secondaryText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFFF6B6B)),
            ),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final ids = _selectedEntryIds.toList();
    await db.transaction(() async {
      for (final id in ids) {
        await (db.delete(
          db.frontEntries,
        )..where((f) => f.entryId.equals(id))).go();
      }
    });

    if (mounted) {
      setState(() {
        _selectedEntryIds.clear();
        _selectMode = false;
      });
    }
  }

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  String _formatDuration(DateTime start, DateTime? end) {
    final diff = (end ?? DateTime.now()).difference(start);
    if (diff.inDays > 0) return '${diff.inDays}d ${diff.inHours % 24}h';
    if (diff.inHours > 0) return '${diff.inHours}h ${diff.inMinutes % 60}m';
    return '${diff.inMinutes}m';
  }

  Future<void> _editEntryTime(FrontEntry entry, bool isStart) async {
    final initial = isStart
        ? entry.startTime.toLocal()
        : (entry.endTime ?? DateTime.now()).toLocal();
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final newDt = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    try {
      await FrontingService(db).editHistoryTime(
        expected: entry,
        start: isStart ? newDt : entry.startTime,
        end: isStart ? entry.endTime! : newDt,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is FormatException
                ? error.message
                : 'Could not save the time. Please try again.',
          ),
        ),
      );
    }
  }

  String _formatTime(DateTime dt) {
    dt = dt.toLocal();
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  void _openSwitchModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AccessibilityService.instance.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const FrontSwitchModal(),
    );
  }

  Future<void> _endFront(FrontEntry entry) async {
    await (db.update(db.frontEntries)
          ..where((f) => f.entryId.equals(entry.entryId)))
        .write(FrontEntriesCompanion(endTime: Value(DateTime.now().toUtc())));
  }

  Widget _dotRow(int? value, Color colour) {
    if (value == null) return const SizedBox();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < value;
        return Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(right: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? colour : colour.withValues(alpha: 0.2),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      floatingActionButton: _selectMode
          ? FloatingActionButton.extended(
              onPressed: _selectedEntryIds.isEmpty ? null : _bulkDeleteSelected,
              backgroundColor: const Color(0xFFFF6B6B),
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              label: Text(
                'Delete ${_selectedEntryIds.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : FloatingActionButton.extended(
              onPressed: _openSwitchModal,
              backgroundColor: a11y.primaryColor,
              icon: const Icon(Icons.swap_horiz, color: Colors.white),
              label: const Text(
                'Switch Front',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SystemStatusCard(),
          const SizedBox(height: 16),
          _sectionTitle('Currently Fronting', a11y),
          const SizedBox(height: 8),
          StreamBuilder<List<FrontEntry>>(
            stream: _activeFrontersStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Center(
                  child: CircularProgressIndicator(color: a11y.primaryColor),
                );
              }
              final active = snapshot.data!;
              if (active.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: a11y.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(
                      'Nobody is currently fronting.',
                      style: TextStyle(color: a11y.secondaryText),
                    ),
                  ),
                );
              }
              return FutureBuilder<Map<int, Alter>>(
                future: _getAltersMap(active),
                builder: (context, snap) {
                  if (!snap.hasData) return const SizedBox();
                  return FrontingSection(
                    entries: active,
                    alters: snap.data!,
                    onEndFront: _endFront,
                  );
                },
              );
            },
          ),

          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _sectionTitle(
                _selectMode
                    ? '${_selectedEntryIds.length} selected'
                    : 'Front history',
                a11y,
              ),
              if (_selectMode)
                TextButton(
                  onPressed: () => setState(() {
                    _selectMode = false;
                    _selectedEntryIds.clear();
                  }),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: a11y.secondaryText),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () => showPastFrontSheet(context),
                icon: const Icon(Icons.add),
                label: const Text('Add past front'),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FrontTimeline()),
                ),
                icon: const Icon(Icons.view_timeline_outlined),
                label: const Text('Timeline'),
              ),
              OutlinedButton.icon(
                onPressed: _chooseHistoryDates,
                icon: const Icon(Icons.date_range),
                label: Text(
                  _historyDates == null
                      ? 'All dates'
                      : '${_historyDates!.start.day}/${_historyDates!.start.month}/${_historyDates!.start.year} to ${_historyDates!.end.day}/${_historyDates!.end.month}/${_historyDates!.end.year}',
                ),
              ),
              FutureBuilder<List<Alter>>(
                future:
                    (db.select(db.alters)
                          ..where((a) => a.systemId.equals(1))
                          ..orderBy([(a) => OrderingTerm.asc(a.name)]))
                        .get(),
                builder: (context, snapshot) => DropdownButton<int>(
                  value:
                      (snapshot.data ?? <Alter>[]).any(
                        (a) => a.alterId == _historyMember,
                      )
                      ? _historyMember
                      : null,
                  hint: const Text('All members'),
                  items: [
                    const DropdownMenuItem<int>(
                      value: null,
                      child: Text('All members'),
                    ),
                    for (final member in snapshot.data ?? <Alter>[])
                      DropdownMenuItem(
                        value: member.alterId,
                        child: SizedBox(
                          width: 180,
                          child: Text(
                            member.displayName ?? member.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    _historyMember = value;
                    _resetHistory();
                  }),
                ),
              ),
              if (_historyDates != null || _historyMember != null)
                TextButton(
                  onPressed: () => setState(() {
                    _historyDates = null;
                    _historyMember = null;
                    _resetHistory();
                  }),
                  child: const Text('Clear filters'),
                ),
            ],
          ),
          StreamBuilder<List<FrontEntry>>(
            stream: _historyStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text(
                  'Could not load front history. Please reopen this page.',
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final hasMore = snapshot.data!.length > _historyLimit;
              final history = snapshot.data!.take(_historyLimit).toList();
              if (history.isEmpty) {
                return Center(
                  child: Text(
                    'No fronting history matches these filters.',
                    style: TextStyle(color: a11y.secondaryText),
                  ),
                );
              }
              return FutureBuilder<Map<int, Alter>>(
                future: _getAltersMap(history),
                builder: (context, snap) {
                  if (!snap.hasData) return const SizedBox();
                  final alters = snap.data!;
                  return Column(
                    children: [
                      ...history.map((entry) {
                        final alter = alters[entry.alterId];
                        if (alter == null) return const SizedBox();
                        final colour = _parseColour(alter.colour);
                        ImageProvider? avatarImg;
                        if (alter.avatarPath != null &&
                            File(alter.avatarPath!).existsSync()) {
                          avatarImg = FileImage(File(alter.avatarPath!));
                        } else if (alter.avatarUrl != null &&
                            alter.avatarUrl!.isNotEmpty) {
                          avatarImg = NetworkImage(alter.avatarUrl!);
                        }
                        final hasMoodEnergy =
                            entry.mood != null || entry.energy != null;

                        final isSelected = _selectedEntryIds.contains(
                          entry.entryId,
                        );

                        return GestureDetector(
                          onLongPress: () => setState(() {
                            _selectMode = true;
                            _selectedEntryIds.add(entry.entryId);
                          }),
                          onTap: _selectMode
                              ? () => setState(() {
                                  if (isSelected) {
                                    _selectedEntryIds.remove(entry.entryId);
                                    if (_selectedEntryIds.isEmpty) {
                                      _selectMode = false;
                                    }
                                  } else {
                                    _selectedEntryIds.add(entry.entryId);
                                  }
                                })
                              : null,
                          child: DeleteActionCard(
                            key: ValueKey(entry.entryId),
                            enabled: !_selectMode,
                            confirmDelete: () async {
                              return await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: a11y.cardBackground,
                                  title: Text(
                                    'Delete this front entry?',
                                    style: TextStyle(color: a11y.primaryText),
                                  ),
                                  content: Text(
                                    'This cannot be undone.',
                                    style: TextStyle(color: a11y.secondaryText),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(ctx, false),
                                      child: Text(
                                        'Cancel',
                                        style: TextStyle(
                                          color: a11y.secondaryText,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text(
                                        'Delete',
                                        style: TextStyle(
                                          color: Color(0xFFFF6B6B),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                            onDelete: () async {
                              await (db.delete(db.frontEntries)..where(
                                    (f) => f.entryId.equals(entry.entryId),
                                  ))
                                  .go();
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colour.withValues(alpha: 0.15)
                                    : a11y.cardBackground,
                                borderRadius: BorderRadius.circular(16),
                                border: isSelected
                                    ? Border.all(color: colour, width: 1.5)
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  isSelected
                                      ? CircleAvatar(
                                          radius: 18,
                                          backgroundColor: colour,
                                          child: const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                        )
                                      : CircleAvatar(
                                          radius: 18,
                                          backgroundColor: colour.withValues(
                                            alpha: 0.5,
                                          ),
                                          backgroundImage: avatarImg,
                                          child: avatarImg == null
                                              ? Text(
                                                  alter.name[0].toUpperCase(),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                )
                                              : null,
                                        ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          alter.displayName ?? alter.name,
                                          style: TextStyle(
                                            color: a11y.primaryText,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: _selectMode
                                              ? null
                                              : () =>
                                                    _editEntryTime(entry, true),
                                          child: RichText(
                                            text: TextSpan(
                                              style: TextStyle(
                                                color: a11y.secondaryText,
                                                fontSize: 12,
                                              ),
                                              children: [
                                                WidgetSpan(
                                                  child: GestureDetector(
                                                    onTap: _selectMode
                                                        ? null
                                                        : () => _editEntryTime(
                                                            entry,
                                                            true,
                                                          ),
                                                    child: Text(
                                                      _formatTime(
                                                        entry.startTime,
                                                      ),
                                                      style: TextStyle(
                                                        color:
                                                            a11y.primaryColor,
                                                        fontSize: 12,
                                                        decoration:
                                                            TextDecoration
                                                                .underline,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const TextSpan(text: ' → '),
                                                WidgetSpan(
                                                  child: GestureDetector(
                                                    onTap: _selectMode
                                                        ? null
                                                        : () => _editEntryTime(
                                                            entry,
                                                            false,
                                                          ),
                                                    child: Text(
                                                      entry.endTime != null
                                                          ? _formatTime(
                                                              entry.endTime!,
                                                            )
                                                          : 'now',
                                                      style: TextStyle(
                                                        color:
                                                            entry.endTime !=
                                                                null
                                                            ? a11y.primaryColor
                                                            : a11y.secondaryText,
                                                        fontSize: 12,
                                                        decoration:
                                                            entry.endTime !=
                                                                null
                                                            ? TextDecoration
                                                                  .underline
                                                            : null,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                TextSpan(
                                                  text:
                                                      ' · ${_formatDuration(entry.startTime, entry.endTime)}',
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${entry.startTime.toLocal().day}/${entry.startTime.toLocal().month}/${entry.startTime.toLocal().year} to ${entry.endTime!.toLocal().day}/${entry.endTime!.toLocal().month}/${entry.endTime!.toLocal().year}',
                                          style: TextStyle(
                                            color: a11y.secondaryText,
                                            fontSize: 12,
                                          ),
                                        ),
                                        if (entry.isMainFronter)
                                          Text(
                                            'Main fronter',
                                            style: TextStyle(
                                              color: a11y.primaryColor,
                                            ),
                                          ),
                                        if (entry.status?.isNotEmpty == true)
                                          Text(
                                            entry.status!,
                                            style: TextStyle(
                                              color: a11y.primaryText,
                                            ),
                                          ),
                                        if (entry.notes?.isNotEmpty == true)
                                          ExpansionTile(
                                            tilePadding: EdgeInsets.zero,
                                            title: Text(
                                              'Notes',
                                              style: TextStyle(
                                                color: a11y.primaryText,
                                              ),
                                            ),
                                            children: [
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: SelectableText(
                                                  entry.notes!,
                                                  style: TextStyle(
                                                    color: a11y.secondaryText,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        TextButton.icon(
                                          onPressed: _selectMode
                                              ? null
                                              : () => showPastFrontSheet(
                                                  context,
                                                  entry: entry,
                                                ),
                                          icon: const Icon(Icons.edit_outlined),
                                          label: const Text('Edit session'),
                                        ),
                                        if (hasMoodEnergy) ...[
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              if (entry.mood != null) ...[
                                                const Text(
                                                  '😊 ',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                  ),
                                                ),
                                                _dotRow(
                                                  entry.mood,
                                                  a11y.primaryColor,
                                                ),
                                                const SizedBox(width: 10),
                                              ],
                                              if (entry.energy != null) ...[
                                                const Text(
                                                  '⚡ ',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                  ),
                                                ),
                                                _dotRow(
                                                  entry.energy,
                                                  const Color(0xFF3498DB),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      if (hasMore)
                        OutlinedButton(
                          onPressed: () => setState(() => _historyLimit += 50),
                          child: const Text('Load older entries'),
                        ),
                    ],
                  );
                },
              );
            },
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, AccessibilityService a11y) => Text(
    title,
    style: TextStyle(
      color: a11y.primaryColor,
      fontWeight: FontWeight.w800,
      fontSize: 13,
      letterSpacing: 1.2,
    ),
  );
}

class FrontSwitchModal extends StatefulWidget {
  final List<int> preselectedIds;
  const FrontSwitchModal({super.key, this.preselectedIds = const <int>[]});

  @override
  State<FrontSwitchModal> createState() => _FrontSwitchModalState();
}

class _FrontSwitchModalState extends State<FrontSwitchModal> {
  List<FrontEntry>? _originalFront;
  String? _saveError;
  DateTime? _newFrontStart;
  List<int> _selectedAlterIds = [];
  int? _mainFronterId;
  String? _status;
  final Map<int, String> _memberStatuses = {};
  int _mood = 3;
  int _energy = 3;
  bool _trackMood = true;
  final _notesController = TextEditingController();
  final _alterSearchController = TextEditingController();
  String _alterSearch = '';

  static const _defaultStatuses = [
    'main front',
    'co-front',
    'co-conscious',
    'background',
    'switching',
  ];
  static const _prefsKey = 'custom_front_statuses';

  List<String> _statusOptions = List.from(_defaultStatuses);

  @override
  void initState() {
    super.initState();
    _loadCurrentFront();
  }

  Future<void> _loadCurrentFront() async {
    setState(() => _saveError = null);
    try {
      final current = await FrontingService(db).active(1);
      final prefs = await SharedPreferences.getInstance();
      final custom = prefs.getStringList(_prefsKey) ?? <String>[];
      if (!mounted) return;
      setState(() {
        _originalFront = current;
        _statusOptions = [..._defaultStatuses, ...custom];
        _selectedAlterIds = widget.preselectedIds.isNotEmpty
            ? widget.preselectedIds.toSet().toList()
            : current.map((e) => e.alterId).toSet().toList();
        _mainFronterId = current
            .where(
              (e) => e.isMainFronter && _selectedAlterIds.contains(e.alterId),
            )
            .firstOrNull
            ?.alterId;
        if (_selectedAlterIds.length == 1) {
          _mainFronterId = _selectedAlterIds.single;
        }
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _saveError = 'Unable to load the current front. Please retry.',
        );
      }
    }
  }

  Future<void> _addCustomStatus(String label) async {
    final prefs = await SharedPreferences.getInstance();
    final custom = prefs.getStringList(_prefsKey) ?? [];
    if (!custom.contains(label) && !_defaultStatuses.contains(label)) {
      custom.add(label);
      await prefs.setStringList(_prefsKey, custom);
    }
    if (mounted) {
      setState(() {
        _statusOptions = [..._defaultStatuses, ...custom];
      });
    }
  }

  Future<void> _removeCustomStatus(String label) async {
    final prefs = await SharedPreferences.getInstance();
    final custom = prefs.getStringList(_prefsKey) ?? [];
    custom.remove(label);
    await prefs.setStringList(_prefsKey, custom);
    if (mounted) {
      setState(() {
        _statusOptions = [..._defaultStatuses, ...custom];
        if (_status == label) _status = null;
      });
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _alterSearchController.dispose();
    super.dispose();
  }

  Future<List<Alter>> _getAlters() async {
    return (db.select(db.alters)
          ..where(
            (a) => Expression.and([
              Expression.or([
                a.isArchived.equals(false),
                a.alterId.isIn(
                  _originalFront?.map((e) => e.alterId).toList() ?? <int>[],
                ),
              ]),
              a.systemId.equals(1),
            ]),
          )
          ..orderBy([(a) => OrderingTerm.asc(a.name)]))
        .get();
  }

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  bool _isSwitching = false;

  Future<void> _pickStartTime() async {
    final now = DateTime.now();
    final initial = _newFrontStart ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    setState(
      () => _newFrontStart = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _switchFront() async {
    if (_originalFront == null || _isSwitching) return;
    setState(() {
      _isSwitching = true;
      _saveError = null;
    });
    try {
      if (_selectedAlterIds.isEmpty) {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('End all current fronts?'),
            content: const Text(
              'Their sessions will finish now and remain in front history.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('End all fronts'),
              ),
            ],
          ),
        );
        if (confirmed != true || !mounted) return;
      }
      await FrontingService(db).setFront(
        systemId: 1,
        expected: _originalFront!,
        selectedIds: _selectedAlterIds.toSet(),
        mainFronterId: _selectedAlterIds.length == 1
            ? _selectedAlterIds.single
            : _mainFronterId,
        startTime: _newFrontStart,
        status: _status,
        memberStatuses: {
          for (final id in _selectedAlterIds)
            if (_memberStatuses.containsKey(id)) id: _memberStatuses[id]!,
        },
        notes: _notesController.text,
        mood: _trackMood ? _mood : null,
        energy: _trackMood ? _energy : null,
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(
          () => _saveError = error is FormatException
              ? error.message
              : 'Unable to save the front. Nothing was changed. Please retry.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSwitching = false);
    }
  }

  Widget _sliderRow({
    required String label,
    required String emoji,
    required int value,
    required Color colour,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$emoji  $label',
                style: const TextStyle(color: Color(0xFF888888), fontSize: 13),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colour.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$value / 5',
                style: TextStyle(
                  color: colour,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: colour,
            inactiveTrackColor: colour.withValues(alpha: 0.15),
            thumbColor: colour,
            overlayColor: colour.withValues(alpha: 0.1),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          ),
          child: Slider(
            value: value.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    if (_originalFront == null) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _saveError == null
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_saveError!),
                    TextButton(
                      onPressed: _loadCurrentFront,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
        ),
      );
    }
    return PopScope(
      canPop: !_isSwitching,
      child: AbsorbPointer(
        absorbing: _isSwitching,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Switch Front',
                  style: TextStyle(
                    color: a11y.primaryText,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                // Header row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Select who is fronting now',
                        style: TextStyle(color: a11y.secondaryText),
                      ),
                    ),
                    if (_selectedAlterIds.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: a11y.primaryColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: a11y.primaryColor.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          '${_selectedAlterIds.length} selected',
                          style: TextStyle(
                            color: a11y.primaryColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                Text(
                  'Members who stay selected keep their timers, notes, mood, and energy. '
                  'The details below apply only to members starting a new front. '
                  'Use the status button beside a selected member to set their own labels.',
                  style: TextStyle(color: a11y.secondaryText),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.schedule, color: a11y.primaryColor),
                  title: const Text('New fronts start'),
                  subtitle: Text(
                    _newFrontStart == null
                        ? 'Now'
                        : '${_newFrontStart!.day}/${_newFrontStart!.month}/${_newFrontStart!.year} ${TimeOfDay.fromDateTime(_newFrontStart!).format(context)}',
                  ),
                  onTap: _isSwitching ? null : _pickStartTime,
                  trailing: _newFrontStart == null
                      ? const Icon(Icons.edit_outlined)
                      : IconButton(
                          tooltip: 'Use current time',
                          onPressed: _isSwitching
                              ? null
                              : () => setState(() => _newFrontStart = null),
                          icon: const Icon(Icons.restore),
                        ),
                ),
                Text(
                  'Only new sessions use this time. Members leaving front finish now.',
                  style: TextStyle(color: a11y.secondaryText),
                ),
                const SizedBox(height: 12),
                // Search bar
                TextField(
                  controller: _alterSearchController,
                  onChanged: (v) => setState(() => _alterSearch = v),
                  style: TextStyle(color: a11y.primaryText),
                  decoration: InputDecoration(
                    hintText: 'Search members...',
                    hintStyle: TextStyle(color: a11y.secondaryText),
                    prefixIcon: Icon(Icons.search, color: a11y.secondaryText),
                    suffixIcon: _alterSearch.isNotEmpty
                        ? IconButton(
                            icon: Icon(
                              Icons.clear,
                              color: a11y.secondaryText,
                              size: 18,
                            ),
                            onPressed: () => setState(() {
                              _alterSearch = '';
                              _alterSearchController.clear();
                            }),
                          )
                        : null,
                    filled: true,
                    fillColor: a11y.cardBackground2,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: a11y.primaryColor),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
                const SizedBox(height: 8),

                FutureBuilder<List<Alter>>(
                  future: _getAlters(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: a11y.primaryColor,
                        ),
                      );
                    }
                    final alters = snapshot.data!;
                    final filtered = _alterSearch.isEmpty
                        ? alters
                        : alters
                              .where(
                                (a) =>
                                    (a.displayName ?? a.name)
                                        .toLowerCase()
                                        .contains(_alterSearch.toLowerCase()) ||
                                    a.name.toLowerCase().contains(
                                      _alterSearch.toLowerCase(),
                                    ),
                              )
                              .toList();
                    final allSelected =
                        filtered.isNotEmpty &&
                        filtered.every(
                          (a) => _selectedAlterIds.contains(a.alterId),
                        );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            TextButton.icon(
                              onPressed: () => setState(() {
                                if (allSelected) {
                                  for (final a in filtered) {
                                    _selectedAlterIds.remove(a.alterId);
                                    if (_mainFronterId == a.alterId)
                                      _mainFronterId = null;
                                  }
                                } else {
                                  for (final a in filtered) {
                                    if (!_selectedAlterIds.contains(
                                      a.alterId,
                                    )) {
                                      _selectedAlterIds.add(a.alterId);
                                    }
                                  }
                                  _mainFronterId ??=
                                      _selectedAlterIds.firstOrNull;
                                }
                              }),
                              icon: Icon(
                                allSelected ? Icons.deselect : Icons.select_all,
                                size: 16,
                                color: a11y.primaryColor,
                              ),
                              label: Text(
                                allSelected ? 'Deselect All' : 'Select All',
                                style: TextStyle(
                                  color: a11y.primaryColor,
                                  fontSize: 13,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                minimumSize: Size.zero,
                              ),
                            ),
                            Text(
                              '· ${alters.length} alters total',
                              style: TextStyle(
                                color: a11y.secondaryText,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 260),
                          child: filtered.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    'No members found.',
                                    style: TextStyle(color: a11y.secondaryText),
                                  ),
                                )
                              : ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: filtered.length,
                                  itemBuilder: (context, idx) {
                                    final alter = filtered[idx];
                                    final isSelected = _selectedAlterIds
                                        .contains(alter.alterId);
                                    final colour = _parseColour(alter.colour);
                                    ImageProvider? avatarImg;
                                    if (alter.avatarPath != null &&
                                        File(alter.avatarPath!).existsSync()) {
                                      avatarImg = FileImage(
                                        File(alter.avatarPath!),
                                      );
                                    } else if (alter.avatarUrl != null &&
                                        alter.avatarUrl!.isNotEmpty) {
                                      avatarImg = NetworkImage(
                                        alter.avatarUrl!,
                                      );
                                    }
                                    return ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 2,
                                          ),
                                      dense: true,
                                      onTap: () => setState(() {
                                        if (isSelected) {
                                          _selectedAlterIds.remove(
                                            alter.alterId,
                                          );
                                          if (_mainFronterId == alter.alterId)
                                            _mainFronterId = null;
                                        } else {
                                          _selectedAlterIds.add(alter.alterId);
                                          if (_selectedAlterIds.length == 1)
                                            _mainFronterId = alter.alterId;
                                        }
                                      }),
                                      leading: CircleAvatar(
                                        radius: 16,
                                        backgroundColor: colour,
                                        backgroundImage: avatarImg,
                                        child: avatarImg == null
                                            ? Text(
                                                alter.name[0].toUpperCase(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              )
                                            : null,
                                      ),
                                      title: Text(
                                        alter.displayName ?? alter.name,
                                        style: TextStyle(
                                          color: isSelected
                                              ? colour
                                              : a11y.primaryText,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.normal,
                                        ),
                                      ),
                                      subtitle:
                                          _memberStatuses.containsKey(
                                                alter.alterId,
                                              ) ||
                                              alter.pronouns != null
                                          ? Text(
                                              [
                                                if (alter.pronouns != null)
                                                  alter.pronouns!,
                                                if (_memberStatuses.containsKey(
                                                  alter.alterId,
                                                ))
                                                  _memberStatuses[alter
                                                              .alterId]!
                                                          .isEmpty
                                                      ? 'No status labels'
                                                      : _memberStatuses[alter
                                                            .alterId]!,
                                              ].join('\n'),
                                              style: TextStyle(
                                                color: a11y.secondaryText,
                                                fontSize: 11,
                                              ),
                                            )
                                          : null,
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (isSelected)
                                            IconButton(
                                              tooltip: 'Set member statuses',
                                              icon: const Icon(
                                                Icons.label_outline,
                                              ),
                                              onPressed: () async {
                                                final existing = _originalFront
                                                    ?.where(
                                                      (f) =>
                                                          f.alterId ==
                                                          alter.alterId,
                                                    )
                                                    .firstOrNull;
                                                final result =
                                                    await showDialog<String>(
                                                      context: context,
                                                      builder: (_) =>
                                                          StatusLabelsDialog(
                                                            initial:
                                                                _memberStatuses[alter
                                                                    .alterId] ??
                                                                existing
                                                                    ?.status ??
                                                                _status ??
                                                                '',
                                                            suggestions:
                                                                _statusOptions,
                                                            memberName:
                                                                alter
                                                                    .displayName ??
                                                                alter.name,
                                                          ),
                                                    );
                                                if (result != null && mounted)
                                                  setState(
                                                    () =>
                                                        _memberStatuses[alter
                                                                .alterId] =
                                                            result,
                                                  );
                                              },
                                            ),
                                          if (isSelected &&
                                              _selectedAlterIds.length > 1)
                                            GestureDetector(
                                              onTap: () => setState(
                                                () => _mainFronterId =
                                                    alter.alterId,
                                              ),
                                              child: Icon(
                                                Icons.star,
                                                size: 16,
                                                color:
                                                    _mainFronterId ==
                                                        alter.alterId
                                                    ? const Color(0xFFFFAA26)
                                                    : a11y.dividerColor,
                                              ),
                                            ),
                                          const SizedBox(width: 8),
                                          Icon(
                                            isSelected
                                                ? Icons.check_circle
                                                : Icons.circle_outlined,
                                            color: isSelected
                                                ? colour
                                                : a11y.dividerColor,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  },
                ),
                if (_selectedAlterIds.length > 1) ...[
                  const SizedBox(height: 8),
                  Text(
                    '⭐ Tap the star to set main fronter',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
                ],

                const SizedBox(height: 16),

                Text('Status', style: TextStyle(color: a11y.secondaryText)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ..._statusOptions.map((s) {
                      final isSelected = StatusLabels.parse(
                        _status,
                      ).contains(s);
                      final isCustom = !_defaultStatuses.contains(s);
                      return GestureDetector(
                        onLongPress: isCustom
                            ? () => _removeCustomStatus(s)
                            : null,
                        child: ChoiceChip(
                          label: Text(s),
                          selected: isSelected,
                          onSelected: (_) => setState(
                            () => _status = StatusLabels.toggle(_status, s),
                          ),
                          selectedColor: a11y.primaryColor,
                          backgroundColor: a11y.cardBackground2,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : a11y.secondaryText,
                          ),
                        ),
                      );
                    }),
                    // + Add custom status chip
                    GestureDetector(
                      onTap: () async {
                        final ctrl = TextEditingController();
                        final result = await showDialog<String>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: a11y.cardBackground,
                            title: Text(
                              'Add Custom Status',
                              style: TextStyle(color: a11y.primaryText),
                            ),
                            content: TextField(
                              controller: ctrl,
                              autofocus: true,
                              style: TextStyle(color: a11y.primaryText),
                              decoration: InputDecoration(
                                hintText: 'e.g. dormant, passive...',
                                hintStyle: TextStyle(color: a11y.secondaryText),
                                filled: true,
                                fillColor: a11y.cardBackground2,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(color: a11y.secondaryText),
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(ctx, ctrl.text.trim()),
                                child: Text(
                                  'Add',
                                  style: TextStyle(color: a11y.primaryColor),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (result != null && result.isNotEmpty) {
                          await _addCustomStatus(result);
                          setState(() => _status = result);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: a11y.cardBackground2,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: a11y.primaryColor.withValues(alpha: 0.4),
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add, color: a11y.primaryColor, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              'Custom',
                              style: TextStyle(
                                color: a11y.primaryColor,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Long-press a custom label to remove it',
                  style: TextStyle(color: a11y.secondaryText, fontSize: 11),
                ),

                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Track Mood & Energy',
                        style: TextStyle(
                          color: a11y.primaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Switch(
                      value: _trackMood,
                      activeColor: a11y.primaryColor,
                      onChanged: (v) => setState(() => _trackMood = v),
                    ),
                  ],
                ),

                if (_trackMood) ...[
                  _sliderRow(
                    label: 'Mood',
                    emoji: '😊',
                    value: _mood,
                    colour: a11y.primaryColor,
                    onChanged: (v) => setState(() => _mood = v),
                  ),

                  _sliderRow(
                    label: 'Energy',
                    emoji: '⚡',
                    value: _energy,
                    colour: const Color(0xFF3498DB),
                    onChanged: (v) => setState(() => _energy = v),
                  ),
                ],

                const SizedBox(height: 8),

                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  style: TextStyle(color: a11y.primaryText),
                  decoration: InputDecoration(
                    labelText: 'Notes (optional)',
                    labelStyle: TextStyle(color: a11y.secondaryText),
                    filled: true,
                    fillColor: a11y.cardBackground2,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: a11y.primaryColor),
                    ),
                  ),
                ),

                if (_saveError != null) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _saveError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed:
                        (_isSwitching ||
                            (_selectedAlterIds.isEmpty &&
                                _originalFront!.isEmpty))
                        ? null
                        : _switchFront,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: a11y.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _isSwitching ? 'Saving...' : 'Save front',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
