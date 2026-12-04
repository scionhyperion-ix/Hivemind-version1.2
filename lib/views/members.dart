import '../widgets/delete_action_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/member_search_service.dart';
import 'dart:async';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value, Expression;
import '../database/database.dart';
import '../main.dart';
import '../services/custom_field_service.dart';
import 'alter_profile.dart';
import 'fronting.dart';
import 'alter_templates.dart';
import '../widgets/colour_picker.dart';
import '../widgets/markdown_renderer.dart';
import '../widgets/text_template_picker.dart';
import 'package:provider/provider.dart';
import '../services/accessibility_service.dart';
import 'package:flutter/gestures.dart';

enum MemberSort { displayAZ, nameAZ, lastFronted, dateNewest, dateOldest }

class MembersPage extends StatefulWidget {
  const MembersPage({super.key});

  @override
  State<MembersPage> createState() => MembersPageState();
}

class MembersPageState extends State<MembersPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _search = '';
  Set<int> _filterTagIds = {};
  bool _includePrivateFields = false;
  bool _reloadRequested = false;
  int _listGeneration = 0;
  String? _loadError;
  final List<StreamSubscription> _filterSubscriptions = [];
  Timer? _searchDebounce;

  bool _selectionMode = false;
  final Set<int> _selectedIds = {};
  MemberSort _sort = MemberSort.displayAZ;
  bool _showFrontingSection = true;
  Map<int, DateTime> _lastFrontCache = {};

  // ── Infinite scroll state ─────────────────────────────────────────────────
  static const int _pageSize = 20;
  List<Alter> _alters = [];
  List<Alter> _allSorted = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _totalCount = 0;

  // ── Fronting ──────────────────────────────────────────────────────────────
  StreamSubscription<Set<int>>? _frontingIdsSub;
  Set<int> _frontingIds = {};
  bool _pageVisible = true;

  // ── DB change listener ────────────────────────────────────────────────────
  StreamSubscription<List<Alter>>? _changeListenerSub;

  @override
  void initState() {
    super.initState();
    _loadListPreferences();
    _refreshLastFrontCache();
    _subscribeStreams();
    for (final stream in [
      db.select(db.customFields).watch(),
      db.select(db.alterTags).watch(),
      db.select(db.tags).watch(),
    ]) {
      _filterSubscriptions.add(
        stream.listen((_) {
          if (mounted && _pageVisible) _loadInitial();
        }),
      );
    }
    _scrollController.addListener(_onScroll);
    _loadInitial();
  }

  @override
  void dispose() {
    for (final subscription in _filterSubscriptions) {
      subscription.cancel();
    }
    _searchController.dispose();
    _scrollController.dispose();
    _searchDebounce?.cancel();
    _frontingIdsSub?.cancel();
    _changeListenerSub?.cancel();
    super.dispose();
  }

  Future<void> _loadListPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _sort =
          MemberSort.values
              .where((sort) => sort.name == prefs.getString('members_sort'))
              .firstOrNull ??
          MemberSort.displayAZ;
      _showFrontingSection = prefs.getBool('members_show_fronting') ?? true;
    });
    _loadInitial();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        !_isLoadingMore &&
        _hasMore) {
      _loadMore();
    }
  }

  void _subscribeStreams() {
    _frontingIdsSub = _frontingIdsStream.listen((data) {
      if (!_pageVisible) return;
      if (mounted) {
        setState(() => _frontingIds = data);
        _loadInitial();
      }
    });

    final a11y = AccessibilityService.instance;
    _changeListenerSub =
        (db.select(db.alters)
              ..where(
                (a) => a11y.hideSubsystemMembers
                    ? Expression.and([
                        a.isArchived.equals(false),
                        a.subsystemId.isNull(),
                      ])
                    : a.isArchived.equals(false),
              )
              ..limit(1))
            .watch()
            .distinct()
            .listen((_) {
              if (!_pageVisible) return;
              Future.delayed(const Duration(milliseconds: 400), () {
                if (mounted && _pageVisible) _loadInitial();
              });
            });
  }

  Stream<Set<int>> get _frontingIdsStream =>
      (db.select(db.frontEntries)..where((f) => f.endTime.isNull()))
          .watch()
          .map((entries) => entries.map((e) => e.alterId).toSet());

  Future<void> _loadInitial() async {
    if (_isLoading) {
      _reloadRequested = true;
      return;
    }
    if (!mounted) return;
    _listGeneration++;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final sorted = await _buildSortedList();
      if (!mounted) return;
      setState(() {
        _allSorted = sorted;
        _alters = sorted.take(_pageSize).toList();
        _totalCount = sorted.length;
        _hasMore = sorted.length > _pageSize;
      });
    } catch (_) {
      if (mounted)
        setState(() => _loadError = 'Unable to load members. Please retry.');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
        if (_reloadRequested) {
          _reloadRequested = false;
          _loadInitial();
        }
      }
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) return;
    if (mounted) setState(() => _isLoadingMore = true);

    final generation = _listGeneration;
    final nextStart = _alters.length;
    final slice = _allSorted.skip(nextStart).take(_pageSize).toList();

    await Future.delayed(const Duration(milliseconds: 50));
    if (!mounted) return;
    if (generation != _listGeneration) {
      setState(() => _isLoadingMore = false);
      return;
    }
    setState(() {
      _alters = [..._alters, ...slice];
      _hasMore = _alters.length < _allSorted.length;
      _isLoadingMore = false;
    });
  }

  Future<List<Alter>> _buildSortedList() async {
    final a11y = AccessibilityService.instance;

    final q = db.select(db.alters)
      ..where(
        (a) => a11y.hideSubsystemMembers
            ? Expression.and([
                a.isArchived.equals(false),
                a.subsystemId.isNull(),
              ])
            : a.isArchived.equals(false),
      );
    var rows = await q.get();

    rows = await MemberSearchService(db).filter(
      rows,
      query: _search,
      tagIds: Set.of(_filterTagIds),
      includePrivate: _includePrivateFields,
    );

    switch (_sort) {
      case MemberSort.displayAZ:
        rows.sort(
          (a, b) => (a.displayName ?? a.name).toLowerCase().compareTo(
            (b.displayName ?? b.name).toLowerCase(),
          ),
        );
        break;
      case MemberSort.nameAZ:
        rows.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
      case MemberSort.dateNewest:
        rows.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case MemberSort.dateOldest:
        rows.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case MemberSort.lastFronted:
        rows.sort((a, b) {
          final at = _lastFrontCache[a.alterId];
          final bt = _lastFrontCache[b.alterId];
          if (at == null && bt == null) return 0;
          if (at == null) return 1;
          if (bt == null) return -1;
          return bt.compareTo(at);
        });
        break;
    }

    return [
      ...rows.where((a) => a.isPinned),
      ...rows.where((a) => !a.isPinned),
    ];
  }

  Future<void> _showFilters() async {
    final tags = await (db.select(
      db.tags,
    )..where((t) => t.systemId.equals(1))).get();
    tags.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    if (!mounted) return;
    final selected = Set<int>.of(_filterTagIds);
    var includePrivate = _includePrivateFields;
    final apply = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Filter members'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Match all selected tags. Search also checks custom-field values.',
                  ),
                  if (tags.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('No tags yet.'),
                    ),
                  for (final tag in tags)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(tag.name),
                      value: selected.contains(tag.tagId),
                      onChanged: (value) => refresh(() {
                        if (value == true) {
                          selected.add(tag.tagId);
                        } else {
                          selected.remove(tag.tagId);
                        }
                      }),
                    ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Include private custom fields'),
                    value: includePrivate,
                    onChanged: (value) =>
                        refresh(() => includePrivate = value ?? false),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => refresh(() {
                selected.clear();
                includePrivate = false;
              }),
              child: const Text('Reset filters'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
    if (apply == true && mounted) {
      setState(() {
        _filterTagIds = selected;
        _includePrivateFields = includePrivate;
        _selectedIds.clear();
      });
      _loadInitial();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() => _search = value);
        _loadInitial();
      }
    });
  }

  Future<void> _refreshLastFrontCache() async {
    final entries = await db.select(db.frontEntries).get();
    final Map<int, DateTime> cache = {};
    for (final e in entries) {
      final existing = cache[e.alterId];
      if (existing == null || e.startTime.isAfter(existing)) {
        cache[e.alterId] = e.startTime;
      }
    }
    if (mounted) {
      setState(() => _lastFrontCache = cache);
      if (_sort == MemberSort.lastFronted) _loadInitial();
    }
  }

  void setPageVisible(bool visible) {
    if (_pageVisible == visible) return;
    _pageVisible = visible;
    if (visible) {
      _frontingIdsSub?.cancel();
      _changeListenerSub?.cancel();
      _subscribeStreams();
      _loadInitial();
    }
  }

  bool get selectionMode => _selectionMode;
  void enterSelectionMode() => setState(() => _selectionMode = true);
  void exitSelectionMode() => _exitSelectionMode();

  void _enterSelectionMode(int alterId) {
    setState(() {
      _selectionMode = true;
      _selectedIds.add(alterId);
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _selectionMode = false;
      _selectedIds.clear();
    });
  }

  void _toggleSelection(int alterId) {
    setState(() {
      if (_selectedIds.contains(alterId)) {
        _selectedIds.remove(alterId);
        if (_selectedIds.isEmpty) _selectionMode = false;
      } else {
        _selectedIds.add(alterId);
      }
    });
  }

  void _selectAll(List<Alter> alters) {
    setState(() => _selectedIds.addAll(alters.map((a) => a.alterId)));
  }

  Future<void> _bulkFront(AccessibilityService a11y) async {
    final ids = _selectedIds.toList();
    _exitSelectionMode();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => FrontSwitchModal(preselectedIds: ids),
    );
  }

  Future<void> _bulkArchive(AccessibilityService a11y) async {
    final confirm = await _confirmDialog(
      a11y: a11y,
      title: 'Archive ${_selectedIds.length} members?',
      message:
          'They will be moved to the archive and hidden from the member list.',
      confirmLabel: 'Archive',
      confirmColour: const Color(0xFFFFAA26),
    );
    if (!confirm) return;
    await (db.update(db.alters)
          ..where((a) => a.alterId.isIn(_selectedIds.toList())))
        .write(const AltersCompanion(isArchived: Value(true)));
    _exitSelectionMode();
  }

  Future<void> _bulkDelete(AccessibilityService a11y) async {
    final confirm = await _confirmDialog(
      a11y: a11y,
      title: 'Delete ${_selectedIds.length} members?',
      message:
          'This cannot be undone. All data for these members will be permanently deleted.',
      confirmLabel: 'Delete',
      confirmColour: const Color(0xFFFF6B6B),
    );
    if (!confirm) return;
    await (db.delete(
      db.alters,
    )..where((a) => a.alterId.isIn(_selectedIds.toList()))).go();
    _exitSelectionMode();
  }

  Future<void> _bulkTag(
    List<Alter> allAlters,
    AccessibilityService a11y,
  ) async {
    final tags = await (db.select(
      db.tags,
    )..where((t) => t.systemId.equals(1))).get();
    if (tags.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No tags yet, create some in the Tags page first.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final Set<int> pickedTagIds = {};
    if (!mounted) return;
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: a11y.cardBackground,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Consumer<AccessibilityService>(
        builder: (context, a11y, _) => StatefulBuilder(
          builder: (context, setSheet) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.5,
            minChildSize: 0.35,
            maxChildSize: 0.85,
            builder: (context, scrollController) => SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add tags to ${_selectedIds.length} members',
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: tags.map((tag) {
                      final isSelected = pickedTagIds.contains(tag.tagId);
                      final colour = _parseColour(tag.colour);
                      return GestureDetector(
                        onTap: () => setSheet(() {
                          if (isSelected) {
                            pickedTagIds.remove(tag.tagId);
                          } else {
                            pickedTagIds.add(tag.tagId);
                          }
                        }),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colour.withValues(alpha: 0.3)
                                : a11y.cardBackground2,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? colour : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            tag.name,
                            style: TextStyle(
                              color: isSelected ? colour : a11y.secondaryText,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: pickedTagIds.isEmpty
                          ? null
                          : () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: a11y.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        pickedTagIds.isEmpty
                            ? 'Select tags above'
                            : 'Add ${pickedTagIds.length} tag(s) to ${_selectedIds.length} members',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (confirmed != true || pickedTagIds.isEmpty) return;
    for (final alterId in _selectedIds) {
      for (final tagId in pickedTagIds) {
        await db
            .into(db.alterTags)
            .insertOnConflictUpdate(
              AlterTagsCompanion(alterId: Value(alterId), tagId: Value(tagId)),
            );
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Added ${pickedTagIds.length} tag(s) to ${_selectedIds.length} members.',
        ),
        backgroundColor: const Color(0xFF2ECC71),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    _exitSelectionMode();
  }

  Future<bool> _confirmDialog({
    required AccessibilityService a11y,
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColour,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => Consumer<AccessibilityService>(
        builder: (context, a11y, _) => AlertDialog(
          backgroundColor: a11y.cardBackground,
          title: Text(title, style: TextStyle(color: a11y.primaryText)),
          content: Text(message, style: TextStyle(color: a11y.secondaryText)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: a11y.secondaryText),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(confirmLabel, style: TextStyle(color: confirmColour)),
            ),
          ],
        ),
      ),
    );
    return result ?? false;
  }

  Future<void> _showSortSheet(AccessibilityService a11y) async {
    var sort = _sort;
    var showFronting = _showFrontingSection;
    final apply = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('Member list settings'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Your choices are saved for next time. Pinned members appear first and on the dashboard.',
                  ),
                  for (final option in [
                    (MemberSort.displayAZ, 'Display name (A–Z)'),
                    (MemberSort.nameAZ, 'Name (A–Z)'),
                    (MemberSort.lastFronted, 'Last fronted'),
                    (MemberSort.dateNewest, 'Date added (newest)'),
                    (MemberSort.dateOldest, 'Date added (oldest)'),
                  ])
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(option.$2),
                      trailing: sort == option.$1
                          ? Icon(Icons.check, color: a11y.primaryColor)
                          : null,
                      onTap: () => refresh(() => sort = option.$1),
                    ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show fronting section'),
                    value: showFronting,
                    onChanged: (value) => refresh(() => showFronting = value),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (apply != true || !mounted) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('members_sort', sort.name);
    await prefs.setBool('members_show_fronting', showFronting);
    if (!mounted) return;
    setState(() {
      _sort = sort;
      _showFrontingSection = showFronting;
    });
    _loadInitial();
  }

  void _quickFront(Alter alter, AccessibilityService a11y) async {
    final existing =
        await (db.select(db.frontEntries)..where(
              (f) => Expression.and([
                f.alterId.equals(alter.alterId),
                f.endTime.isNull(),
              ]),
            ))
            .getSingleOrNull();

    if (existing != null) {
      await (db.update(db.frontEntries)
            ..where((f) => f.entryId.equals(existing.entryId)))
          .write(FrontEntriesCompanion(endTime: Value(DateTime.now())));
      return;
    }

    if (!mounted) return;
    String? selectedStatus;
    bool trackMoodEnergy = false;
    int? selectedMoodLevel;
    int? selectedEnergy;
    bool isMainFronter = false;
    final notesController = TextEditingController();
    final customStatusController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => Consumer<AccessibilityService>(
        builder: (context, a11y, _) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            backgroundColor: a11y.cardBackground,
            title: Text(
              'Front as ${alter.displayName ?? alter.name}',
              style: TextStyle(color: a11y.primaryText, fontSize: 16),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Status',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        [
                          'co-front',
                          'co-conscious',
                          'background',
                          'switching',
                        ].map((s) {
                          final selected = selectedStatus == s;
                          return GestureDetector(
                            onTap: () => setDialogState(() {
                              selectedStatus = selected ? null : s;
                              if (!selected) customStatusController.clear();
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? a11y.primaryColor
                                    : a11y.cardBackground2,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                s,
                                style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : a11y.secondaryText,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: customStatusController,
                    style: TextStyle(color: a11y.primaryText, fontSize: 13),
                    onChanged: (v) => setDialogState(
                      () => selectedStatus = v.trim().isEmpty ? null : v.trim(),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Or type a custom status…',
                      hintStyle: TextStyle(
                        color: a11y.secondaryText.withValues(alpha: 0.5),
                        fontSize: 13,
                      ),
                      filled: true,
                      fillColor: a11y.cardBackground2,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Text('😊', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Track Mood & Energy',
                          style: TextStyle(
                            color: a11y.primaryText,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Switch(
                        value: trackMoodEnergy,
                        onChanged: (v) =>
                            setDialogState(() => trackMoodEnergy = v),
                        activeColor: a11y.primaryColor,
                      ),
                    ],
                  ),
                  if (trackMoodEnergy) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text('😊', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 8),
                        Text(
                          'Mood',
                          style: TextStyle(
                            color: a11y.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: a11y.primaryColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${selectedMoodLevel ?? 3} / 5',
                            style: TextStyle(
                              color: a11y.primaryColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: a11y.primaryColor,
                        inactiveTrackColor: a11y.cardBackground2,
                        thumbColor: a11y.primaryColor,
                        overlayColor: a11y.primaryColor.withValues(alpha: 0.15),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: (selectedMoodLevel ?? 3).toDouble(),
                        min: 1,
                        max: 5,
                        divisions: 4,
                        onChanged: (v) =>
                            setDialogState(() => selectedMoodLevel = v.round()),
                      ),
                    ),
                    Row(
                      children: [
                        const Text('⚡', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 8),
                        Text(
                          'Energy',
                          style: TextStyle(
                            color: a11y.secondaryText,
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: a11y.primaryColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${selectedEnergy ?? 3} / 5',
                            style: TextStyle(
                              color: a11y.primaryColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: a11y.primaryColor,
                        inactiveTrackColor: a11y.cardBackground2,
                        thumbColor: a11y.primaryColor,
                        overlayColor: a11y.primaryColor.withValues(alpha: 0.15),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: (selectedEnergy ?? 3).toDouble(),
                        min: 1,
                        max: 5,
                        divisions: 4,
                        onChanged: (v) =>
                            setDialogState(() => selectedEnergy = v.round()),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextField(
                    controller: notesController,
                    style: TextStyle(color: a11y.primaryText),
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Notes (optional)',
                      hintStyle: TextStyle(
                        color: a11y.secondaryText.withValues(alpha: 0.6),
                      ),
                      filled: true,
                      fillColor: a11y.cardBackground2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        color: const Color(0xFFFFAA26),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Set as main fronter',
                          style: TextStyle(
                            color: a11y.primaryText,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Switch(
                        value: isMainFronter,
                        onChanged: (v) => setDialogState(() {
                          isMainFronter = v;
                          if (v) {
                            selectedStatus = 'main front';
                            customStatusController.clear();
                          } else if (selectedStatus == 'main front') {
                            selectedStatus = null;
                          }
                        }),
                        activeThumbColor: const Color(0xFFFFAA26),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: a11y.secondaryText),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final parts = <String>[];
                  if (trackMoodEnergy) {
                    if (selectedMoodLevel != null)
                      parts.add('Mood: $selectedMoodLevel/5');
                    if (selectedEnergy != null)
                      parts.add('Energy: $selectedEnergy/5');
                  }
                  final typed = notesController.text.trim();
                  if (typed.isNotEmpty) parts.add(typed);
                  await db
                      .into(db.frontEntries)
                      .insert(
                        FrontEntriesCompanion(
                          systemId: const Value(1),
                          alterId: Value(alter.alterId),
                          startTime: Value(DateTime.now()),
                          isMainFronter: Value(isMainFronter),
                          status: Value(selectedStatus),
                          mood: Value(
                            trackMoodEnergy ? (selectedMoodLevel ?? 3) : null,
                          ),
                          energy: Value(
                            trackMoodEnergy ? (selectedEnergy ?? 3) : null,
                          ),
                          notes: Value(
                            notesController.text.trim().isEmpty
                                ? null
                                : notesController.text.trim(),
                          ),
                        ),
                      );
                  if (mounted) Navigator.pop(context);
                },
                child: Text(
                  'Start Front',
                  style: TextStyle(color: a11y.primaryColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final a11y = context.watch<AccessibilityService>();

    // Alters currently fronting (for the horizontal strip)
    final frontingAlters = _allSorted
        .where((a) => _frontingIds.contains(a.alterId) && !a.isPinned)
        .toList();
    final showFrontingStrip =
        _showFrontingSection &&
        frontingAlters.isNotEmpty &&
        _search.isEmpty &&
        _filterTagIds.isEmpty &&
        !_selectionMode;

    // ── KEY FIX: exclude fronting alters from the main list ──────────────
    final displayAlters = showFrontingStrip
        ? _alters
              .where((a) => a.isPinned || !_frontingIds.contains(a.alterId))
              .toList()
        : _alters;

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      floatingActionButton: _selectionMode
          ? null // hide FAB during selection mode
          : FloatingActionButton(
              backgroundColor: a11y.primaryColor,
              foregroundColor: Colors.white,
              onPressed: () => showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: a11y.cardBackground,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                builder: (_) => const AlterModal(),
              ),
              child: const Icon(Icons.add),
            ),
      body: Column(
        children: [
          if (_selectionMode)
            _BulkActionBar(
              selectedCount: _selectedIds.length,
              onArchive: () => _bulkArchive(a11y),
              onDelete: () => _bulkDelete(a11y),
              onTag: () => _bulkTag(_alters, a11y),
              onSelectAll: () => _selectAll(_alters),
              onFront: () => _bulkFront(a11y),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    style: TextStyle(color: a11y.primaryText),
                    decoration: InputDecoration(
                      hintText: 'Search names or field values...',
                      hintStyle: TextStyle(color: a11y.secondaryText),
                      prefixIcon: Icon(Icons.search, color: a11y.secondaryText),
                      suffixIcon: _search.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: a11y.secondaryText,
                                size: 18,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                _searchDebounce?.cancel();
                                setState(() => _search = '');
                                _loadInitial();
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: a11y.cardBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                if (!_selectionMode) ...[
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => _showSortSheet(a11y),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _sort != MemberSort.displayAZ
                            ? const Color(0xFF9B59B6).withValues(alpha: 0.2)
                            : a11y.cardBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: _sort != MemberSort.displayAZ
                              ? const Color(0xFF9B59B6)
                              : Colors.transparent,
                        ),
                      ),
                      child: Icon(
                        Icons.sort,
                        color: _sort != MemberSort.displayAZ
                            ? const Color(0xFF9B59B6)
                            : a11y.secondaryText,
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _showFilters,
                icon: const Icon(Icons.filter_list),
                label: Text(
                  'Filter members${_filterTagIds.isEmpty ? '' : ' (${_filterTagIds.length} tags)'}${_includePrivateFields ? ' · Private fields included' : ''}',
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _loadError != null
                ? Center(
                    child: TextButton(
                      onPressed: _loadInitial,
                      child: Text(_loadError!),
                    ),
                  )
                : _isLoading
                ? Center(
                    child: CircularProgressIndicator(color: a11y.primaryColor),
                  )
                : _alters.isEmpty
                ? Center(
                    child: Text(
                      _search.isEmpty && _filterTagIds.isEmpty
                          ? 'No members yet.\nTap + to add one!'
                          : 'No members match your search and tags.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: a11y.secondaryText, fontSize: 16),
                    ),
                  )
                : CustomScrollView(
                    controller: _scrollController,
                    cacheExtent: 600,
                    slivers: [
                      // ── Currently Fronting horizontal strip ──────
                      if (showFrontingStrip) ...[
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: _SectionLabel(
                              icon: Icons.bolt,
                              label: 'Currently Fronting',
                              a11y: a11y,
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 160,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              itemCount: frontingAlters.length,
                              itemBuilder: (context, index) => SizedBox(
                                width: 120,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: _FrontingTile(
                                    alter: frontingAlters[index],
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => AlterProfilePage(
                                          alter: frontingAlters[index],
                                        ),
                                      ),
                                    ),
                                    onStopFront: () => _quickFront(
                                      frontingAlters[index],
                                      a11y,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                            child: _SectionLabel(
                              icon: Icons.people_outline,
                              label: 'All Members',
                              a11y: a11y,
                            ),
                          ),
                        ),
                      ],

                      // ── Main list (fronting alters excluded) ─────
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            if (index < displayAlters.length) {
                              final alter = displayAlters[index];
                              return RepaintBoundary(
                                key: ValueKey(alter.alterId),
                                child: _MemberCard(
                                  alter: alter,
                                  isFronting: _frontingIds.contains(
                                    alter.alterId,
                                  ),
                                  isSelected: _selectedIds.contains(
                                    alter.alterId,
                                  ),
                                  selectionMode: _selectionMode,
                                  onTap: () {
                                    if (_selectionMode) {
                                      _toggleSelection(alter.alterId);
                                    } else {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AlterProfilePage(alter: alter),
                                        ),
                                      );
                                    }
                                  },
                                  onLongPress: () {
                                    if (!_selectionMode)
                                      _enterSelectionMode(alter.alterId);
                                  },
                                  onPin: () async {
                                    await (db.update(db.alters)..where(
                                          (a) =>
                                              a.alterId.equals(alter.alterId),
                                        ))
                                        .write(
                                          AltersCompanion(
                                            isPinned: Value(!alter.isPinned),
                                          ),
                                        );
                                  },
                                  onQuickFront: () => _quickFront(alter, a11y),
                                  onDelete: () => db.transaction(() async {
                                    await (db.delete(db.alterTags)..where(
                                          (at) =>
                                              at.alterId.equals(alter.alterId),
                                        ))
                                        .go();
                                    await (db.delete(db.alters)..where(
                                          (a) =>
                                              a.alterId.equals(alter.alterId),
                                        ))
                                        .go();
                                  }),
                                ),
                              );
                            }
                            return _isLoadingMore
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    child: Center(
                                      child: SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: a11y.primaryColor,
                                        ),
                                      ),
                                    ),
                                  )
                                : const SizedBox(height: 80);
                          }, childCount: displayAlters.length + 1),
                        ),
                      ),
                    ],
                  ),
          ),
          if (!_isLoading && _alters.isNotEmpty)
            Container(
              color: a11y.cardBackground2,
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Center(
                child: Text(
                  '$_totalCount members',
                  style: TextStyle(color: a11y.dividerColor, fontSize: 11),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }
}

// ── Fronting Tile (horizontal strip) ─────────────────────────────────────────

class _FrontingTile extends StatelessWidget {
  final Alter alter;
  final VoidCallback onTap;
  final VoidCallback onStopFront;

  const _FrontingTile({
    required this.alter,
    required this.onTap,
    required this.onStopFront,
  });

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  bool _fileExists(String? path) => path != null && File(path).existsSync();

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final colour = _parseColour(alter.colour);
    final hasAvatar = _fileExists(alter.avatarPath);
    final hasBanner = _fileExists(alter.bannerPath);
    final hasNetworkAvatar =
        !hasAvatar && (alter.avatarUrl?.isNotEmpty == true);
    final hasNetworkBanner =
        !hasBanner && (alter.bannerUrl?.isNotEmpty == true);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: a11y.cardBackground,
          borderRadius: BorderRadius.circular(14),
          // Glowing active border to reinforce "currently fronting"
          border: Border.all(
            color: a11y.primaryColor.withValues(alpha: 0.6),
            width: 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // ── Banner / gradient bg ───────────────────────────────
              if (hasBanner)
                _LazyFileImage(path: alter.bannerPath!, fit: BoxFit.cover)
              else if (hasNetworkBanner)
                CachedNetworkImage(
                  imageUrl: alter.bannerUrl!,
                  fit: BoxFit.cover,
                  fadeInDuration: const Duration(milliseconds: 200),
                  errorWidget: (_, __, ___) => _gradientBg(colour),
                  placeholder: (_, __) => _gradientBg(colour),
                )
              else
                _gradientBg(colour),
              // Scrim
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.72),
                    ],
                  ),
                ),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipOval(
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: hasAvatar
                            ? _LazyFileImage(
                                path: alter.avatarPath!,
                                fit: BoxFit.cover,
                                width: 40,
                                height: 40,
                              )
                            : hasNetworkAvatar
                            ? CachedNetworkImage(
                                imageUrl: alter.avatarUrl!,
                                fit: BoxFit.cover,
                                width: 40,
                                height: 40,
                                fadeInDuration: const Duration(
                                  milliseconds: 200,
                                ),
                                errorWidget: (_, __, ___) => _initials(colour),
                                placeholder: (_, __) => _initials(colour),
                              )
                            : _initials(colour),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      alter.displayName ?? alter.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    if (alter.pronouns != null)
                      Text(
                        alter.pronouns!,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              // Stop-front button
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: onStopFront,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: a11y.primaryColor.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: const Icon(
                      Icons.stop,
                      color: Colors.white,
                      size: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gradientBg(Color colour) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [colour.withValues(alpha: 0.5), colour.withValues(alpha: 0.1)],
      ),
    ),
  );

  Widget _initials(Color colour) => CircleAvatar(
    radius: 20,
    backgroundColor: colour,
    child: Text(
      alter.name[0].toUpperCase(),
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: 14,
      ),
    ),
  );
}

// ── Member Card ───────────────────────────────────────────────────────────────

class _MemberCard extends StatelessWidget {
  final Alter alter;
  final bool isFronting;
  final bool isSelected;
  final bool selectionMode;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onQuickFront;
  final VoidCallback onPin;
  final Future<void> Function() onDelete;

  const _MemberCard({
    required this.alter,
    required this.isFronting,
    required this.isSelected,
    required this.selectionMode,
    required this.onTap,
    required this.onLongPress,
    required this.onQuickFront,
    required this.onPin,
    required this.onDelete,
  });

  Color get _colour {
    final hex = alter.colour;
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  bool _fileExists(String? path) {
    if (path == null) return false;
    return File(path).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final colour = _colour;
    final hasBanner = _fileExists(alter.bannerPath);
    final hasAvatar = _fileExists(alter.avatarPath);
    final hasNetworkAvatar =
        !hasAvatar && (alter.avatarUrl?.isNotEmpty == true);
    final hasNetworkBanner =
        !hasBanner && (alter.bannerUrl?.isNotEmpty == true);

    return DeleteActionCard(
      key: ValueKey('dismiss_${alter.alterId}'),
      enabled: !selectionMode,
      confirmDelete: () async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: a11y.cardBackground,
            title: Text(
              'Delete ${alter.displayName ?? alter.name}?',
              style: TextStyle(color: a11y.primaryText),
            ),
            content: Text(
              'This cannot be undone.',
              style: TextStyle(color: a11y.secondaryText),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: a11y.secondaryText),
                ),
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
      },
      onDelete: () => onDelete(),
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        behavior: HitTestBehavior.deferToChild,
        supportedDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.only(bottom: 10),
          constraints: const BoxConstraints(minHeight: 80),
          decoration: BoxDecoration(
            color: a11y.cardBackground,
            borderRadius: BorderRadius.circular(14),
            border: isSelected
                ? Border.all(color: a11y.primaryColor, width: 2)
                : isFronting
                ? Border.all(
                    color: a11y.primaryColor.withValues(alpha: 0.5),
                    width: 1.5,
                  )
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              children: [
                Positioned.fill(
                  child: hasBanner
                      ? _LazyFileImage(
                          path: alter.bannerPath!,
                          fit: BoxFit.cover,
                        )
                      : hasNetworkBanner
                      ? CachedNetworkImage(
                          imageUrl: alter.bannerUrl!,
                          fit: BoxFit.cover,
                          fadeInDuration: const Duration(milliseconds: 200),
                          errorWidget: (_, __, ___) => _gradientBg(colour),
                          placeholder: (_, __) => _gradientBg(colour),
                        )
                      : _gradientBg(colour),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black.withValues(alpha: 0.55),
                          Colors.black.withValues(alpha: 0.15),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      if (selectionMode)
                        Checkbox(
                          value: isSelected,
                          onChanged: (_) => onTap(),
                          activeColor: a11y.primaryColor,
                          side: const BorderSide(color: Colors.white54),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4),
                          ),
                        )
                      else
                        ClipOval(
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: hasAvatar
                                ? _LazyFileImage(
                                    path: alter.avatarPath!,
                                    fit: BoxFit.cover,
                                    width: 44,
                                    height: 44,
                                  )
                                : hasNetworkAvatar
                                ? CachedNetworkImage(
                                    imageUrl: alter.avatarUrl!,
                                    fit: BoxFit.cover,
                                    width: 44,
                                    height: 44,
                                    fadeInDuration: const Duration(
                                      milliseconds: 200,
                                    ),
                                    errorWidget: (_, __, ___) =>
                                        _initials(colour),
                                    placeholder: (_, __) => _initials(colour),
                                  )
                                : _initials(colour),
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alter.displayName ?? alter.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                shadows: [
                                  Shadow(color: Colors.black54, blurRadius: 4),
                                ],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (alter.pronouns != null)
                              Text(
                                alter.pronouns!,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (!selectionMode)
                        IconButton(
                          tooltip: alter.isPinned
                              ? 'Unpin member'
                              : 'Pin member',
                          onPressed: onPin,
                          icon: Icon(
                            alter.isPinned
                                ? Icons.push_pin
                                : Icons.push_pin_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      if (!selectionMode)
                        GestureDetector(
                          onTap: onQuickFront,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isFronting
                                  ? a11y.primaryColor.withValues(alpha: 0.7)
                                  : Colors.black38,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              isFronting ? Icons.stop : Icons.bolt,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _gradientBg(Color colour) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [colour.withValues(alpha: 0.6), colour.withValues(alpha: 0.1)],
      ),
    ),
  );

  Widget _initials(Color colour) => CircleAvatar(
    radius: 22,
    backgroundColor: colour,
    child: Text(
      alter.name[0].toUpperCase(),
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: 16,
      ),
    ),
  );
}

// ── Lazy file image ───────────────────────────────────────────────────────────

class _LazyFileImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;

  const _LazyFileImage({
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (path.toLowerCase().endsWith('.gif')) {
      return Image.memory(
        File(path).readAsBytesSync(),
        fit: fit,
        width: width,
        height: height,
        gaplessPlayback: true,
      );
    }
    return Image.file(
      File(path),
      fit: fit,
      width: width,
      height: height,
      gaplessPlayback: true,
    );
  }
}

// ── Bulk action bar ───────────────────────────────────────────────────────────

class _BulkActionBar extends StatelessWidget {
  final int selectedCount;
  final VoidCallback onArchive;
  final VoidCallback onDelete;
  final VoidCallback onTag;
  final VoidCallback onSelectAll;
  final VoidCallback onFront;

  const _BulkActionBar({
    required this.selectedCount,
    required this.onArchive,
    required this.onDelete,
    required this.onTag,
    required this.onSelectAll,
    required this.onFront,
  });

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: a11y.cardBackground,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$selectedCount selected',
            style: TextStyle(
              color: a11y.primaryText,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _ActionButton(
                  icon: Icons.swap_horiz_outlined,
                  label: 'Front',
                  colour: const Color(0xFF2ECC71),
                  onTap: onFront,
                ),
                const SizedBox(width: 8),
                _ActionButton(
                  icon: Icons.label_outline,
                  label: 'Tag',
                  colour: const Color(0xFF9B59B6),
                  onTap: onTag,
                ),
                const SizedBox(width: 8),
                _ActionButton(
                  icon: Icons.archive_outlined,
                  label: 'Archive',
                  colour: const Color(0xFFFFAA26),
                  onTap: onArchive,
                ),
                const SizedBox(width: 8),
                _ActionButton(
                  icon: Icons.delete_outline,
                  label: 'Delete',
                  colour: const Color(0xFFFF6B6B),
                  onTap: onDelete,
                ),
                const SizedBox(width: 8),
                _ActionButton(
                  icon: Icons.select_all,
                  label: 'All',
                  colour: a11y.secondaryText,
                  onTap: onSelectAll,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color colour;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.colour,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: colour.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: colour.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: colour, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: colour,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── PinnedCard kept for Dashboard use ────────────────────────────────────────

class PinnedCard extends StatelessWidget {
  final Alter alter;
  final VoidCallback onTap;
  final VoidCallback onQuickFront;

  const PinnedCard({
    super.key,
    required this.alter,
    required this.onTap,
    required this.onQuickFront,
  });

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  bool _fileExists(String? path) {
    if (path == null) return false;
    return File(path).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final colour = _parseColour(alter.colour);
    final hasAvatar = _fileExists(alter.avatarPath);
    final hasBanner = _fileExists(alter.bannerPath);
    final hasNetworkAvatar =
        !hasAvatar && (alter.avatarUrl?.isNotEmpty == true);
    final hasNetworkBanner =
        !hasBanner && (alter.bannerUrl?.isNotEmpty == true);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: a11y.cardBackground,
          borderRadius: BorderRadius.circular(14),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (hasBanner)
                _LazyFileImage(path: alter.bannerPath!, fit: BoxFit.cover)
              else if (hasNetworkBanner)
                CachedNetworkImage(
                  imageUrl: alter.bannerUrl!,
                  fit: BoxFit.cover,
                  fadeInDuration: const Duration(milliseconds: 200),
                  errorWidget: (_, __, ___) => _gradientBg(colour),
                  placeholder: (_, __) => _gradientBg(colour),
                )
              else
                _gradientBg(colour),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.7),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipOval(
                      child: SizedBox(
                        width: 40,
                        height: 40,
                        child: hasAvatar
                            ? _LazyFileImage(
                                path: alter.avatarPath!,
                                fit: BoxFit.cover,
                                width: 40,
                                height: 40,
                              )
                            : hasNetworkAvatar
                            ? CachedNetworkImage(
                                imageUrl: alter.avatarUrl!,
                                fit: BoxFit.cover,
                                width: 40,
                                height: 40,
                                fadeInDuration: const Duration(
                                  milliseconds: 200,
                                ),
                                errorWidget: (_, __, ___) => _initials(colour),
                                placeholder: (_, __) => _initials(colour),
                              )
                            : _initials(colour),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      alter.displayName ?? alter.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    if (alter.pronouns != null)
                      Text(
                        alter.pronouns!,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: StreamBuilder<List<FrontEntry>>(
                  stream:
                      (db.select(db.frontEntries)..where(
                            (f) => Expression.and([
                              f.alterId.equals(alter.alterId),
                              f.endTime.isNull(),
                            ]),
                          ))
                          .watch(),
                  builder: (context, snap) {
                    final isFronting = (snap.data ?? []).isNotEmpty;
                    return GestureDetector(
                      onTap: onQuickFront,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: isFronting
                              ? a11y.primaryColor.withValues(alpha: 0.85)
                              : Colors.black45,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Icon(
                          isFronting ? Icons.stop : Icons.bolt,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gradientBg(Color colour) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [colour.withValues(alpha: 0.5), colour.withValues(alpha: 0.1)],
      ),
    ),
  );

  Widget _initials(Color colour) => CircleAvatar(
    radius: 20,
    backgroundColor: colour,
    child: Text(
      alter.name[0].toUpperCase(),
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: 14,
      ),
    ),
  );
}

// ── Section label ─────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final AccessibilityService a11y;
  const _SectionLabel({
    required this.icon,
    required this.label,
    required this.a11y,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: a11y.primaryColor, size: 14),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: a11y.primaryColor,
            fontWeight: FontWeight.w800,
            fontSize: 13,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

// ── Alter Modal ───────────────────────────────────────────────────────────────

class AlterModal extends StatefulWidget {
  final Alter? alter;
  const AlterModal({super.key, this.alter});

  @override
  State<AlterModal> createState() => AlterModalState();
}

class AlterModalState extends State<AlterModal> {
  final _nameController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _pronounsController = TextEditingController();
  final _descriptionController = TextEditingController();
  Color _selectedColour = const Color(0xFF9B59B6);
  int? _selectedSubsystemId;
  List<int> _selectedTagIds = [];
  List<Subsystem> _subsystems = [];
  List<Tag> _tags = [];
  List<Map<String, dynamic>> _templateFields = [];
  bool _saving = false;
  bool _previewDescription = false;

  @override
  void initState() {
    super.initState();
    _loadSubsystemsAndTags();
    if (widget.alter != null) {
      final a = widget.alter!;
      _nameController.text = a.name;
      _displayNameController.text = a.displayName ?? '';
      _pronounsController.text = a.pronouns ?? '';
      _descriptionController.text = a.description ?? '';
      _selectedColour = _parseColour(a.colour);
      _selectedSubsystemId = a.subsystemId;
    }
  }

  Future<void> _loadSubsystemsAndTags() async {
    // Remove the systemId filter — fetch all subsystems
    final subsystems = await db.select(db.subsystems).get();
    final tags = await (db.select(
      db.tags,
    )..where((t) => t.systemId.equals(1))).get();
    List<int> selectedTagIds = [];
    if (widget.alter != null) {
      final alterTags = await (db.select(
        db.alterTags,
      )..where((at) => at.alterId.equals(widget.alter!.alterId))).get();
      selectedTagIds = alterTags.map((at) => at.tagId).toList();
    }
    if (mounted) {
      setState(() {
        _subsystems = subsystems;
        _tags = tags;
        _selectedTagIds = selectedTagIds;
        // Safety net: if the alter's subsystem no longer exists, clear it
        if (_selectedSubsystemId != null &&
            !subsystems.any((s) => s.subsystemId == _selectedSubsystemId)) {
          _selectedSubsystemId = null;
        }
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _displayNameController.dispose();
    _pronounsController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  String _colourToHex(Color c) =>
      '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

  Future<void> _applyTemplate() async {
    final template = await showTemplatePicker(context);
    if (template == null || !mounted) return;
    setState(() {
      _templateFields = parseTemplateFields(template);
      _pronounsController.text = template.pronouns ?? '';
      _descriptionController.text = template.description ?? '';
      _selectedColour = _parseColour(template.colour);
    });
  }

  Future<void> _save() async {
    if (_saving || _nameController.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final companion = AltersCompanion(
        systemId: const Value(1),
        name: Value(_nameController.text.trim()),
        displayName: Value(
          _displayNameController.text.trim().isEmpty
              ? null
              : _displayNameController.text.trim(),
        ),
        pronouns: Value(
          _pronounsController.text.trim().isEmpty
              ? null
              : _pronounsController.text.trim(),
        ),
        description: Value(
          _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
        ),
        colour: Value(_colourToHex(_selectedColour)),
        subsystemId: Value(_selectedSubsystemId),
      );

      await db.transaction(() async {
        int alterId;
        if (widget.alter == null) {
          alterId = await db.into(db.alters).insert(companion);
          await CustomFieldService(
            db,
          ).createMemberFields(alterId, _templateFields);
        } else {
          await (db.update(db.alters)
                ..where((a) => a.alterId.equals(widget.alter!.alterId)))
              .write(companion);
          alterId = widget.alter!.alterId;
        }

        await (db.delete(
          db.alterTags,
        )..where((at) => at.alterId.equals(alterId))).go();
        for (final tagId in _selectedTagIds) {
          await db
              .into(db.alterTags)
              .insert(
                AlterTagsCompanion(
                  alterId: Value(alterId),
                  tagId: Value(tagId),
                ),
              );
        }
      });
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is FormatException
                  ? error.message
                  : 'Could not save this member. Please try again.',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _togglePin() async {
    await (db.update(db.alters)
          ..where((a) => a.alterId.equals(widget.alter!.alterId)))
        .write(AltersCompanion(isPinned: Value(!widget.alter!.isPinned)));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _pickColour() async {
    const presets = [
      Color(0xFF9B59B6),
      Color(0xFF3498DB),
      Color(0xFF2ECC71),
      Color(0xFFE74C3C),
      Color(0xFFF39C12),
      Color(0xFF1ABC9C),
      Color(0xFFE91E63),
      Color(0xFF00BCD4),
      Color(0xFF8BC34A),
      Color(0xFFFF5722),
      Color(0xFF607D8B),
      Color(0xFFCDDC39),
    ];
    final picked = await showCustomColourPicker(
      context,
      currentColour: _selectedColour,
      presets: presets,
    );
    if (picked != null) setState(() => _selectedColour = picked);
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final isEditing = widget.alter != null;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    isEditing ? 'Edit Member' : 'Add Member',
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (!isEditing)
                  TextButton.icon(
                    onPressed: _saving ? null : _applyTemplate,
                    icon: Icon(
                      Icons.auto_awesome,
                      color: a11y.primaryColor,
                      size: 16,
                    ),
                    label: Text(
                      'Use Template',
                      style: TextStyle(
                        color: a11y.primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      backgroundColor: a11y.primaryColor.withValues(
                        alpha: 0.12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                if (isEditing)
                  TextButton.icon(
                    onPressed: () =>
                        showSaveTemplateSheet(context, widget.alter!),
                    icon: Icon(
                      Icons.bookmark_add_outlined,
                      color: a11y.primaryColor,
                      size: 16,
                    ),
                    label: Text(
                      'Save Template',
                      style: TextStyle(
                        color: a11y.primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      backgroundColor: a11y.primaryColor.withValues(
                        alpha: 0.12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            _field(a11y, 'Name *', _nameController, 'Alter name'),
            _field(a11y, 'Display Name', _displayNameController, 'Optional'),
            _field(a11y, 'Pronouns', _pronounsController, 'e.g. they/them'),
            _field(
              a11y,
              'Description',
              _descriptionController,
              'About this alter...',
              maxLines: 8,
              markdown: true,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text('Colour', style: TextStyle(color: a11y.secondaryText)),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: _pickColour,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _selectedColour,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: a11y.primaryColor, width: 2),
                    ),
                  ),
                ),
                const Spacer(),
                if (isEditing)
                  GestureDetector(
                    onTap: _togglePin,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: a11y.primaryColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: a11y.primaryColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.alter!.isPinned
                                ? Icons.push_pin
                                : Icons.push_pin_outlined,
                            color: a11y.primaryColor,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.alter!.isPinned ? 'Unpin' : 'Pin',
                            style: TextStyle(
                              color: a11y.primaryColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (_subsystems.isNotEmpty) ...[
              Text('Subsystem', style: TextStyle(color: a11y.secondaryText)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: a11y.cardBackground2,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButton<int?>(
                  value: _selectedSubsystemId,
                  isExpanded: true,
                  dropdownColor: a11y.cardBackground2,
                  underline: const SizedBox(),
                  style: TextStyle(color: a11y.primaryText),
                  hint: Text(
                    'No subsystem',
                    style: TextStyle(color: a11y.secondaryText),
                  ),
                  items: [
                    DropdownMenuItem<int?>(
                      value: null,
                      child: Text(
                        'No subsystem',
                        style: TextStyle(color: a11y.secondaryText),
                      ),
                    ),
                    ..._subsystems
                        .fold<List<Subsystem>>([], (acc, s) {
                          if (!acc.any((e) => e.subsystemId == s.subsystemId))
                            acc.add(s);
                          return acc;
                        })
                        .map(
                          (s) => DropdownMenuItem<int?>(
                            value: s.subsystemId,
                            child: Text(s.name),
                          ),
                        ),
                  ],
                  onChanged: (v) => setState(() => _selectedSubsystemId = v),
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (_tags.isNotEmpty) ...[
              Text('Tags', style: TextStyle(color: a11y.secondaryText)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _tags.map((tag) {
                  final isSelected = _selectedTagIds.contains(tag.tagId);
                  final colour = _parseColour(tag.colour);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedTagIds.remove(tag.tagId);
                        } else {
                          _selectedTagIds.add(tag.tagId);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colour.withValues(alpha: 0.3)
                            : a11y.cardBackground2,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? colour : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        tag.name,
                        style: TextStyle(
                          color: isSelected ? colour : a11y.secondaryText,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving || _nameController.text.trim().isEmpty
                    ? null
                    : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: a11y.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isEditing ? 'Save Changes' : 'Add Member',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _field(
    AccessibilityService a11y,
    String label,
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
    bool markdown = false,
  }) {
    final field = TextField(
      controller: controller,
      maxLines: maxLines,
      textAlignVertical: TextAlignVertical.top,
      onChanged: (_) => setState(() {}),
      style: TextStyle(color: a11y.primaryText),
      decoration: InputDecoration(
        labelText: markdown ? null : label,
        labelStyle: TextStyle(color: a11y.secondaryText),
        hintText: hint,
        hintStyle: TextStyle(color: a11y.secondaryText.withValues(alpha: 0.6)),
        filled: true,
        fillColor: a11y.cardBackground2,
        border: OutlineInputBorder(
          borderRadius: markdown
              ? const BorderRadius.vertical(bottom: Radius.circular(12))
              : BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: markdown
              ? const BorderRadius.vertical(bottom: Radius.circular(12))
              : BorderRadius.circular(12),
          borderSide: BorderSide(color: a11y.primaryColor),
        ),
      ),
    );

    if (!markdown) {
      return Padding(padding: const EdgeInsets.only(bottom: 12), child: field);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(color: a11y.secondaryText, fontSize: 13),
              ),
              const Spacer(),
              UseTemplateButton(
                controller: controller,
                onInserted: () => setState(() {}),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () =>
                    setState(() => _previewDescription = !_previewDescription),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: a11y.primaryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _previewDescription
                            ? Icons.edit_outlined
                            : Icons.visibility_outlined,
                        size: 13,
                        color: a11y.primaryColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _previewDescription ? 'Edit' : 'Preview',
                        style: TextStyle(
                          color: a11y.primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (_previewDescription)
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 120),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: a11y.cardBackground2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: controller.text.trim().isEmpty
                  ? Text(
                      'Nothing to preview yet...',
                      style: TextStyle(
                        color: a11y.secondaryText,
                        fontStyle: FontStyle.italic,
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) => SizedBox(
                        width: constraints.maxWidth,
                        child: MdRenderer(data: controller.text),
                      ),
                    ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: a11y.cardBackground2,
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: field,
              ),
            ),
        ],
      ),
    );
  }
}
