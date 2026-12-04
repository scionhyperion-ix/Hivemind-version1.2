import '../widgets/system_status_card.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value, OrderingTerm, Expression;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'alter_profile.dart';
import 'fronting.dart';
import 'edit_front_sheet.dart';
import 'archived_members.dart';
import 'tags.dart';
import 'subsystems.dart';
import 'relationships.dart';
import '../services/import_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  final VoidCallback? onNavigateToJournal;
  const DashboardPage({super.key, this.onNavigateToJournal});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  Future<String?> _getSystemName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('sys_name');
  }

  Stream<List<Alter>> get _pinnedAltersStream =>
      (db.select(db.alters)
            ..where(
              (a) => Expression.and([
                a.isPinned.equals(true),
                a.isArchived.equals(false),
              ]),
            )
            ..orderBy([(a) => OrderingTerm.asc(a.name)]))
          .watch();

  Stream<List<FrontEntry>> get _activeFrontersStream =>
      (db.select(db.frontEntries)
            ..where(
              (f) => Expression.and([f.systemId.equals(1), f.endTime.isNull()]),
            )
            ..orderBy([(f) => OrderingTerm.desc(f.startTime)]))
          .watch();

  Stream<List<JournalEntry>> get _recentJournalStream =>
      (db.select(db.journalEntries)
            ..where((j) => j.systemId.equals(1))
            ..orderBy([(j) => OrderingTerm.desc(j.createdAt)])
            ..limit(3))
          .watch();

  Future<Map<int, Alter>> _getAltersMap(List<FrontEntry> entries) async {
    final ids = entries.map((e) => e.alterId).toSet().toList();
    final alters = await (db.select(
      db.alters,
    )..where((a) => a.alterId.isIn(ids))).get();
    return {for (final a in alters) a.alterId: a};
  }

  Future<Map<String, dynamic>> _getStats() async {
    final allEntries =
        await (db.select(db.frontEntries)
              ..where((f) => f.systemId.equals(1))
              ..orderBy([(f) => OrderingTerm.desc(f.startTime)]))
            .get();

    final totalFronts = allEntries.length;

    final today = DateTime.now();
    final todayFronts = allEntries.where((e) {
      final local = e.startTime.toLocal();
      return local.year == today.year &&
          local.month == today.month &&
          local.day == today.day;
    }).length;

    return {'totalFronts': totalFronts, 'todayFronts': todayFronts};
  }

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatDuration(DateTime start) {
    final diff = DateTime.now().difference(start);
    if (diff.inDays > 0) return '${diff.inDays}d ${diff.inHours % 24}h';
    if (diff.inHours > 0) return '${diff.inHours}h ${diff.inMinutes % 60}m';
    return '${diff.inMinutes}m';
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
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

  void _onMenuSelected(String value) {
    Widget page;
    switch (value) {
      case 'archived':
        page = const ArchivedMembersPage();
        break;
      case 'tags':
        page = const TagsPage();
        break;
      case 'tree':
        page = const SubsystemTreePage();
        break;
      case 'relationships':
        page = const RelationshipsPage();
        break;
      case 'import':
        page = const ImportPage();
        break;
      default:
        return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String label,
    AccessibilityService a11y,
  ) => PopupMenuItem<String>(
    value: value,
    child: Row(
      children: [
        Icon(icon, color: a11y.primaryColor, size: 18),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: a11y.primaryText)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => ListView(
            padding: EdgeInsets.fromLTRB(
              constraints.maxWidth > 800
                  ? (constraints.maxWidth - 768) / 2
                  : 16,
              24,
              constraints.maxWidth > 800
                  ? (constraints.maxWidth - 768) / 2
                  : 16,
              32,
            ),
            children: [
              // ── Header: greeting + system name + overflow menu ────────────
              FutureBuilder<String?>(
                future: _getSystemName(),
                builder: (context, snap) {
                  final systemName = snap.data;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: TextStyle(
                                color: a11y.secondaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (systemName != null && systemName.isNotEmpty)
                                  ? systemName
                                  : 'My System',
                              style: TextStyle(
                                color: a11y.primaryText,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert, color: a11y.secondaryText),
                        color: a11y.cardBackground2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(color: a11y.dividerColor),
                        ),
                        onSelected: _onMenuSelected,
                        itemBuilder: (context) => [
                          _menuItem(
                            'tags',
                            Icons.label_outline,
                            'Manage Tags',
                            a11y,
                          ),
                          _menuItem(
                            'archived',
                            Icons.archive_outlined,
                            'Archived Members',
                            a11y,
                          ),
                          _menuItem(
                            'tree',
                            Icons.account_tree_outlined,
                            'System Tree',
                            a11y,
                          ),
                          _menuItem(
                            'relationships',
                            Icons.hub_outlined,
                            'Relationships',
                            a11y,
                          ),
                          _menuItem(
                            'import',
                            Icons.download_outlined,
                            'Import Members',
                            a11y,
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // ── Quick actions ───────────────────────────────────────────────
              LayoutBuilder(
                builder: (context, constraints) {
                  final actions = [
                    _QuickActionButton(
                      icon: Icons.swap_horiz,
                      label: 'Switch Front',
                      emphasized: true,
                      a11y: a11y,
                      onTap: _openSwitchModal,
                    ),
                    _QuickActionButton(
                      icon: Icons.edit_note,
                      label: 'New Entry',
                      a11y: a11y,
                      onTap: () => widget.onNavigateToJournal?.call(),
                    ),
                  ];
                  if (constraints.maxWidth < 340 ||
                      MediaQuery.textScalerOf(context).scale(14) > 18) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        actions[0],
                        const SizedBox(height: 12),
                        actions[1],
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: actions[0]),
                      const SizedBox(width: 12),
                      Expanded(child: actions[1]),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // ── Pinned ───────────────────────────────────────────────────────
              StreamBuilder<List<Alter>>(
                stream: _pinnedAltersStream,
                builder: (context, snapshot) {
                  final pinned = snapshot.data ?? [];
                  if (pinned.isEmpty) return const SizedBox();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle(title: 'Pinned', a11y: a11y),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 92,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: pinned.length,
                          itemBuilder: (context, index) {
                            final alter = pinned[index];
                            return Padding(
                              padding: const EdgeInsets.only(right: 16),
                              child: _PinnedAvatar(
                                alter: alter,
                                parseColour: _parseColour,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AlterProfilePage(alter: alter),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),

              // ── Currently fronting ──────────────────────────────────────────
              const SystemStatusCard(),
              const SizedBox(height: 16),
              _SectionTitle(title: 'Currently Fronting', a11y: a11y),
              const SizedBox(height: 8),
              StreamBuilder<List<FrontEntry>>(
                stream: _activeFrontersStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();
                  final active = snapshot.data!;
                  if (active.isEmpty) {
                    return _FlatCard(
                      a11y: a11y,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'No one is marked as fronting yet.',
                          style: TextStyle(color: a11y.secondaryText),
                        ),
                      ),
                    );
                  }
                  return FutureBuilder<Map<int, Alter>>(
                    future: _getAltersMap(active),
                    builder: (context, snap) {
                      if (!snap.hasData) return const SizedBox();
                      final alters = snap.data!;
                      return Column(
                        children: active.map((entry) {
                          final alter = alters[entry.alterId];
                          if (alter == null) return const SizedBox();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _FrontingRow(
                              alter: alter,
                              entry: entry,
                              a11y: a11y,
                              parseColour: _parseColour,
                              formatDuration: _formatDuration,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AlterProfilePage(alter: alter),
                                ),
                              ),
                              onEndFront: () async {
                                await (db.update(db.frontEntries)..where(
                                      (f) => f.entryId.equals(entry.entryId),
                                    ))
                                    .write(
                                      FrontEntriesCompanion(
                                        endTime: Value(DateTime.now().toUtc()),
                                      ),
                                    );
                              },
                            ),
                          );
                        }).toList(),
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 24),

              // ── Stats (2 per row) ────────────────────────────────────────────
              _SectionTitle(title: 'Stats', a11y: a11y),
              const SizedBox(height: 8),
              FutureBuilder<Map<String, dynamic>>(
                future: _getStats(),
                builder: (context, snap) {
                  if (!snap.hasData) return const SizedBox();
                  final stats = snap.data!;

                  return Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Total Fronts',
                          value: '${stats['totalFronts']}',
                          icon: Icons.swap_horiz,
                          colour: a11y.primaryColor,
                          a11y: a11y,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Today',
                          value: '${stats['todayFronts']}',
                          icon: Icons.today,
                          colour: a11y.primaryColor,
                          a11y: a11y,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              // ── Recent journal ───────────────────────────────────────────────
              _SectionTitle(title: 'Recent Journal', a11y: a11y),
              const SizedBox(height: 8),
              StreamBuilder<List<JournalEntry>>(
                stream: _recentJournalStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();
                  final entries = snapshot.data!;
                  if (entries.isEmpty) {
                    return _FlatCard(
                      a11y: a11y,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'No journal entries yet.',
                          style: TextStyle(color: a11y.secondaryText),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _FlatCard(
                          a11y: a11y,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.title ?? 'Untitled',
                                        style: TextStyle(
                                          color: a11y.primaryText,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _formatJournalDate(entry.createdAt),
                                        style: TextStyle(
                                          color: a11y.secondaryText,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (entry.isPrivate)
                                  Icon(
                                    Icons.lock,
                                    color: a11y.secondaryText,
                                    size: 14,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatJournalDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today at ${_formatTime(dt)}';
    if (diff.inDays == 1) return 'Yesterday at ${_formatTime(dt)}';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

// ── Shared flat card style ────────────────────────────────────────────────────

class _FlatCard extends StatelessWidget {
  final Widget child;
  final AccessibilityService a11y;
  const _FlatCard({required this.child, required this.a11y});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: a11y.dividerColor),
      ),
      child: child,
    );
  }
}

class _TappableFlatCard extends StatelessWidget {
  final Widget child;
  final AccessibilityService a11y;
  final VoidCallback? onTap;
  const _TappableFlatCard({
    required this.child,
    required this.a11y,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: a11y.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: a11y.dividerColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final AccessibilityService a11y;
  const _SectionTitle({required this.title, required this.a11y});
  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      title,
      style: TextStyle(
        color: a11y.primaryText,
        fontWeight: FontWeight.w700,
        fontSize: 16,
      ),
    ),
  );
}

// ── Quick action button (flat, consistent style) ───────────────────────────────

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final AccessibilityService a11y;
  final VoidCallback onTap;
  final bool emphasized;
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.a11y,
    required this.onTap,
    this.emphasized = false,
  });
  @override
  Widget build(BuildContext context) {
    final foreground = emphasized ? a11y.onPrimaryColor : a11y.primaryText;
    return Material(
      color: emphasized ? a11y.primaryColor : a11y.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: emphasized ? a11y.primaryColor : a11y.dividerColor,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: foreground, size: 20),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Pinned member: circle avatar + name, no card chrome ────────────────────────

class _PinnedAvatar extends StatelessWidget {
  final Alter alter;
  final Color Function(String?) parseColour;
  final VoidCallback onTap;
  const _PinnedAvatar({
    required this.alter,
    required this.parseColour,
    required this.onTap,
  });

  bool _fileExists(String? path) => path != null && File(path).existsSync();

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final colour = parseColour(alter.colour);
    final hasAvatar = _fileExists(alter.avatarPath);
    final hasNetworkAvatar =
        !hasAvatar && (alter.avatarUrl?.isNotEmpty == true);
    final label = alter.displayName ?? alter.name;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: colour,
              backgroundImage: hasAvatar
                  ? FileImage(File(alter.avatarPath!))
                  : hasNetworkAvatar
                  ? NetworkImage(alter.avatarUrl!) as ImageProvider
                  : null,
              child: (!hasAvatar && !hasNetworkAvatar)
                  ? Text(
                      label[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: a11y.primaryText,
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

// ── Currently-fronting row (flat, consistent card) ──────────────────────────────

class _FrontingRow extends StatelessWidget {
  final Alter alter;
  final FrontEntry entry;
  final AccessibilityService a11y;
  final Color Function(String?) parseColour;
  final String Function(DateTime) formatDuration;
  final VoidCallback onTap;
  final VoidCallback onEndFront;
  const _FrontingRow({
    required this.alter,
    required this.entry,
    required this.a11y,
    required this.parseColour,
    required this.formatDuration,
    required this.onTap,
    required this.onEndFront,
  });

  bool _fileExists(String? path) => path != null && File(path).existsSync();

  @override
  Widget build(BuildContext context) {
    final colour = parseColour(alter.colour);
    final hasAvatar = _fileExists(alter.avatarPath);
    final hasNetworkAvatar =
        !hasAvatar && (alter.avatarUrl?.isNotEmpty == true);
    final label = alter.displayName ?? alter.name;

    return _TappableFlatCard(
      a11y: a11y,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: colour,
              backgroundImage: hasAvatar
                  ? FileImage(File(alter.avatarPath!))
                  : hasNetworkAvatar
                  ? NetworkImage(alter.avatarUrl!) as ImageProvider
                  : null,
              child: (!hasAvatar && !hasNetworkAvatar)
                  ? Text(
                      label[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Fronting for ${formatDuration(entry.startTime)}',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Edit ongoing front',
              onPressed: () => showEditFrontSheet(context, entry),
              icon: Icon(Icons.edit_outlined, color: a11y.secondaryText),
            ),
            IconButton(
              icon: Icon(
                Icons.check_box_outline_blank,
                color: a11y.secondaryText,
              ),
              tooltip: 'End front',
              onPressed: onEndFront,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Stat card (flat, consistent card) ────────────────────────────────────────────

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color colour;
  final AccessibilityService a11y;
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.colour,
    required this.a11y,
  });
  @override
  Widget build(BuildContext context) {
    return _TappableFlatCard(
      a11y: a11y,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colour, size: 18),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                color: a11y.primaryText,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: a11y.secondaryText, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
