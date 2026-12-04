import 'direct_relationships.dart' show pickRelationshipMember;
import '../widgets/delete_action_card.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:drift/drift.dart'
    show Value, OrderingTerm, BooleanExpressionOperators;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import '../services/encryption.dart';
import 'package:provider/provider.dart';
import '../widgets/markdown_renderer.dart';
import '../widgets/md_toolbar.dart';

class JournalPage extends StatefulWidget {
  const JournalPage({super.key, this.memberId});
  final int? memberId;

  @override
  State<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends State<JournalPage> {
  bool _showSystemOnly = false;
  late int? _authorId = widget.memberId;
  String? _authorName;
  int? _filterTagId;
  List<Tag> _allTags = [];
  final TextEditingController _searchController = TextEditingController();
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadTags();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTags() async {
    final tags =
        await (db.select(db.tags)
              ..where((t) => t.systemId.equals(1))
              ..orderBy([(t) => OrderingTerm.asc(t.name)]))
            .get();
    if (mounted) setState(() => _allTags = tags);
  }

  late final Stream<List<JournalEntry>> _journalStream =
      (db.select(db.journalEntries)
            ..where((j) => j.systemId.equals(1))
            ..orderBy([
              (j) => OrderingTerm.desc(j.isPinned),
              (j) => OrderingTerm.desc(j.createdAt),
            ]))
          .watch();

  Future<Alter?> _getAlter(int? alterId) async {
    if (alterId == null) return null;
    return (db.select(
      db.alters,
    )..where((a) => a.alterId.equals(alterId))).getSingleOrNull();
  }

  Future<List<Tag>> _getEntryTags(int journalId) async {
    final jt = await (db.select(
      db.journalTags,
    )..where((jt) => jt.journalId.equals(journalId))).get();
    if (jt.isEmpty) return [];
    final tagIds = jt.map((j) => j.tagId).toList();
    return (db.select(db.tags)..where((t) => t.tagId.isIn(tagIds))).get();
  }

  String _formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  void _openEntry({JournalEntry? entry}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            JournalEntryPage(entry: entry, initialAuthorId: _authorId),
      ),
    ).then((_) => _loadTags());
  }

  bool _matchesSearch(JournalEntry entry) {
    if (_search.isEmpty) return true;
    final q = _search.toLowerCase();
    if (entry.title?.toLowerCase().contains(q) ?? false) return true;
    try {
      final decrypted = EncryptionService.instance.decrypt(
        Uint8List.fromList(entry.content),
      );
      final text = utf8.decode(decrypted).toLowerCase();
      return text.contains(q);
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEntry(),
        backgroundColor: a11y.primaryColor,
        child: const Icon(Icons.edit_outlined, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _search = v),
              style: TextStyle(color: a11y.primaryText),
              decoration: InputDecoration(
                hintText: 'Search journal...',
                hintStyle: TextStyle(color: a11y.secondaryText),
                prefixIcon: Icon(Icons.search, color: a11y.secondaryText),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close,
                          color: a11y.secondaryText,
                          size: 18,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = '');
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

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip(
                    'All',
                    !_showSystemOnly && _filterTagId == null,
                    () => setState(() {
                      _showSystemOnly = false;
                      _filterTagId = null;
                    }),
                    a11y,
                  ),
                  const SizedBox(width: 8),
                  _filterChip(
                    'System',
                    _showSystemOnly,
                    () => setState(() {
                      _showSystemOnly = !_showSystemOnly;
                      _filterTagId = null;
                    }),
                    a11y,
                  ),
                  if (_allTags.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 20,
                      child: VerticalDivider(
                        color: a11y.dividerColor,
                        width: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ..._allTags.map((tag) {
                      final colour = _parseColour(tag.colour);
                      final isSelected = _filterTagId == tag.tagId;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _filterTagId = isSelected ? null : tag.tagId;
                            _showSystemOnly = false;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colour.withValues(alpha: 0.25)
                                  : a11y.cardBackground,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? colour : Colors.transparent,
                              ),
                            ),
                            child: Text(
                              tag.name,
                              style: TextStyle(
                                color: isSelected ? colour : a11y.secondaryText,
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.person_search),
                  label: Text(
                    _authorId == null
                        ? 'Filter by author'
                        : _authorName ?? 'Selected member',
                  ),
                  onPressed: () async {
                    final members = await (db.select(
                      db.alters,
                    )..where((a) => a.systemId.equals(1))).get();
                    if (!mounted) return;
                    final selected = await pickRelationshipMember(
                      context,
                      members,
                    );
                    if (selected != null && mounted)
                      setState(() {
                        _authorId = selected;
                        final a = members.firstWhere(
                          (a) => a.alterId == selected,
                        );
                        _authorName = a.displayName ?? a.name;
                      });
                  },
                ),
                if (_authorId != null)
                  TextButton(
                    onPressed: () => setState(() {
                      _authorId = null;
                      _authorName = null;
                    }),
                    child: const Text('All authors'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: StreamBuilder<List<JournalEntry>>(
              stream: _journalStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(
                    child: CircularProgressIndicator(color: a11y.primaryColor),
                  );
                }

                var entries = snapshot.data!;
                if (_authorId != null)
                  entries = entries
                      .where((e) => e.alterId == _authorId)
                      .toList();

                if (_showSystemOnly) {
                  entries = entries.where((e) => e.isSystemJournal).toList();
                }

                if (_search.isNotEmpty) {
                  entries = entries.where(_matchesSearch).toList();
                }

                if (entries.isEmpty) {
                  return Center(
                    child: Text(
                      _search.isNotEmpty
                          ? 'No entries match "$_search"'
                          : 'No journal entries yet.\nTap + to write one!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: a11y.secondaryText, fontSize: 16),
                    ),
                  );
                }

                return FutureBuilder<List<JournalEntry>>(
                  future: _filterTagId == null
                      ? Future.value(entries)
                      : _filterEntriesByTag(entries, _filterTagId!),
                  builder: (context, filtered) {
                    if (filtered.connectionState != ConnectionState.done ||
                        !filtered.hasData)
                      return const Center(child: CircularProgressIndicator());
                    final shown = filtered.data!;
                    if (shown.isEmpty) {
                      return Center(
                        child: Text(
                          'No entries with this tag.',
                          style: TextStyle(color: a11y.secondaryText),
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        final entry = shown[index];
                        return FutureBuilder<Alter?>(
                          future: _getAlter(entry.alterId),
                          builder: (context, alterSnap) {
                            return FutureBuilder<List<Tag>>(
                              future: _getEntryTags(entry.journalId),
                              builder: (context, tagsSnap) {
                                final tags = tagsSnap.data ?? [];
                                return DeleteActionCard(
                                  key: ValueKey(entry.journalId),
                                  confirmDelete: () async {
                                    return await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        backgroundColor: a11y.cardBackground,
                                        title: Text(
                                          'Delete entry?',
                                          style: TextStyle(
                                            color: a11y.primaryText,
                                          ),
                                        ),
                                        content: Text(
                                          'This cannot be undone.',
                                          style: TextStyle(
                                            color: a11y.secondaryText,
                                          ),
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
                                            onPressed: () =>
                                                Navigator.pop(ctx, true),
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
                                    await db.transaction(() async {
                                      await (db.delete(db.journalTags)..where(
                                            (jt) => jt.journalId.equals(
                                              entry.journalId,
                                            ),
                                          ))
                                          .go();
                                      await (db.delete(db.journalEntries)
                                            ..where(
                                              (j) => j.journalId.equals(
                                                entry.journalId,
                                              ),
                                            ))
                                          .go();
                                    });
                                  },
                                  child: GestureDetector(
                                    onTap: () => _openEntry(entry: entry),
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: a11y.cardBackground,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              IconButton(
                                                tooltip: entry.isPinned
                                                    ? 'Unpin entry'
                                                    : 'Pin entry',
                                                icon: Icon(
                                                  entry.isPinned
                                                      ? Icons.push_pin
                                                      : Icons.push_pin_outlined,
                                                ),
                                                onPressed: () async {
                                                  await (db.update(
                                                        db.journalEntries,
                                                      )..where(
                                                        (j) =>
                                                            j.journalId.equals(
                                                              entry.journalId,
                                                            ),
                                                      ))
                                                      .write(
                                                        JournalEntriesCompanion(
                                                          isPinned: Value(
                                                            !entry.isPinned,
                                                          ),
                                                        ),
                                                      );
                                                },
                                              ),
                                              Expanded(
                                                child: Text(
                                                  entry.title?.isNotEmpty ==
                                                          true
                                                      ? entry.title!
                                                      : 'Untitled',
                                                  style: TextStyle(
                                                    color: a11y.primaryText,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Text(
                                                _formatDate(entry.createdAt),
                                                style: TextStyle(
                                                  color: a11y.secondaryText,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              if (alterSnap.hasData &&
                                                  alterSnap.data != null) ...[
                                                Text(
                                                  ' · ',
                                                  style: TextStyle(
                                                    color: a11y.secondaryText,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                _alterChipSmall(
                                                  alterSnap.data!,
                                                ),
                                              ] else
                                                Text(
                                                  ' · System',
                                                  style: TextStyle(
                                                    color: a11y.primaryColor,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          if (entry.contentWarning != null) ...[
                                            const SizedBox(height: 6),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: const Color(
                                                  0xFFFF6B6B,
                                                ).withValues(alpha: 0.2),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                'CW: ${entry.contentWarning}',
                                                style: const TextStyle(
                                                  color: Color(0xFFFF6B6B),
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                          ],
                                          if (tags.isNotEmpty) ...[
                                            const SizedBox(height: 8),
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: tags.map((tag) {
                                                final c = _parseColour(
                                                  tag.colour,
                                                );
                                                return Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 3,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: c.withValues(
                                                      alpha: 0.15,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    tag.name,
                                                    style: TextStyle(
                                                      color: c,
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<List<JournalEntry>> _filterEntriesByTag(
    List<JournalEntry> entries,
    int tagId,
  ) async {
    final jts = await (db.select(
      db.journalTags,
    )..where((jt) => jt.tagId.equals(tagId))).get();
    final ids = jts.map((j) => j.journalId).toSet();
    return entries.where((e) => ids.contains(e.journalId)).toList();
  }

  Widget _alterChipSmall(Alter alter) {
    final colour = _parseColour(alter.colour);
    ImageProvider? avatarImg;
    if (alter.avatarPath != null && File(alter.avatarPath!).existsSync()) {
      avatarImg = FileImage(File(alter.avatarPath!));
    } else if (alter.avatarUrl != null && alter.avatarUrl!.isNotEmpty) {
      avatarImg = NetworkImage(alter.avatarUrl!);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 8,
          backgroundColor: colour,
          backgroundImage: avatarImg is FileImage ? avatarImg : null,
          child: avatarImg is NetworkImage
              ? ClipOval(
                  child: Image(
                    image: avatarImg,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, _e) => const SizedBox(),
                  ),
                )
              : avatarImg == null
              ? Text(
                  alter.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 7,
                    fontWeight: FontWeight.w800,
                  ),
                )
              : null,
        ),
        const SizedBox(width: 4),
        Text(
          alter.displayName ?? alter.name,
          style: TextStyle(color: colour, fontSize: 12),
        ),
      ],
    );
  }

  Widget _filterChip(
    String label,
    bool selected,
    VoidCallback onTap,
    AccessibilityService a11y,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? a11y.primaryColor : a11y.cardBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : a11y.secondaryText,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class JournalEntryPage extends StatefulWidget {
  final JournalEntry? entry;
  final int? initialAuthorId;
  const JournalEntryPage({super.key, this.entry, this.initialAuthorId});

  @override
  State<JournalEntryPage> createState() => _JournalEntryPageState();
}

class _JournalEntryPageState extends State<JournalEntryPage> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _cwController = TextEditingController();
  final _alterSearchCtrl = TextEditingController();
  String _alterSearch = '';
  bool _isSystemJournal = true;
  int? _selectedAlterId;
  List<Alter> _alters = [];
  List<Tag> _allTags = [];
  Set<int> _selectedTagIds = {};
  bool _isSaving = false;
  bool _isPreview = false;

  @override
  void initState() {
    super.initState();
    _isPreview = widget.entry != null;
    _selectedAlterId = widget.initialAuthorId;
    _isSystemJournal = widget.initialAuthorId == null;
    _loadAlters();
    _loadTags();
    if (widget.entry != null) {
      final e = widget.entry!;
      _titleController.text = e.title ?? '';
      _cwController.text = e.contentWarning ?? '';
      _isSystemJournal = e.isSystemJournal;
      _selectedAlterId = e.alterId;
      try {
        final decrypted = EncryptionService.instance.decrypt(
          Uint8List.fromList(e.content),
        );
        _contentController.text = utf8.decode(decrypted);
      } catch (_) {
        _contentController.text = '';
      }
      _loadExistingTags(e.journalId);
    }
  }

  Future<void> _loadAlters() async {
    final alters =
        await (db.select(db.alters)
              ..where(
                (a) =>
                    a.systemId.equals(1) &
                    (a.isArchived.equals(false) |
                        a.alterId.equals(
                          widget.entry?.alterId ?? widget.initialAuthorId ?? -1,
                        )),
              )
              ..orderBy([(a) => OrderingTerm.asc(a.name)]))
            .get();
    if (mounted) setState(() => _alters = alters);
  }

  Future<void> _loadTags() async {
    final tags =
        await (db.select(db.tags)
              ..where((t) => t.systemId.equals(1))
              ..orderBy([(t) => OrderingTerm.asc(t.name)]))
            .get();
    if (mounted) setState(() => _allTags = tags);
  }

  Future<void> _loadExistingTags(int journalId) async {
    final jts = await (db.select(
      db.journalTags,
    )..where((jt) => jt.journalId.equals(journalId))).get();
    if (mounted) {
      setState(() => _selectedTagIds = jts.map((j) => j.tagId).toSet());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _cwController.dispose();
    _alterSearchCtrl.dispose();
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

  String get _selectedAuthorName {
    final member = _alters
        .where((a) => a.alterId == _selectedAlterId)
        .firstOrNull;
    return member?.displayName ?? member?.name ?? 'Selected member';
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final plaintext = Uint8List.fromList(
        utf8.encode(_contentController.text),
      );
      final contentBytes = EncryptionService.instance.encrypt(plaintext);

      final companion = JournalEntriesCompanion(
        systemId: const Value(1),
        alterId: Value(_isSystemJournal ? null : _selectedAlterId),
        title: Value(
          _titleController.text.trim().isEmpty
              ? null
              : _titleController.text.trim(),
        ),
        content: Value(contentBytes),
        isPrivate: const Value(false),
        isSystemJournal: Value(_isSystemJournal),
        contentWarning: Value(
          _cwController.text.trim().isEmpty ? null : _cwController.text.trim(),
        ),
        updatedAt: Value(DateTime.now()),
      );

      await db.transaction(() async {
        int journalId;
        if (widget.entry == null) {
          journalId = await db.into(db.journalEntries).insert(companion);
        } else {
          journalId = widget.entry!.journalId;
          await (db.update(db.journalEntries)
                ..where((j) => j.journalId.equals(widget.entry!.journalId)))
              .write(companion);
        }

        await (db.delete(
          db.journalTags,
        )..where((jt) => jt.journalId.equals(journalId))).go();
        for (final tagId in _selectedTagIds) {
          await db
              .into(db.journalTags)
              .insert(
                JournalTagsCompanion(
                  journalId: Value(journalId),
                  tagId: Value(tagId),
                ),
              );
        }
      });
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to save. Your draft is still here. Please retry.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    if (_isSaving) return;
    final a11y = context.read<AccessibilityService>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text('Delete Entry', style: TextStyle(color: a11y.primaryText)),
        content: Text(
          'Delete this journal entry? This cannot be undone.',
          style: TextStyle(color: a11y.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: a11y.secondaryText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFFF6B6B)),
            ),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      setState(() => _isSaving = true);
      try {
        await db.transaction(() async {
          await (db.delete(
            db.journalTags,
          )..where((jt) => jt.journalId.equals(widget.entry!.journalId))).go();
          await (db.delete(
            db.journalEntries,
          )..where((j) => j.journalId.equals(widget.entry!.journalId))).go();
        });
        if (mounted) Navigator.pop(context);
      } catch (_) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Unable to delete. Please retry.')),
          );
      } finally {
        if (mounted) setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: a11y.cardBackground,
        iconTheme: IconThemeData(color: a11y.primaryColor),
        title: Text(
          widget.entry == null
              ? 'New Entry'
              : (_isPreview ? 'View Entry' : 'Edit Entry'),
          style: TextStyle(
            color: a11y.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          if (widget.entry != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Color(0xFFFF6B6B)),
              tooltip: 'Delete entry',
              onPressed: _isSaving ? null : _delete,
            ),
          TextButton(
            onPressed: _isSaving ? null : _save,
            child: Text(
              _isSaving ? 'Saving...' : 'Save',
              style: TextStyle(
                color: a11y.primaryColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              style: TextStyle(
                color: a11y.primaryText,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                hintText: 'Title (optional)',
                hintStyle: TextStyle(
                  color: a11y.dividerColor,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
                filled: true,
                fillColor: a11y.cardBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: a11y.primaryColor),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                GestureDetector(
                  onTap: () =>
                      setState(() => _isSystemJournal = !_isSystemJournal),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: a11y.cardBackground2,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isSystemJournal ? '🌐 System' : '👤 Alter',
                      style: TextStyle(
                        color: a11y.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (!_isSystemJournal && _alters.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Written by',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _alterSearchCtrl,
                onChanged: (v) =>
                    setState(() => _alterSearch = v.toLowerCase()),
                style: TextStyle(color: a11y.primaryText),
                decoration: InputDecoration(
                  hintText: _selectedAlterId != null && _alterSearch.isEmpty
                      ? '${_selectedAuthorName} : tap to change'
                      : 'Search members...',
                  hintStyle: TextStyle(
                    color: _selectedAlterId != null && _alterSearch.isEmpty
                        ? a11y.primaryColor
                        : a11y.secondaryText,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: a11y.secondaryText,
                    size: 18,
                  ),
                  suffixIcon: _alterSearch.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: a11y.secondaryText,
                            size: 16,
                          ),
                          onPressed: () => setState(() {
                            _alterSearch = '';
                            _alterSearchCtrl.clear();
                          }),
                        )
                      : null,
                  filled: true,
                  fillColor: a11y.cardBackground,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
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
              if (_alterSearch.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _alters
                      .where(
                        (a) =>
                            (a.displayName ?? a.name).toLowerCase().contains(
                              _alterSearch,
                            ) ||
                            a.name.toLowerCase().contains(_alterSearch),
                      )
                      .map((alter) {
                        final isSelected = _selectedAlterId == alter.alterId;
                        final colour = _parseColour(alter.colour);
                        ImageProvider? avatarImg;
                        if (alter.avatarPath != null &&
                            File(alter.avatarPath!).existsSync()) {
                          avatarImg = FileImage(File(alter.avatarPath!));
                        } else if (alter.avatarUrl != null &&
                            alter.avatarUrl!.isNotEmpty) {
                          avatarImg = NetworkImage(alter.avatarUrl!);
                        }
                        return GestureDetector(
                          onTap: () => setState(
                            () => _selectedAlterId = isSelected
                                ? null
                                : alter.alterId,
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? colour.withValues(alpha: 0.25)
                                  : a11y.cardBackground2,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected ? colour : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircleAvatar(
                                  radius: 10,
                                  backgroundColor: colour,
                                  backgroundImage: avatarImg is FileImage
                                      ? avatarImg
                                      : null,
                                  child: avatarImg is NetworkImage
                                      ? ClipOval(
                                          child: Image(
                                            image: avatarImg,
                                            width: 40,
                                            height: 40,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, _e) =>
                                                const SizedBox(),
                                          ),
                                        )
                                      : avatarImg == null
                                      ? Text(
                                          alter.name[0].toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 8,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        )
                                      : null,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  alter.displayName ?? alter.name,
                                  style: TextStyle(
                                    color: isSelected
                                        ? colour
                                        : a11y.secondaryText,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      })
                      .toList(),
                ),
              ],
            ],
            if (_allTags.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Tags',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _allTags.map((tag) {
                  final isSelected = _selectedTagIds.contains(tag.tagId);
                  final colour = _parseColour(tag.colour);
                  return GestureDetector(
                    onTap: () => setState(() {
                      isSelected
                          ? _selectedTagIds.remove(tag.tagId)
                          : _selectedTagIds.add(tag.tagId);
                    }),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colour.withValues(alpha: 0.2)
                            : a11y.cardBackground2,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected ? colour : Colors.transparent,
                        ),
                      ),
                      child: Text(
                        tag.name,
                        style: TextStyle(
                          color: isSelected ? colour : a11y.secondaryText,
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _cwController,
              style: TextStyle(color: a11y.primaryText, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Content warning (optional)',
                hintStyle: TextStyle(color: a11y.dividerColor, fontSize: 13),
                prefixIcon: const Icon(
                  Icons.warning_amber_outlined,
                  color: Color(0xFFFFAA26),
                  size: 16,
                ),
                filled: true,
                fillColor: a11y.cardBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            Divider(color: a11y.dividerColor, height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _isPreview = !_isPreview),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _isPreview
                          ? a11y.primaryColor
                          : a11y.cardBackground2,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isPreview ? '✏️ Edit' : '👁 Preview',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isPreview)
              MdRenderer(
                data: _contentController.text.isEmpty
                    ? '_Nothing to preview yet..._'
                    : _contentController.text,
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: MdToolbar(
                      controller: _contentController,
                      a11y: a11y,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _contentController,
                    maxLines: null,
                    onChanged: (_) => setState(() {}),
                    style: TextStyle(color: a11y.primaryText, height: 1.6),
                    decoration: InputDecoration(
                      hintText: 'Write your entry here... (supports markdown)',
                      hintStyle: TextStyle(color: a11y.dividerColor),
                      border: InputBorder.none,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
