import '../widgets/delete_action_card.dart';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart' hide Column, Table;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import '../services/image_service.dart';
import '../widgets/colour_picker.dart'; // ← adjust path to match your project
import '../widgets/text_template_picker.dart';
import 'alter_profile.dart';

enum _SubView { list, tree }

// ── Entry point ────────────────────────────────────────────────────────────

class SubsystemTreePage extends StatefulWidget {
  const SubsystemTreePage({super.key});

  @override
  State<SubsystemTreePage> createState() => _SubsystemTreePageState();
}

class _SubsystemTreePageState extends State<SubsystemTreePage> {
  _SubView _view = _SubView.list;

  Widget _buildToggleBtn(
    IconData icon,
    String label,
    bool selected,
    AccessibilityService a11y,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? a11y.primaryColor.withValues(alpha: 0.18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? a11y.primaryColor : a11y.secondaryText,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: selected ? a11y.primaryColor : a11y.secondaryText,
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: a11y.cardBackground2,
        title: Text(
          'Subsystems',
          style: TextStyle(
            color: a11y.primaryText,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        iconTheme: IconThemeData(color: a11y.primaryColor),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              decoration: BoxDecoration(
                color: a11y.cardBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: a11y.dividerColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildToggleBtn(
                    Icons.list_outlined,
                    'List',
                    _view == _SubView.list,
                    a11y,
                    () => setState(() => _view = _SubView.list),
                  ),
                  _buildToggleBtn(
                    Icons.account_tree_outlined,
                    'Node',
                    _view == _SubView.tree,
                    a11y,
                    () => setState(() => _view = _SubView.tree),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: a11y.primaryColor,
        foregroundColor: Colors.white,
        heroTag: 'subsystem_fab',
        tooltip: 'New Subsystem',
        onPressed: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: a11y.cardBackground,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          builder: (_) => const _SubsystemModal(),
        ).then((_) => setState(() {})),
        child: const Icon(Icons.add),
      ),
      body: switch (_view) {
        _SubView.list => _ListTab(onRefresh: () => setState(() {})),
        _SubView.tree => _TreeGate(onRefresh: () => setState(() {})),
      },
    );
  }
}

// ── Tree Gate — epilepsy/motion warning before enabling ───────────────────

class _TreeGate extends StatefulWidget {
  final VoidCallback onRefresh;
  const _TreeGate({required this.onRefresh});

  @override
  State<_TreeGate> createState() => _TreeGateState();
}

class _TreeGateState extends State<_TreeGate> {
  bool _activated = false;

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    if (!_activated) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B6B).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFFF6B6B).withValues(alpha: 0.4),
                  ),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFFF6B6B),
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Health Warning',
                style: TextStyle(
                  color: a11y.primaryText,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'The node map contains moving elements and continuous animation.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: a11y.primaryText,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B6B).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'This feature may trigger symptoms in people with epilepsy, photosensitivity, or vestibular disorders. If you experience dizziness, headaches, or discomfort, stop using it immediately.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: a11y.secondaryText,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Large systems (500+ alters) may also experience significant slowdown.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: a11y.secondaryText,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => setState(() => _activated = true),
                  icon: const Icon(Icons.play_arrow_outlined),
                  label: const Text(
                    'I understand, enable node map',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: a11y.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {},
                child: Text(
                  'Go back to list view',
                  style: TextStyle(color: a11y.secondaryText, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _TreeTab(onRefresh: widget.onRefresh);
  }
}

// ── Tree Tab ───────────────────────────────────────────────────────────────

class _TreeTab extends StatelessWidget {
  final VoidCallback onRefresh;
  const _TreeTab({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return FutureBuilder<_TreeData>(
      future: _loadTreeData(context),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return Center(
            child: CircularProgressIndicator(color: a11y.primaryColor),
          );
        if (snapshot.data!.subsystems.isEmpty) {
          return Center(
            child: Text(
              'No subsystems yet.\nTap + to create one!',
              textAlign: TextAlign.center,
              style: TextStyle(color: a11y.secondaryText, fontSize: 15),
            ),
          );
        }
        return _TreeCanvas(data: snapshot.data!);
      },
    );
  }

  Future<_TreeData> _loadTreeData(BuildContext context) async {
    final a11y = context.read<AccessibilityService>();
    final subsystems = await (db.select(
      db.subsystems,
    )..where((s) => s.systemId.equals(1))).get();
    final alters = await (db.select(
      db.alters,
    )..where((a) => a.isArchived.equals(false))).get();
    final allJunctions = await db.select(db.alterSubsystems).get();
    final prefs = await SharedPreferences.getInstance();
    final systemColour = Color(
      prefs.getInt('sys_accent_color') ?? a11y.primaryColor.value,
    );
    return _TreeData(
      subsystems: subsystems,
      alters: alters,
      systemColour: systemColour,
      junctions: allJunctions,
    );
  }
}

// ── Data model ─────────────────────────────────────────────────────────────

class _TreeData {
  final List<Subsystem> subsystems;
  final List<Alter> alters;
  final Color systemColour;
  final List<AlterSubsystem> junctions;

  const _TreeData({
    required this.subsystems,
    required this.alters,
    required this.systemColour,
    required this.junctions,
  });

  List<Alter> altersForSubsystem(int subsystemId) {
    final ids = junctions
        .where((j) => j.subsystemId == subsystemId)
        .map((j) => j.alterId)
        .toSet();
    return alters.where((a) => ids.contains(a.alterId)).toList();
  }
}

enum _NodeType { system, subsystem, alter }

class _PhysicsNode {
  final String id;
  final _NodeType type;
  final String label;
  final String? sublabel;
  final Color color;
  final String? parentId;
  final String? avatarPath;
  Offset pos;
  Offset vel;
  bool pinned = false;

  _PhysicsNode({
    required this.id,
    required this.type,
    required this.label,
    this.sublabel,
    required this.color,
    this.parentId,
    this.avatarPath,
    required this.pos,
    this.vel = Offset.zero,
  });

  double get radius => switch (type) {
    _NodeType.system => 36,
    _NodeType.subsystem => 28,
    _NodeType.alter => 18,
  };
}

class _PhysicsLink {
  final String source;
  final String target;
  final double idealDist;
  final double strength;
  const _PhysicsLink({
    required this.source,
    required this.target,
    required this.idealDist,
    required this.strength,
  });
}

// ── Top-level recursive delete helper ─────────────────────────────────────

Future<void> deleteSubsystemRecursive(int subsystemId) =>
    db.transaction(() => _deleteSubsystemTree(subsystemId));

Future<void> _deleteSubsystemTree(int subsystemId) async {
  final children = await (db.select(
    db.subsystems,
  )..where((s) => s.parentSubsystemId.equals(subsystemId))).get();
  for (final child in children) {
    await _deleteSubsystemTree(child.subsystemId);
  }
  await (db.delete(
    db.alterSubsystems,
  )..where((j) => j.subsystemId.equals(subsystemId))).go();
  await (db.delete(
    db.subsystems,
  )..where((s) => s.subsystemId.equals(subsystemId))).go();
}

// ── List Tab ───────────────────────────────────────────────────────────────

class _ListTab extends StatefulWidget {
  final VoidCallback onRefresh;
  const _ListTab({required this.onRefresh});

  @override
  State<_ListTab> createState() => _ListTabState();
}

class _ListTabState extends State<_ListTab> {
  List<Subsystem> _subsystems = [];
  Map<int, int> _memberCounts = {};
  final Set<int> _selected = {};
  bool _selectMode = false;
  final Set<int> _collapsed = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final subsystems =
        await (db.select(db.subsystems)
              ..where((s) => s.systemId.equals(1))
              ..orderBy([(s) => OrderingTerm.asc(s.name)]))
            .get();
    final counts = <int, int>{};
    for (final ss in subsystems) {
      final rows = await (db.select(
        db.alterSubsystems,
      )..where((j) => j.subsystemId.equals(ss.subsystemId))).get();
      counts[ss.subsystemId] = rows.length;
    }
    if (mounted) {
      final parentIds = subsystems
          .map((s) => s.parentSubsystemId)
          .whereType<int>()
          .toSet();
      setState(() {
        _subsystems = subsystems;
        _memberCounts = counts;
        _loading = false;
        _collapsed.addAll(parentIds);
      });
    }
  }

  Color _parseColor(String? hex, Color fallback) {
    if (hex == null) return fallback;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return fallback;
    }
  }

  List<Widget> _buildTreeItems(
    BuildContext context,
    AccessibilityService a11y,
    int? parentId,
    int depth,
  ) {
    final items = _subsystems
        .where((s) => s.parentSubsystemId == parentId)
        .toList();
    final List<Widget> widgets = [];
    for (final ss in items) {
      final color = _parseColor(ss.colour, a11y.primaryColor);
      final memberCount = _memberCounts[ss.subsystemId] ?? 0;
      final isSelected = _selected.contains(ss.subsystemId);
      final hasChildren = _subsystems.any(
        (s) => s.parentSubsystemId == ss.subsystemId,
      );
      final isCollapsed = _collapsed.contains(ss.subsystemId);
      final indent = depth * 20.0;

      widgets.add(
        DeleteActionCard(
          key: ValueKey(ss.subsystemId),
          confirmDelete: () async {
            return await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: a11y.cardBackground,
                title: Text(
                  'Delete subsystem?',
                  style: TextStyle(color: a11y.primaryText),
                ),
                content: Text(
                  'This will also delete all nested folders inside it. Members will be unassigned but not deleted.',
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
          onDelete: () async {
            await deleteSubsystemRecursive(ss.subsystemId);
            _load();
            widget.onRefresh();
          },
          child: Padding(
            padding: EdgeInsets.only(left: indent, bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (hasChildren)
                  GestureDetector(
                    onTap: () => setState(() {
                      if (isCollapsed) {
                        _collapsed.remove(ss.subsystemId);
                      } else {
                        _collapsed.add(ss.subsystemId);
                      }
                    }),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(
                        isCollapsed ? Icons.chevron_right : Icons.expand_more,
                        color: color,
                        size: 20,
                      ),
                    ),
                  )
                else
                  SizedBox(width: depth > 0 ? 24 : 0),
                Expanded(
                  child: _SubsystemListItem(
                    ss: ss,
                    color: color,
                    memberCount: memberCount,
                    isSelected: isSelected,
                    selectMode: _selectMode,
                    a11y: a11y,
                    onTap: _selectMode
                        ? () => _toggleSelect(ss.subsystemId)
                        : () =>
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      SubsystemProfilePage(subsystem: ss),
                                ),
                              ).then((_) {
                                _load();
                                widget.onRefresh();
                              }),
                    onLongPress: () => _enterSelectMode(ss.subsystemId),
                    onRightClick: () => _enterSelectMode(ss.subsystemId),
                    onAddMembers: () => _addAltersToSubsystem(ss, a11y),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      if (hasChildren && !isCollapsed) {
        widgets.addAll(
          _buildTreeItems(context, a11y, ss.subsystemId, depth + 1),
        );
      }
    }
    return widgets;
  }

  void _toggleSelect(int id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
        if (_selected.isEmpty) _selectMode = false;
      } else {
        _selected.add(id);
      }
    });
  }

  void _enterSelectMode(int id) {
    setState(() {
      _selectMode = true;
      _selected.add(id);
    });
  }

  Future<void> _deleteSelected() async {
    final count = _selected.length;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => Consumer<AccessibilityService>(
        builder: (context, a11y, _) => AlertDialog(
          backgroundColor: a11y.cardBackground,
          title: Text(
            'Delete $count subsystem${count > 1 ? 's' : ''}?',
            style: TextStyle(color: a11y.primaryText),
          ),
          content: Text(
            'This will also delete all nested folders inside them. Members will be unassigned but not deleted.',
            style: TextStyle(color: a11y.secondaryText, fontSize: 13),
          ),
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
              child: const Text(
                'Delete',
                style: TextStyle(color: Color(0xFFE74C3C)),
              ),
            ),
          ],
        ),
      ),
    );
    if (confirm != true) return;
    for (final id in _selected) {
      await deleteSubsystemRecursive(id);
    }
    setState(() {
      _selected.clear();
      _selectMode = false;
    });
    await _load();
    widget.onRefresh();
  }

  Future<void> _addAltersToSubsystem(
    Subsystem ss,
    AccessibilityService a11y,
  ) async {
    final allAlters =
        await (db.select(db.alters)
              ..where((a) => a.isArchived.equals(false))
              ..orderBy([(a) => OrderingTerm.asc(a.name)]))
            .get();

    final existingRows = await (db.select(
      db.alterSubsystems,
    )..where((j) => j.subsystemId.equals(ss.subsystemId))).get();
    final alreadyInThisSS = existingRows.map((r) => r.alterId).toSet();

    if (!mounted) return;
    final ssColor = _parseColor(ss.colour, a11y.primaryColor);
    final Set<int> picked = Set.from(alreadyInThisSS);
    final ssSearchController = TextEditingController();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Consumer<AccessibilityService>(
        builder: (context, a11y, _) => StatefulBuilder(
          builder: (context, setSheet) {
            final inSS = picked.length;
            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.6,
              maxChildSize: 0.92,
              builder: (context, scrollController) => Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: a11y.dividerColor,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: ssColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  ss.name,
                                  style: TextStyle(
                                    color: a11y.primaryText,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: ssColor.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: ssColor.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Text(
                                  '$inSS member${inSS != 1 ? 's' : ''}',
                                  style: TextStyle(
                                    color: ssColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap to assign or remove members',
                            style: TextStyle(
                              color: a11y.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: ssSearchController,
                            onChanged: (v) => setSheet(() {}),
                            style: TextStyle(color: a11y.primaryText),
                            decoration: InputDecoration(
                              hintText: 'Search members...',
                              hintStyle: TextStyle(color: a11y.secondaryText),
                              prefixIcon: Icon(
                                Icons.search,
                                color: a11y.secondaryText,
                                size: 18,
                              ),
                              filled: true,
                              fillColor: a11y.cardBackground2,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 8,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Divider(color: a11y.dividerColor, height: 1),
                        ],
                      ),
                    ),
                    Expanded(
                      child: allAlters.isEmpty
                          ? Center(
                              child: Text(
                                'No members yet.',
                                style: TextStyle(color: a11y.secondaryText),
                              ),
                            )
                          : Builder(
                              builder: (context) {
                                final q = ssSearchController.text.toLowerCase();
                                final displayAlters = q.isEmpty
                                    ? allAlters
                                    : allAlters
                                          .where(
                                            (a) =>
                                                (a.displayName ?? a.name)
                                                    .toLowerCase()
                                                    .contains(q) ||
                                                a.name.toLowerCase().contains(
                                                  q,
                                                ),
                                          )
                                          .toList();
                                return ListView.builder(
                                  controller: scrollController,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  itemCount: displayAlters.length,
                                  itemBuilder: (context, i) {
                                    final alter = displayAlters[i];
                                    final isSelected = picked.contains(
                                      alter.alterId,
                                    );
                                    final alterColor = _parseColor(
                                      alter.colour,
                                      a11y.primaryColor,
                                    );

                                    ImageProvider? img;
                                    if (alter.avatarPath != null &&
                                        File(alter.avatarPath!).existsSync()) {
                                      img = FileImage(File(alter.avatarPath!));
                                    } else if (alter.avatarUrl != null &&
                                        alter.avatarUrl!.isNotEmpty) {
                                      img = NetworkImage(alter.avatarUrl!);
                                    }

                                    return ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 2,
                                          ),
                                      leading: CircleAvatar(
                                        radius: 20,
                                        backgroundColor: alterColor.withValues(
                                          alpha: 0.2,
                                        ),
                                        backgroundImage: img,
                                        child: img == null
                                            ? Text(
                                                alter.name[0].toUpperCase(),
                                                style: TextStyle(
                                                  color: alterColor,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 14,
                                                ),
                                              )
                                            : null,
                                      ),
                                      title: Text(
                                        alter.displayName ?? alter.name,
                                        style: TextStyle(
                                          color: a11y.primaryText,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w400,
                                        ),
                                      ),
                                      subtitle: alter.pronouns != null
                                          ? Text(
                                              alter.pronouns!,
                                              style: TextStyle(
                                                color: a11y.secondaryText,
                                                fontSize: 11,
                                              ),
                                            )
                                          : null,
                                      trailing: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 150,
                                        ),
                                        width: 26,
                                        height: 26,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? ssColor
                                              : Colors.transparent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isSelected
                                                ? ssColor
                                                : a11y.secondaryText.withValues(
                                                    alpha: 0.4,
                                                  ),
                                            width: 2,
                                          ),
                                        ),
                                        child: isSelected
                                            ? const Icon(
                                                Icons.check,
                                                color: Colors.white,
                                                size: 14,
                                              )
                                            : null,
                                      ),
                                      onTap: () => setSheet(() {
                                        if (isSelected) {
                                          picked.remove(alter.alterId);
                                        } else {
                                          picked.add(alter.alterId);
                                        }
                                      }),
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ssColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Save ($inSS member${inSS != 1 ? 's' : ''})',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    if (confirmed != true) return;

    for (final alter in allAlters) {
      final shouldBeIn = picked.contains(alter.alterId);
      final isCurrentlyIn = alreadyInThisSS.contains(alter.alterId);
      if (shouldBeIn && !isCurrentlyIn) {
        await db
            .into(db.alterSubsystems)
            .insertOnConflictUpdate(
              AlterSubsystemsCompanion(
                alterId: Value(alter.alterId),
                subsystemId: Value(ss.subsystemId),
              ),
            );
      } else if (!shouldBeIn && isCurrentlyIn) {
        await (db.delete(db.alterSubsystems)..where(
              (j) =>
                  j.alterId.equals(alter.alterId) &
                  j.subsystemId.equals(ss.subsystemId),
            ))
            .go();
      }
    }
    await _load();
    widget.onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    if (_loading) {
      return Center(child: CircularProgressIndicator(color: a11y.primaryColor));
    }
    if (_subsystems.isEmpty) {
      return Center(
        child: Text(
          'No subsystems yet.\nTap + to create one!',
          textAlign: TextAlign.center,
          style: TextStyle(color: a11y.secondaryText, fontSize: 15),
        ),
      );
    }
    return Column(
      children: [
        if (_selectMode)
          Container(
            color: a11y.cardBackground2,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Text(
                  '${_selected.length} selected',
                  style: TextStyle(
                    color: a11y.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      if (_selected.length == _subsystems.length) {
                        _selected.clear();
                        _selectMode = false;
                      } else {
                        _selected.addAll(_subsystems.map((s) => s.subsystemId));
                      }
                    });
                  },
                  icon: Icon(
                    _selected.length == _subsystems.length
                        ? Icons.deselect
                        : Icons.select_all,
                    size: 16,
                    color: a11y.primaryColor,
                  ),
                  label: Text(
                    _selected.length == _subsystems.length
                        ? 'Deselect all'
                        : 'Select all',
                    style: TextStyle(color: a11y.primaryColor, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _selected.isEmpty ? null : _deleteSelected,
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 16,
                    color: Color(0xFFE74C3C),
                  ),
                  label: const Text(
                    'Delete',
                    style: TextStyle(color: Color(0xFFE74C3C), fontSize: 13),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: a11y.secondaryText, size: 18),
                  onPressed: () => setState(() {
                    _selected.clear();
                    _selectMode = false;
                  }),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: _buildTreeItems(context, a11y, null, 0),
          ),
        ),
      ],
    );
  }
}

// ── Subsystem List Item ────────────────────────────────────────────────────

class _SubsystemListItem extends StatefulWidget {
  final Subsystem ss;
  final Color color;
  final int memberCount;
  final bool isSelected;
  final bool selectMode;
  final AccessibilityService a11y;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onRightClick;
  final VoidCallback onAddMembers;

  const _SubsystemListItem({
    required this.ss,
    required this.color,
    required this.memberCount,
    required this.isSelected,
    required this.selectMode,
    required this.a11y,
    required this.onTap,
    required this.onLongPress,
    required this.onRightClick,
    required this.onAddMembers,
  });

  @override
  State<_SubsystemListItem> createState() => _SubsystemListItemState();
}

class _SubsystemListItemState extends State<_SubsystemListItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final showCheckbox = widget.selectMode || _hovered;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onLongPress: widget.onLongPress,
        onSecondaryTap: widget.onRightClick,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: widget.a11y.anime(),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? widget.color.withValues(alpha: 0.18)
                : _hovered
                ? widget.a11y.cardBackground2
                : widget.a11y.cardBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: widget.isSelected
                  ? widget.color
                  : widget.color.withValues(alpha: 0.25),
              width: widget.isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: widget.a11y.anime(),
                width: showCheckbox ? 22 : 0,
                height: 22,
                margin: EdgeInsets.only(right: showCheckbox ? 12 : 0),
                decoration: BoxDecoration(
                  color: widget.isSelected ? widget.color : Colors.transparent,
                  shape: BoxShape.circle,
                  border: showCheckbox
                      ? Border.all(
                          color: widget.isSelected
                              ? widget.color
                              : widget.a11y.secondaryText,
                          width: 2,
                        )
                      : null,
                ),
                child: widget.isSelected
                    ? const Icon(Icons.check, color: Colors.white, size: 14)
                    : null,
              ),
              ClipOval(
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child:
                      widget.ss.avatarPath != null &&
                          File(widget.ss.avatarPath!).existsSync()
                      ? Image.file(
                          File(widget.ss.avatarPath!),
                          fit: BoxFit.cover,
                        )
                      : CircleAvatar(
                          radius: 20,
                          backgroundColor: widget.color,
                          child: Text(
                            widget.ss.name[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.ss.name,
                      style: TextStyle(
                        color: widget.a11y.primaryText,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    if (widget.ss.description != null &&
                        widget.ss.description!.isNotEmpty)
                      Text(
                        widget.ss.description!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: widget.a11y.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: widget.color.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  '${widget.memberCount} member${widget.memberCount != 1 ? 's' : ''}',
                  style: TextStyle(
                    color: widget.color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!widget.selectMode) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () async {
                    await (db.update(db.subsystems)..where(
                          (s) => s.subsystemId.equals(widget.ss.subsystemId),
                        ))
                        .write(
                          SubsystemsCompanion(
                            showOnMap: Value(!widget.ss.showOnMap),
                          ),
                        );
                    setState(() {});
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: widget.ss.showOnMap
                          ? widget.color.withValues(alpha: 0.15)
                          : widget.a11y.cardBackground2,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.ss.showOnMap
                            ? widget.color.withValues(alpha: 0.4)
                            : widget.a11y.dividerColor,
                      ),
                    ),
                    child: Icon(
                      Icons.map_outlined,
                      color: widget.ss.showOnMap
                          ? widget.color
                          : widget.a11y.secondaryText,
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: widget.onAddMembers,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.color.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Icon(
                      Icons.person_add_outlined,
                      color: widget.color,
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.chevron_right,
                  color: widget.a11y.secondaryText,
                  size: 18,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ── Tree Canvas (physics simulation) ──────────────────────────────────────

class _TreeCanvas extends StatefulWidget {
  final _TreeData data;
  const _TreeCanvas({required this.data});

  @override
  State<_TreeCanvas> createState() => _TreeCanvasState();
}

class _TreeCanvasState extends State<_TreeCanvas>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final List<_PhysicsNode> _nodes = [];
  final List<_PhysicsLink> _links = [];
  _PhysicsNode? _dragging;
  _PhysicsNode? _selected;
  Offset _dragOffset = Offset.zero;
  final List<(Offset, int)> _velHistory = [];
  Size _canvasSize = Size.zero;
  int _warmupTicks = 0;
  final Map<String, ui.Image> _avatarImages = {};

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  Future<void> _loadAvatars() async {
    for (final node in _nodes) {
      if (node.avatarPath == null) continue;
      if (_avatarImages.containsKey(node.id)) continue;
      final file = File(node.avatarPath!);
      if (!file.existsSync()) continue;
      try {
        final bytes = await file.readAsBytes();
        final codec = await ui.instantiateImageCodec(
          bytes,
          targetWidth: 64,
          targetHeight: 64,
        );
        final frame = await codec.getNextFrame();
        if (mounted) setState(() => _avatarImages[node.id] = frame.image);
      } catch (_) {}
    }
  }

  void _buildGraph(Size size) {
    if (size == _canvasSize && _nodes.isNotEmpty) return;
    _canvasSize = size;
    _nodes.clear();
    _links.clear();
    _warmupTicks = 0;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rng = Random(42);
    _nodes.add(
      _PhysicsNode(
        id: 'system',
        type: _NodeType.system,
        label: 'My System',
        color: widget.data.systemColour,
        pos: Offset(cx, cy),
      ),
    );
    final subsystems = widget.data.subsystems;
    final subsystemR = min(size.width, size.height) * 0.28;
    final topLevel = subsystems
        .where((s) => s.parentSubsystemId == null)
        .toList();
    final childSubs = subsystems
        .where((s) => s.parentSubsystemId != null)
        .toList();
    final ssPositions = <int, Offset>{};
    for (var si = 0; si < topLevel.length; si++) {
      final ss = topLevel[si];
      final angle = (si / topLevel.length) * 2 * pi - pi / 2;
      final ssColor = _parseColor(ss.colour);
      final ssPos = Offset(
        cx + cos(angle) * subsystemR,
        cy + sin(angle) * subsystemR,
      );
      ssPositions[ss.subsystemId] = ssPos;
      _nodes.add(
        _PhysicsNode(
          id: 'ss_${ss.subsystemId}',
          type: _NodeType.subsystem,
          label: ss.name,
          color: ssColor,
          parentId: 'system',
          pos: ssPos,
          avatarPath: ss.avatarPath,
        ),
      );
      _links.add(
        _PhysicsLink(
          source: 'system',
          target: 'ss_${ss.subsystemId}',
          idealDist: subsystemR,
          strength: 0.06,
        ),
      );
    }
    for (var ci = 0; ci < childSubs.length; ci++) {
      final ss = childSubs[ci];
      final ssColor = _parseColor(ss.colour);
      final parentPos = ssPositions[ss.parentSubsystemId] ?? Offset(cx, cy);
      final parentId = ss.parentSubsystemId != null
          ? 'ss_${ss.parentSubsystemId}'
          : 'system';
      final angle = (ci / max(childSubs.length, 1)) * 2 * pi - pi / 2;
      final ssPos = Offset(
        parentPos.dx + cos(angle) * 70,
        parentPos.dy + sin(angle) * 70,
      );
      ssPositions[ss.subsystemId] = ssPos;
      _nodes.add(
        _PhysicsNode(
          id: 'ss_${ss.subsystemId}',
          type: _NodeType.subsystem,
          label: ss.name,
          color: ssColor,
          parentId: parentId,
          pos: ssPos,
          avatarPath: ss.avatarPath,
        ),
      );
      _links.add(
        _PhysicsLink(
          source: parentId,
          target: 'ss_${ss.subsystemId}',
          idealDist: 70,
          strength: 0.09,
        ),
      );
    }
    final addedAlterIds = <String>{};
    for (final ss in subsystems) {
      final ssColor = _parseColor(ss.colour);
      final ssPos = ssPositions[ss.subsystemId] ?? Offset(cx, cy);
      final alters = widget.data.altersForSubsystem(ss.subsystemId);
      for (var ai = 0; ai < alters.length; ai++) {
        final alt = alters[ai];
        final nodeId = 'alt_${alt.alterId}';
        final altColor = alt.colour != null && alt.colour!.isNotEmpty
            ? _parseColor(alt.colour)
            : ssColor;
        final aAngle = (ai / max(alters.length, 1)) * 2 * pi - pi / 2;
        final aR = 75.0 + rng.nextDouble() * 20;
        if (!addedAlterIds.contains(nodeId)) {
          _nodes.add(
            _PhysicsNode(
              id: nodeId,
              type: _NodeType.alter,
              label: alt.name,
              sublabel: alt.pronouns,
              color: altColor,
              parentId: 'ss_${ss.subsystemId}',
              avatarPath: alt.avatarPath,
              pos: Offset(
                ssPos.dx + cos(aAngle) * aR,
                ssPos.dy + sin(aAngle) * aR,
              ),
              vel: Offset(rng.nextDouble() - 0.5, rng.nextDouble() - 0.5),
            ),
          );
          addedAlterIds.add(nodeId);
        }
        _links.add(
          _PhysicsLink(
            source: 'ss_${ss.subsystemId}',
            target: nodeId,
            idealDist: 75,
            strength: 0.08,
          ),
        );
      }
    }
  }

  void _onTick(Duration _) {
    if (_canvasSize == Size.zero) return;
    final a11y = context.read<AccessibilityService>();
    if (a11y.reducedMotion) {
      if (_warmupTicks < 2) _simulate();
      if (mounted) setState(() {});
      return;
    }
    _simulate();
    if (mounted) setState(() {});
  }

  void _simulate() {
    final cx = _canvasSize.width / 2;
    final cy = _canvasSize.height / 2;
    final alpha = _warmupTicks < 300 ? 1.0 : 0.3;
    _warmupTicks++;
    final posMap = {for (final n in _nodes) n.id: n.pos};
    for (final node in _nodes) {
      if (node.pinned) continue;
      var fx = 0.0, fy = 0.0;
      if (node.type != _NodeType.system) {
        final gStr = node.type == _NodeType.subsystem ? 0.012 : 0.006;
        fx += (cx - node.pos.dx) * gStr * alpha;
        fy += (cy - node.pos.dy) * gStr * alpha;
      }
      for (final link in _links) {
        String? otherId;
        if (link.source == node.id) otherId = link.target;
        if (link.target == node.id) otherId = link.source;
        if (otherId == null) continue;
        final other = posMap[otherId];
        if (other == null) continue;
        final dx = other.dx - node.pos.dx;
        final dy = other.dy - node.pos.dy;
        final dist = sqrt(dx * dx + dy * dy).clamp(1.0, double.infinity);
        final f = (dist - link.idealDist) * link.strength * alpha * 0.4;
        fx += (dx / dist) * f;
        fy += (dy / dist) * f;
      }
      for (final other in _nodes) {
        if (other.id == node.id) continue;
        final dx = node.pos.dx - other.pos.dx;
        final dy = node.pos.dy - other.pos.dy;
        final dist = sqrt(dx * dx + dy * dy).clamp(1.0, double.infinity);
        final minD =
            (node.type == _NodeType.alter && other.type == _NodeType.alter)
            ? 52.0
            : 90.0;
        if (dist < minD) {
          final f = (minD - dist) / dist * 0.6 * alpha;
          fx += dx * f;
          fy += dy * f;
        }
      }
      const margin = 55.0;
      if (node.pos.dx < margin) fx += (margin - node.pos.dx) * 0.15;
      if (node.pos.dx > _canvasSize.width - margin)
        fx += (_canvasSize.width - margin - node.pos.dx) * 0.15;
      if (node.pos.dy < margin) fy += (margin - node.pos.dy) * 0.15;
      if (node.pos.dy > _canvasSize.height - margin)
        fy += (_canvasSize.height - margin - node.pos.dy) * 0.15;
      node.vel = Offset((node.vel.dx + fx) * 0.76, (node.vel.dy + fy) * 0.76);
      node.pos += node.vel;
    }
  }

  _PhysicsNode? _nodeAt(Offset pos) {
    for (final n in _nodes.reversed) {
      if ((n.pos - pos).distance <= n.radius + 8) return n;
    }
    return null;
  }

  void _onPanStart(DragStartDetails d) {
    final hit = _nodeAt(d.localPosition);
    if (hit != null)
      setState(() {
        _dragging = hit;
        hit.pinned = true;
        _dragOffset = hit.pos - d.localPosition;
        _velHistory.clear();
      });
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_dragging == null) return;
    _velHistory.add((d.localPosition, DateTime.now().millisecondsSinceEpoch));
    if (_velHistory.length > 6) _velHistory.removeAt(0);
    setState(() => _dragging!.pos = d.localPosition + _dragOffset);
  }

  void _onPanEnd(DragEndDetails d) {
    if (_dragging == null) return;
    Offset flickVel = Offset.zero;
    if (_velHistory.length >= 2) {
      final a = _velHistory.first;
      final b = _velHistory.last;
      final dt = (b.$2 - a.$2).clamp(1, 999);
      flickVel = (b.$1 - a.$1) / dt.toDouble() * 14;
    }
    setState(() {
      _dragging!.vel = flickVel;
      _dragging!.pinned = false;
      _dragging = null;
      _velHistory.clear();
    });
  }

  void _onTapUp(TapUpDetails d) {
    final hit = _nodeAt(d.localPosition);
    setState(() => _selected = hit == _selected ? null : hit);
  }

  Color _parseColor(String? hex) {
    final a11y = context.read<AccessibilityService>();
    if (hex == null) return a11y.primaryColor;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return a11y.primaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final wasEmpty = _nodes.isEmpty;
        _buildGraph(size);
        if (wasEmpty && _nodes.isNotEmpty) _loadAvatars();
        return GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          onTapUp: _onTapUp,
          child: Stack(
            children: [
              CustomPaint(
                size: size,
                painter: _TreePainter(
                  nodes: _nodes,
                  links: _links,
                  selected: _selected,
                  nodeBg: a11y.cardBackground,
                  labelColor: a11y.primaryText,
                  avatarImages: _avatarImages,
                ),
              ),
              if (_selected != null)
                Positioned(
                  top: 12,
                  right: 12,
                  child: _InfoPanel(
                    node: _selected!,
                    data: widget.data,
                    onClose: () => setState(() => _selected = null),
                    a11y: a11y,
                  ),
                ),
              Positioned(bottom: 16, left: 16, child: _Legend(a11y: a11y)),
            ],
          ),
        );
      },
    );
  }
}

class _TreePainter extends CustomPainter {
  final List<_PhysicsNode> nodes;
  final List<_PhysicsLink> links;
  final _PhysicsNode? selected;
  final Color nodeBg;
  final Color labelColor;
  final Map<String, ui.Image> avatarImages;

  _TreePainter({
    required this.nodes,
    required this.links,
    this.selected,
    required this.nodeBg,
    required this.labelColor,
    required this.avatarImages,
  });

  final _linePaint = Paint()..style = PaintingStyle.stroke;
  final _circlePaint = Paint();
  final _glowPaint = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

  @override
  void paint(Canvas canvas, Size size) {
    final nodeMap = {for (final n in nodes) n.id: n};
    for (final link in links) {
      final src = nodeMap[link.source];
      final tgt = nodeMap[link.target];
      if (src == null || tgt == null) continue;
      final isHighlighted =
          selected != null &&
          (selected!.id == link.source || selected!.id == link.target);
      _linePaint
        ..color = tgt.color.withValues(alpha: isHighlighted ? 0.65 : 0.18)
        ..strokeWidth = isHighlighted ? 2.0 : 1.0;
      canvas.drawLine(src.pos, tgt.pos, _linePaint);
    }
    final drawOrder = [
      ...nodes.where((n) => n.type == _NodeType.alter),
      ...nodes.where((n) => n.type == _NodeType.subsystem),
      ...nodes.where((n) => n.type == _NodeType.system),
    ];
    for (final node in drawOrder) {
      final isSelected = selected?.id == node.id;
      if (isSelected || node.type == _NodeType.system) {
        _glowPaint.color = node.color.withValues(alpha: 0.35);
        canvas.drawCircle(node.pos, node.radius + 10, _glowPaint);
      }
      switch (node.type) {
        case _NodeType.system:
          _drawSystemNode(canvas, node, isSelected);
        case _NodeType.subsystem:
          _drawSubsystemNode(canvas, node, isSelected);
        case _NodeType.alter:
          _drawAlterNode(canvas, node, isSelected);
      }
    }
  }

  void _drawSystemNode(Canvas canvas, _PhysicsNode node, bool isSelected) {
    _circlePaint
      ..style = PaintingStyle.fill
      ..color = nodeBg;
    canvas.drawCircle(node.pos, node.radius, _circlePaint);
    _linePaint
      ..color = node.color.withValues(alpha: isSelected ? 1.0 : 0.8)
      ..strokeWidth = isSelected ? 3.0 : 2.0;
    canvas.drawCircle(node.pos, node.radius, _linePaint);
    _drawDashedCircle(
      canvas,
      node.pos,
      node.radius + 8,
      node.color.withValues(alpha: 0.25),
      3,
      4,
    );
    _drawLabel(canvas, node.pos, node.label, node.color, 11, bold: true);
  }

  void _drawSubsystemNode(Canvas canvas, _PhysicsNode node, bool isSelected) {
    _circlePaint
      ..style = PaintingStyle.fill
      ..color = node.color.withValues(alpha: isSelected ? 0.25 : 0.12);
    canvas.drawCircle(node.pos, node.radius, _circlePaint);
    _linePaint
      ..color = node.color.withValues(alpha: isSelected ? 0.9 : 0.6)
      ..strokeWidth = isSelected ? 2.5 : 1.5;
    canvas.drawCircle(node.pos, node.radius, _linePaint);
    if (isSelected)
      _drawDashedCircle(
        canvas,
        node.pos,
        node.radius + 5,
        node.color.withValues(alpha: 0.5),
        4,
        3,
      );
    final img = avatarImages[node.id];
    if (img != null) {
      canvas.save();
      canvas.clipPath(
        Path()..addOval(
          Rect.fromCircle(center: node.pos, radius: node.radius - 1.5),
        ),
      );
      paintImage(
        canvas: canvas,
        rect: Rect.fromCircle(center: node.pos, radius: node.radius - 1.5),
        image: img,
        fit: BoxFit.cover,
      );
      canvas.restore();
      _linePaint
        ..color = node.color.withValues(alpha: isSelected ? 0.9 : 0.6)
        ..strokeWidth = isSelected ? 2.5 : 1.5;
      canvas.drawCircle(node.pos, node.radius, _linePaint);
    } else {
      _drawLabel(canvas, node.pos, node.label, labelColor, 9, bold: true);
    }
  }

  void _drawAlterNode(Canvas canvas, _PhysicsNode node, bool isSelected) {
    _circlePaint
      ..style = PaintingStyle.fill
      ..color = node.color.withValues(alpha: isSelected ? 0.35 : 0.15);
    canvas.drawCircle(node.pos, node.radius, _circlePaint);
    _linePaint
      ..color = node.color.withValues(alpha: isSelected ? 0.9 : 0.55)
      ..strokeWidth = isSelected ? 2.0 : 1.0;
    canvas.drawCircle(node.pos, node.radius, _linePaint);
    final img = avatarImages[node.id];
    if (img != null) {
      canvas.save();
      canvas.clipPath(
        Path()..addOval(
          Rect.fromCircle(center: node.pos, radius: node.radius - 1.5),
        ),
      );
      paintImage(
        canvas: canvas,
        rect: Rect.fromCircle(center: node.pos, radius: node.radius - 1.5),
        image: img,
        fit: BoxFit.cover,
      );
      canvas.restore();
      _linePaint
        ..color = node.color.withValues(alpha: isSelected ? 0.9 : 0.55)
        ..strokeWidth = isSelected ? 2.0 : 1.0;
      canvas.drawCircle(node.pos, node.radius, _linePaint);
    } else {
      final initials = node.label.length >= 2
          ? node.label.substring(0, 2).toUpperCase()
          : node.label.toUpperCase();
      _drawLabel(canvas, node.pos, initials, node.color, 8, bold: true);
    }
    if (isSelected)
      _drawLabel(
        canvas,
        node.pos + const Offset(0, 28),
        node.label,
        labelColor,
        9,
        bold: false,
      );
  }

  void _drawLabel(
    Canvas canvas,
    Offset pos,
    String text,
    Color color,
    double fontSize, {
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
    double dashLen,
    double gapLen,
  ) {
    final circumference = 2 * pi * radius;
    final total = dashLen + gapLen;
    final steps = (circumference / total).floor();
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    for (var i = 0; i < steps; i++) {
      final startAngle = (i * total / circumference) * 2 * pi;
      final sweepAngle = (dashLen / circumference) * 2 * pi;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_TreePainter old) => true;
}

class _InfoPanel extends StatelessWidget {
  final _PhysicsNode node;
  final _TreeData data;
  final VoidCallback onClose;
  final AccessibilityService a11y;
  const _InfoPanel({
    required this.node,
    required this.data,
    required this.onClose,
    required this.a11y,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: a11y.cardBackground.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: node.color.withValues(alpha: 0.4)),
        boxShadow: [
          BoxShadow(color: node.color.withValues(alpha: 0.15), blurRadius: 16),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  node.label,
                  style: TextStyle(
                    color: a11y.primaryText,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: Icon(Icons.close, color: a11y.secondaryText, size: 16),
              ),
            ],
          ),
          if (node.sublabel != null) ...[
            const SizedBox(height: 3),
            Text(
              node.sublabel!,
              style: TextStyle(color: node.color, fontSize: 11),
            ),
          ],
          const SizedBox(height: 8),
          if (node.type == _NodeType.system) ...[
            _stat('Subsystems', '${data.subsystems.length}', a11y),
            _stat('Total alters', '${data.alters.length}', a11y),
          ],
          if (node.type == _NodeType.subsystem) ...[
            () {
              final ssId = int.tryParse(node.id.replaceFirst('ss_', ''));
              final alters = ssId != null
                  ? data.altersForSubsystem(ssId)
                  : <Alter>[];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_stat('Members', '${alters.length}', a11y)],
              );
            }(),
          ],
          if (node.type == _NodeType.alter) ...[
            if (node.sublabel != null && node.sublabel!.isNotEmpty)
              _stat('Pronouns', node.sublabel!, a11y),
          ],
        ],
      ),
    );
  }

  Widget _stat(String label, String value, AccessibilityService a11y) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Row(
          children: [
            Text(
              '$label  ',
              style: TextStyle(color: a11y.secondaryText, fontSize: 11),
            ),
            Text(
              value,
              style: TextStyle(
                color: a11y.primaryText,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}

class _Legend extends StatelessWidget {
  final AccessibilityService a11y;
  const _Legend({required this.a11y});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: a11y.cardBackground.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: a11y.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _row(Icons.circle_outlined, 'System core', a11y.primaryColor),
          const SizedBox(height: 4),
          _row(Icons.circle_outlined, 'Subsystem', Colors.white70),
          const SizedBox(height: 4),
          _row(Icons.circle, 'Alter', Colors.white38),
          const SizedBox(height: 6),
          Text(
            'drag to rearrange',
            style: TextStyle(color: a11y.secondaryText, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, Color color) => Row(
    children: [
      Icon(icon, color: color, size: 12),
      const SizedBox(width: 6),
      Text(label, style: TextStyle(color: a11y.secondaryText, fontSize: 11)),
    ],
  );
}

// ── Subsystem Modal ────────────────────────────────────────────────────────

class _SubsystemModal extends StatefulWidget {
  final Subsystem? existing;
  final int? defaultParentId;
  const _SubsystemModal({this.existing, this.defaultParentId});

  @override
  State<_SubsystemModal> createState() => _SubsystemModalState();
}

class _SubsystemModalState extends State<_SubsystemModal> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  Color? _selectedColour;
  int? _parentSubsystemId;
  List<Subsystem> _allSubsystems = [];

  bool get _isEditing => widget.existing != null;

  static const List<Color> _colourPresets = [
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
    Color(0xFF795548),
    Color(0xFF9E9E9E),
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _descController = TextEditingController(
      text: widget.existing?.description ?? '',
    );
    _parentSubsystemId =
        widget.existing?.parentSubsystemId ?? widget.defaultParentId;
    if (widget.existing?.colour != null) {
      try {
        _selectedColour = Color(
          int.parse(widget.existing!.colour!.replaceFirst('#', '0xFF')),
        );
      } catch (_) {}
    }
    _loadSubsystems();
  }

  Future<void> _loadSubsystems() async {
    final subs = await (db.select(
      db.subsystems,
    )..where((s) => s.systemId.equals(1))).get();
    if (mounted) setState(() => _allSubsystems = subs);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  String _colourToHex(Color c) =>
      '#${c.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

  Future<void> _save() async {
    final a11y = context.read<AccessibilityService>();
    if (_nameController.text.trim().isEmpty) return;
    final colour = _colourToHex(_selectedColour ?? a11y.primaryColor);
    if (_isEditing) {
      await (db.update(db.subsystems)
            ..where((s) => s.subsystemId.equals(widget.existing!.subsystemId)))
          .write(
            SubsystemsCompanion(
              name: Value(_nameController.text.trim()),
              description: Value(
                _descController.text.trim().isEmpty
                    ? null
                    : _descController.text.trim(),
              ),
              colour: Value(colour),
              parentSubsystemId: Value(_parentSubsystemId),
            ),
          );
    } else {
      await db
          .into(db.subsystems)
          .insert(
            SubsystemsCompanion(
              systemId: const Value(1),
              name: Value(_nameController.text.trim()),
              description: Value(
                _descController.text.trim().isEmpty
                    ? null
                    : _descController.text.trim(),
              ),
              colour: Value(colour),
              parentSubsystemId: Value(_parentSubsystemId),
            ),
          );
    }
    if (mounted) Navigator.pop(context);
  }

  String _buildParentPath(Subsystem ss) {
    final parts = <String>[ss.name];
    var current = ss;
    int depth = 0;
    while (current.parentSubsystemId != null && depth < 5) {
      final parent = _allSubsystems
          .where((s) => s.subsystemId == current.parentSubsystemId)
          .firstOrNull;
      if (parent == null) break;
      parts.insert(0, parent.name);
      current = parent;
      depth++;
    }
    return parts.join(' › ');
  }

  void _showParentPicker(AccessibilityService a11y, Color colour) {
    final searchCtrl = TextEditingController();
    final available = _allSubsystems
        .where((s) => s.subsystemId != widget.existing?.subsystemId)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final query = searchCtrl.text.toLowerCase();
          final filtered = query.isEmpty
              ? available
              : available
                    .where((s) => s.name.toLowerCase().contains(query))
                    .toList();
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: a11y.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Select Parent Subsystem',
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: searchCtrl,
                    autofocus: true,
                    onChanged: (_) => setSheet(() {}),
                    style: TextStyle(color: a11y.primaryText),
                    decoration: InputDecoration(
                      hintText: 'Search subsystems...',
                      hintStyle: TextStyle(color: a11y.secondaryText),
                      prefixIcon: Icon(Icons.search, color: a11y.secondaryText),
                      filled: true,
                      fillColor: a11y.cardBackground2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.45,
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      ListTile(
                        leading: Icon(
                          Icons.account_tree_outlined,
                          color: a11y.secondaryText,
                          size: 20,
                        ),
                        title: Text(
                          'None (top-level)',
                          style: TextStyle(color: a11y.secondaryText),
                        ),
                        trailing: _parentSubsystemId == null
                            ? Icon(Icons.check_circle, color: colour)
                            : null,
                        onTap: () {
                          setState(() => _parentSubsystemId = null);
                          Navigator.pop(ctx);
                        },
                      ),
                      Divider(color: a11y.dividerColor, height: 1),
                      ...filtered.map((s) {
                        final path = _buildParentPath(s);
                        final isSelected = _parentSubsystemId == s.subsystemId;
                        final ssColour = s.colour != null
                            ? Color(
                                int.tryParse(
                                      s.colour!.replaceFirst('#', '0xFF'),
                                    ) ??
                                    0xFF9B59B6,
                              )
                            : a11y.primaryColor;
                        return ListTile(
                          leading: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: ssColour.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                s.name[0].toUpperCase(),
                                style: TextStyle(
                                  color: ssColour,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            s.name,
                            style: TextStyle(color: a11y.primaryText),
                          ),
                          subtitle: s.parentSubsystemId != null
                              ? Text(
                                  path,
                                  style: TextStyle(
                                    color: a11y.secondaryText,
                                    fontSize: 11,
                                  ),
                                )
                              : null,
                          trailing: isSelected
                              ? Icon(Icons.check_circle, color: colour)
                              : null,
                          onTap: () {
                            setState(() => _parentSubsystemId = s.subsystemId);
                            Navigator.pop(ctx);
                          },
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickColour() async {
    final a11y = context.read<AccessibilityService>();
    final result = await showCustomColourPicker(
      context,
      currentColour: _selectedColour ?? a11y.primaryColor,
      presets: _colourPresets,
    );
    if (result != null) setState(() => _selectedColour = result);
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final effectiveColour = _selectedColour ?? a11y.primaryColor;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEditing ? 'Edit Subsystem' : 'New Subsystem',
              style: TextStyle(
                color: a11y.primaryText,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: a11y.primaryText),
              decoration: InputDecoration(
                labelText: 'Subsystem Name *',
                labelStyle: TextStyle(color: a11y.secondaryText),
                filled: true,
                fillColor: a11y.inputFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: effectiveColour),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: UseTemplateButton(
                controller: _descController,
                onInserted: () => setState(() {}),
                colour: effectiveColour,
              ),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _descController,
              maxLines: 3,
              style: TextStyle(color: a11y.primaryText),
              decoration: InputDecoration(
                labelText: 'Description',
                labelStyle: TextStyle(color: a11y.secondaryText),
                filled: true,
                fillColor: a11y.inputFill,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: effectiveColour),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_allSubsystems.isNotEmpty &&
                widget.defaultParentId == null) ...[
              GestureDetector(
                onTap: () => _showParentPicker(a11y, effectiveColour),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: a11y.inputFill,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Parent Subsystem (optional)',
                              style: TextStyle(
                                color: a11y.secondaryText,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 2),
                            if (_parentSubsystemId == null)
                              Text(
                                'None (top-level)',
                                style: TextStyle(color: a11y.secondaryText),
                              )
                            else
                              Builder(
                                builder: (context) {
                                  final parent = _allSubsystems
                                      .where(
                                        (s) =>
                                            s.subsystemId == _parentSubsystemId,
                                      )
                                      .firstOrNull;
                                  if (parent == null) {
                                    return Text(
                                      'None',
                                      style: TextStyle(
                                        color: a11y.secondaryText,
                                      ),
                                    );
                                  }
                                  final path = _buildParentPath(parent);
                                  return Text(
                                    path,
                                    style: TextStyle(
                                      color: a11y.primaryText,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_drop_down, color: a11y.secondaryText),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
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
                      color: effectiveColour,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: a11y.primaryColor, width: 2),
                    ),
                    child: const Icon(
                      Icons.palette_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '#${effectiveColour.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                  style: TextStyle(
                    color: effectiveColour,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _nameController.text.trim().isEmpty ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: effectiveColour,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _isEditing ? 'Save Changes' : 'Create Subsystem',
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
}

// ══════════════════════════════════════════════════════════════════════════════
// ── Subsystem Profile Page ────────────────────────────────────────────────────
// ══════════════════════════════════════════════════════════════════════════════

class SubsystemProfilePage extends StatefulWidget {
  final Subsystem subsystem;
  const SubsystemProfilePage({super.key, required this.subsystem});

  @override
  State<SubsystemProfilePage> createState() => _SubsystemProfilePageState();
}

class _SubsystemProfilePageState extends State<SubsystemProfilePage> {
  late Subsystem _ss;
  final Set<int> _selectedAlterIds = {};
  bool _selectMode = false;
  String _memberSearch = '';
  final _memberSearchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ss = widget.subsystem;
  }

  @override
  void dispose() {
    _memberSearchCtrl.dispose();
    super.dispose();
  }

  Color get _colour {
    if (_ss.colour == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(_ss.colour!.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  Color _alterColour(String? hex) {
    if (hex == null) return _colour;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return _colour;
    }
  }

  Future<List<Alter>> _getMembers() async {
    final rows = await (db.select(
      db.alterSubsystems,
    )..where((j) => j.subsystemId.equals(_ss.subsystemId))).get();
    final ids = rows.map((r) => r.alterId).toList();
    if (ids.isEmpty) return [];
    return (db.select(db.alters)
          ..where((a) => a.alterId.isIn(ids))
          ..where((a) => a.isArchived.equals(false))
          ..orderBy([(a) => OrderingTerm.asc(a.name)]))
        .get();
  }

  Future<void> _addAltersAction(
    BuildContext context,
    AccessibilityService a11y,
    List<Alter> currentMembers,
  ) async {
    final currentIds = currentMembers.map((a) => a.alterId).toSet();
    final all =
        await (db.select(db.alters)
              ..where((a) => a.isArchived.equals(false))
              ..orderBy([(a) => OrderingTerm.asc(a.name)]))
            .get();
    if (!mounted) return;
    final colour = _colour;
    final picked = <int>{...currentIds};
    final searchCtrl = TextEditingController();

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final q = searchCtrl.text.toLowerCase();
          final filtered = q.isEmpty
              ? all
              : all
                    .where(
                      (a) =>
                          (a.displayName ?? a.name).toLowerCase().contains(q) ||
                          a.name.toLowerCase().contains(q),
                    )
                    .toList();
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: a11y.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Add Members',
                        style: TextStyle(
                          color: a11y.primaryText,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(
                          'Save (${picked.length})',
                          style: TextStyle(
                            color: colour,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: TextField(
                    controller: searchCtrl,
                    autofocus: true,
                    onChanged: (_) => setSheet(() {}),
                    style: TextStyle(color: a11y.primaryText),
                    decoration: InputDecoration(
                      hintText: 'Search members...',
                      hintStyle: TextStyle(color: a11y.secondaryText),
                      prefixIcon: Icon(Icons.search, color: a11y.secondaryText),
                      filled: true,
                      fillColor: a11y.cardBackground2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(ctx).size.height * 0.5,
                  ),
                  child: filtered.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'No members found.',
                            style: TextStyle(color: a11y.secondaryText),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final alter = filtered[i];
                            final ac = _alterColour(alter.colour);
                            final isSelected = picked.contains(alter.alterId);
                            ImageProvider? img;
                            if (alter.avatarPath != null &&
                                File(alter.avatarPath!).existsSync()) {
                              img = FileImage(File(alter.avatarPath!));
                            } else if (alter.avatarUrl != null &&
                                alter.avatarUrl!.isNotEmpty) {
                              img = NetworkImage(alter.avatarUrl!);
                            }
                            return ListTile(
                              onTap: () => setSheet(() {
                                if (isSelected) {
                                  picked.remove(alter.alterId);
                                } else {
                                  picked.add(alter.alterId);
                                }
                              }),
                              leading: CircleAvatar(
                                radius: 18,
                                backgroundColor: ac,
                                backgroundImage: img,
                                child: img == null
                                    ? Text(
                                        alter.name[0].toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      )
                                    : null,
                              ),
                              title: Text(
                                alter.displayName ?? alter.name,
                                style: TextStyle(
                                  color: a11y.primaryText,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w400,
                                ),
                              ),
                              subtitle: alter.pronouns != null
                                  ? Text(
                                      alter.pronouns!,
                                      style: TextStyle(
                                        color: a11y.secondaryText,
                                        fontSize: 11,
                                      ),
                                    )
                                  : null,
                              trailing: isSelected
                                  ? Icon(Icons.check_circle, color: colour)
                                  : Icon(
                                      Icons.circle_outlined,
                                      color: a11y.dividerColor,
                                    ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );

    if (confirmed != true) return;

    for (final id in currentIds) {
      if (!picked.contains(id)) {
        await (db.delete(db.alterSubsystems)..where(
              (j) =>
                  j.alterId.equals(id) & j.subsystemId.equals(_ss.subsystemId),
            ))
            .go();
      }
    }
    for (final id in picked) {
      await db
          .into(db.alterSubsystems)
          .insertOnConflictUpdate(
            AlterSubsystemsCompanion(
              alterId: Value(id),
              subsystemId: Value(_ss.subsystemId),
            ),
          );
    }
    _refresh();
  }

  Future<void> _pickAvatar() async {
    final path = await ImageService.instance.pickAndSaveImage(
      'avatars',
      context: context,
      cropAspectRatio: 1.0,
    );
    if (path == null) return;
    await (db.update(db.subsystems)
          ..where((s) => s.subsystemId.equals(_ss.subsystemId)))
        .write(SubsystemsCompanion(avatarPath: Value(path)));
    _refresh();
  }

  Future<void> _pickBanner() async {
    final path = await ImageService.instance.pickAndSaveImage(
      'banners',
      context: context,
      cropAspectRatio: 3.0,
    );
    if (path == null) return;
    await (db.update(db.subsystems)
          ..where((s) => s.subsystemId.equals(_ss.subsystemId)))
        .write(SubsystemsCompanion(bannerPath: Value(path)));
    _refresh();
  }

  Future<void> _refresh() async {
    final updated = await (db.select(
      db.subsystems,
    )..where((s) => s.subsystemId.equals(_ss.subsystemId))).getSingleOrNull();
    if (updated != null && mounted) setState(() => _ss = updated);
  }

  void _openEditModal(AccessibilityService a11y) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SubsystemModal(existing: _ss),
    ).then((_) => _refresh());
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final colour = _colour;

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: a11y.cardBackground2,
            iconTheme: IconThemeData(color: a11y.primaryText),
            actions: [
              if (_ss.bannerPath != null)
                IconButton(
                  icon: Icon(
                    Icons.hide_image_outlined,
                    color: a11y.primaryText,
                  ),
                  tooltip: 'Remove banner',
                  onPressed: () async {
                    await (db.update(db.subsystems)
                          ..where((s) => s.subsystemId.equals(_ss.subsystemId)))
                        .write(
                          const SubsystemsCompanion(bannerPath: Value(null)),
                        );
                    _refresh();
                  },
                ),
              IconButton(
                icon: Icon(Icons.image_outlined, color: a11y.primaryText),
                tooltip: 'Change banner',
                onPressed: _pickBanner,
              ),
              IconButton(
                icon: Icon(Icons.edit_outlined, color: a11y.primaryText),
                tooltip: 'Edit subsystem',
                onPressed: () => _openEditModal(a11y),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (_ss.bannerPath != null &&
                      File(_ss.bannerPath!).existsSync())
                    Image.file(File(_ss.bannerPath!), fit: BoxFit.cover)
                  else
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colour.withValues(alpha: 0.8),
                            a11y.cardBackground2,
                          ],
                        ),
                      ),
                    ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: _pickAvatar,
                            child: Stack(
                              children: [
                                ClipOval(
                                  child: SizedBox(
                                    width: 72,
                                    height: 72,
                                    child:
                                        _ss.avatarPath != null &&
                                            File(_ss.avatarPath!).existsSync()
                                        ? Image.file(
                                            File(_ss.avatarPath!),
                                            width: 72,
                                            height: 72,
                                            fit: BoxFit.cover,
                                          )
                                        : CircleAvatar(
                                            radius: 36,
                                            backgroundColor: colour,
                                            child: Text(
                                              _ss.name[0].toUpperCase(),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 28,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: colour,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.black,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_outlined,
                                      color: Colors.white,
                                      size: 10,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _ss.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black54,
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (_ss.description != null && _ss.description!.isNotEmpty) ...[
                  _sectionTitle('About', colour),
                  _card(
                    a11y,
                    child: Text(
                      _ss.description!,
                      style: TextStyle(
                        color: a11y.primaryText,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                if (_ss.profileText != null && _ss.profileText!.isNotEmpty) ...[
                  _sectionTitle('Notes', colour),
                  _card(
                    a11y,
                    child: Text(
                      _ss.profileText!,
                      style: TextStyle(
                        color: a11y.primaryText,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                FutureBuilder<List<Subsystem>>(
                  future:
                      (db.select(db.subsystems)..where(
                            (s) => s.parentSubsystemId.equals(_ss.subsystemId),
                          ))
                          .get(),
                  builder: (context, childSnap) {
                    final children = childSnap.data ?? [];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _sectionTitle(
                              'Nested Folders (${children.length})',
                              colour,
                            ),
                            TextButton.icon(
                              onPressed: () => showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: a11y.cardBackground,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20),
                                  ),
                                ),
                                builder: (_) => _SubsystemModal(
                                  existing: null,
                                  defaultParentId: _ss.subsystemId,
                                ),
                              ).then((_) => setState(() {})),
                              icon: Icon(
                                Icons.create_new_folder_outlined,
                                color: colour,
                                size: 16,
                              ),
                              label: Text(
                                'New Folder',
                                style: TextStyle(color: colour, fontSize: 12),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (children.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Text(
                              'No nested folders yet. Tap New Folder to add one.',
                              style: TextStyle(
                                color: a11y.secondaryText,
                                fontSize: 12,
                              ),
                            ),
                          )
                        else ...[
                          ...children.map((child) {
                            final cc = _alterColour(child.colour);
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: a11y.cardBackground,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: cc.withValues(alpha: 0.3),
                                ),
                              ),
                              child: ListTile(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        SubsystemProfilePage(subsystem: child),
                                  ),
                                ).then((_) => setState(() {})),
                                leading: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: cc.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.folder_outlined,
                                    color: cc,
                                    size: 18,
                                  ),
                                ),
                                title: Text(
                                  child.name,
                                  style: TextStyle(
                                    color: a11y.primaryText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: child.description != null
                                    ? Text(
                                        child.description!,
                                        style: TextStyle(
                                          color: a11y.secondaryText,
                                          fontSize: 11,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      )
                                    : null,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit_outlined,
                                        color: a11y.secondaryText,
                                        size: 16,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () => showModalBottomSheet(
                                        context: context,
                                        isScrollControlled: true,
                                        backgroundColor: a11y.cardBackground,
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(20),
                                          ),
                                        ),
                                        builder: (_) =>
                                            _SubsystemModal(existing: child),
                                      ).then((_) => setState(() {})),
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Color(0xFFFF6B6B),
                                        size: 16,
                                      ),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            backgroundColor:
                                                a11y.cardBackground,
                                            title: Text(
                                              'Delete folder?',
                                              style: TextStyle(
                                                color: a11y.primaryText,
                                              ),
                                            ),
                                            content: Text(
                                              'This will also delete all nested folders inside it. Members will be unassigned but not deleted.',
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
                                        if (confirm == true) {
                                          await deleteSubsystemRecursive(
                                            child.subsystemId,
                                          );
                                          setState(() {});
                                        }
                                      },
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.chevron_right,
                                      color: a11y.dividerColor,
                                      size: 18,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 8),
                        ],
                      ],
                    );
                  },
                ),

                FutureBuilder<List<Alter>>(
                  future: _getMembers(),
                  builder: (context, snap) {
                    final allMembers = snap.data ?? [];
                    final filtered = _memberSearch.isEmpty
                        ? allMembers
                        : allMembers
                              .where(
                                (a) =>
                                    (a.displayName ?? a.name)
                                        .toLowerCase()
                                        .contains(_memberSearch) ||
                                    a.name.toLowerCase().contains(
                                      _memberSearch,
                                    ),
                              )
                              .toList();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _sectionTitle(
                              'Members (${allMembers.length})',
                              colour,
                            ),
                            if (_selectMode)
                              Row(
                                children: [
                                  TextButton(
                                    onPressed: () => setState(() {
                                      if (_selectedAlterIds.length ==
                                          allMembers.length) {
                                        _selectedAlterIds.clear();
                                      } else {
                                        _selectedAlterIds.addAll(
                                          allMembers.map((a) => a.alterId),
                                        );
                                      }
                                    }),
                                    child: Text(
                                      'All',
                                      style: TextStyle(
                                        color: colour,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          backgroundColor: a11y.cardBackground,
                                          title: Text(
                                            'Remove ${_selectedAlterIds.length} member(s)?',
                                            style: TextStyle(
                                              color: a11y.primaryText,
                                            ),
                                          ),
                                          content: Text(
                                            'They will be unassigned from this subsystem.',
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
                                                'Remove',
                                                style: TextStyle(
                                                  color: Color(0xFFFF6B6B),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        for (final id in _selectedAlterIds) {
                                          await (db.delete(db.alterSubsystems)
                                                ..where(
                                                  (j) =>
                                                      j.alterId.equals(id) &
                                                      j.subsystemId.equals(
                                                        _ss.subsystemId,
                                                      ),
                                                ))
                                              .go();
                                        }
                                        setState(() {
                                          _selectedAlterIds.clear();
                                          _selectMode = false;
                                        });
                                        _refresh();
                                      }
                                    },
                                    child: const Text(
                                      'Remove',
                                      style: TextStyle(
                                        color: Color(0xFFFF6B6B),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.close,
                                      color: a11y.secondaryText,
                                      size: 18,
                                    ),
                                    onPressed: () => setState(() {
                                      _selectedAlterIds.clear();
                                      _selectMode = false;
                                    }),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              )
                            else
                              TextButton.icon(
                                onPressed: () {
                                  final a11yCtx = context
                                      .read<AccessibilityService>();
                                  _addAltersAction(
                                    context,
                                    a11yCtx,
                                    allMembers,
                                  );
                                },
                                icon: Icon(
                                  Icons.person_add_outlined,
                                  color: colour,
                                  size: 16,
                                ),
                                label: Text(
                                  'Add',
                                  style: TextStyle(color: colour, fontSize: 12),
                                ),
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        TextField(
                          controller: _memberSearchCtrl,
                          onChanged: (v) =>
                              setState(() => _memberSearch = v.toLowerCase()),
                          style: TextStyle(color: a11y.primaryText),
                          decoration: InputDecoration(
                            hintText: 'Search members...',
                            hintStyle: TextStyle(color: a11y.secondaryText),
                            prefixIcon: Icon(
                              Icons.search,
                              color: a11y.secondaryText,
                              size: 18,
                            ),
                            suffixIcon: _memberSearch.isNotEmpty
                                ? IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      color: a11y.secondaryText,
                                      size: 16,
                                    ),
                                    onPressed: () => setState(() {
                                      _memberSearch = '';
                                      _memberSearchCtrl.clear();
                                    }),
                                  )
                                : null,
                            filled: true,
                            fillColor: a11y.cardBackground2,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: colour),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        if (filtered.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              allMembers.isEmpty
                                  ? 'No members assigned yet.'
                                  : 'No results.',
                              style: TextStyle(color: a11y.secondaryText),
                            ),
                          )
                        else
                          ...filtered.map((alt) {
                            final ac = _alterColour(alt.colour);
                            final isSelected = _selectedAlterIds.contains(
                              alt.alterId,
                            );
                            ImageProvider? img;
                            if (alt.avatarPath != null &&
                                File(alt.avatarPath!).existsSync()) {
                              img = FileImage(File(alt.avatarPath!));
                            } else if (alt.avatarUrl != null &&
                                alt.avatarUrl!.isNotEmpty) {
                              img = NetworkImage(alt.avatarUrl!);
                            }
                            return GestureDetector(
                              onLongPress: () => setState(() {
                                _selectMode = true;
                                _selectedAlterIds.add(alt.alterId);
                              }),
                              onTap: _selectMode
                                  ? () => setState(() {
                                      if (isSelected) {
                                        _selectedAlterIds.remove(alt.alterId);
                                      } else {
                                        _selectedAlterIds.add(alt.alterId);
                                      }
                                      if (_selectedAlterIds.isEmpty) {
                                        _selectMode = false;
                                      }
                                    })
                                  : () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            AlterProfilePage(alter: alt),
                                      ),
                                    ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? ac.withValues(alpha: 0.15)
                                      : a11y.cardBackground,
                                  borderRadius: BorderRadius.circular(14),
                                  border: isSelected
                                      ? Border.all(color: ac, width: 1.5)
                                      : null,
                                ),
                                child: Row(
                                  children: [
                                    isSelected
                                        ? CircleAvatar(
                                            radius: 20,
                                            backgroundColor: ac,
                                            child: const Icon(
                                              Icons.check,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          )
                                        : CircleAvatar(
                                            radius: 20,
                                            backgroundColor: ac,
                                            backgroundImage: img,
                                            child: img == null
                                                ? Text(
                                                    alt.name[0].toUpperCase(),
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w700,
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
                                            alt.displayName ?? alt.name,
                                            style: TextStyle(
                                              color: a11y.primaryText,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          if (alt.pronouns != null)
                                            Text(
                                              alt.pronouns!,
                                              style: TextStyle(
                                                color: a11y.secondaryText,
                                                fontSize: 12,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (!_selectMode)
                                      Icon(
                                        Icons.chevron_right,
                                        color: a11y.dividerColor,
                                        size: 18,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, Color colour) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: TextStyle(
        color: colour,
        fontWeight: FontWeight.w800,
        fontSize: 13,
        letterSpacing: 1.2,
      ),
    ),
  );

  Widget _card(AccessibilityService a11y, {required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      color: a11y.cardBackground,
      borderRadius: BorderRadius.circular(16),
    ),
    child: child,
  );
}
