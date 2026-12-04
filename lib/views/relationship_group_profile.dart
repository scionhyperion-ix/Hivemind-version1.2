import '../widgets/delete_action_card.dart';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value, OrderingTerm;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import '../services/image_service.dart';
import '../services/url_resolver_service.dart';
import '../widgets/colour_picker.dart';
import '../widgets/markdown_renderer.dart';
import '../widgets/text_template_picker.dart';
import 'package:provider/provider.dart';
import 'relationships.dart';

class RelationshipGroupProfilePage extends StatefulWidget {
  final RelationshipGroup group;
  const RelationshipGroupProfilePage({super.key, required this.group});

  @override
  State<RelationshipGroupProfilePage> createState() =>
      _RelationshipGroupProfilePageState();
}

class _RelationshipGroupProfilePageState
    extends State<RelationshipGroupProfilePage>
    with SingleTickerProviderStateMixin {
  late RelationshipGroup _group;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _group = widget.group;
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Accent colour derived from the group's stored colour ─────────────────

  Color _accentColour(AccessibilityService a11y) {
    final hex = _group.colour;
    if (hex == null) return a11y.primaryColor;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return a11y.primaryColor;
    }
  }

  // ── Image helpers ────────────────────────────────────────────────────────

  Future<void> _showImageSourceSheet({
    required Future<void> Function() onGallery,
    required Future<void> Function(String url) onUrl,
  }) async {
    if (!mounted) return;
    final a11y = context.read<AccessibilityService>();
    await showModalBottomSheet(
      context: context,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (ctx) => _ImageSourceSheet(onGallery: onGallery, onUrl: onUrl),
    );
  }

  Future<void> _pickAvatar() async {
    await _showImageSourceSheet(
      onGallery: () async {
        final path = await ImageService.instance.pickAndSaveImage(
          'rel_avatars',
          context: context,
          cropAspectRatio: 1.0,
        );
        if (path == null) return;
        await (db.update(db.relationshipGroups)..where(
              (g) => g.relationshipGroupId.equals(_group.relationshipGroupId),
            ))
            .write(
              RelationshipGroupsCompanion(
                avatarPath: Value(path),
                avatarUrl: const Value(null),
              ),
            );
      },
      onUrl: (url) async {
        await (db.update(db.relationshipGroups)..where(
              (g) => g.relationshipGroupId.equals(_group.relationshipGroupId),
            ))
            .write(
              RelationshipGroupsCompanion(
                avatarUrl: Value(url),
                avatarPath: const Value(null),
              ),
            );
      },
    );
  }

  Future<void> _pickBanner() async {
    await _showImageSourceSheet(
      onGallery: () async {
        final path = await ImageService.instance.pickAndSaveImage(
          'rel_banners',
          context: context,
          cropAspectRatio: 3.0,
        );
        if (path == null) return;
        await (db.update(db.relationshipGroups)..where(
              (g) => g.relationshipGroupId.equals(_group.relationshipGroupId),
            ))
            .write(RelationshipGroupsCompanion(bannerPath: Value(path)));
      },
      onUrl: (url) async {
        await (db.update(db.relationshipGroups)..where(
              (g) => g.relationshipGroupId.equals(_group.relationshipGroupId),
            ))
            .write(
              RelationshipGroupsCompanion(
                bannerUrl: Value(url),
                bannerPath: const Value(null),
              ),
            );
      },
    );
  }

  // ── Edit sheet ────────────────────────────────────────────────────────────

  void _openEditSheet() {
    final a11y = context.read<AccessibilityService>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditGroupSheet(group: _group),
    );
  }

  // ── Add member sheet ──────────────────────────────────────────────────────

  void _openAddMemberSheet() {
    final a11y = context.read<AccessibilityService>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _AddMemberSheet(groupId: _group.relationshipGroupId),
    );
  }

  // ── Add note ──────────────────────────────────────────────────────────────

  void _openAddNoteSheet() {
    final a11y = context.read<AccessibilityService>();
    final accent = _accentColour(a11y);
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Note',
                style: TextStyle(
                  color: a11y.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: a11y.cardBackground2,
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    TextField(
                      controller: controller,
                      maxLines: 5,
                      autofocus: true,
                      onChanged: (_) => setSheet(() {}),
                      style: TextStyle(color: a11y.primaryText),
                      decoration: InputDecoration(
                        hintText: 'Write a note… supports **markdown**',
                        hintStyle: TextStyle(color: a11y.dividerColor),
                        filled: true,
                        fillColor: a11y.cardBackground2,
                        border: const OutlineInputBorder(
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: const BorderRadius.vertical(
                            bottom: Radius.circular(12),
                          ),
                          borderSide: BorderSide(color: accent),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.text.trim().isEmpty
                      ? null
                      : () async {
                          await db
                              .into(db.relationshipNotes)
                              .insert(
                                RelationshipNotesCompanion(
                                  groupId: Value(_group.relationshipGroupId),
                                  content: Value(controller.text.trim()),
                                  createdAt: Value(DateTime.now()),
                                ),
                              );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accent,
                    disabledBackgroundColor: accent.withValues(alpha: 0.3),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Save Note',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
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
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.cardBackground2,
      body: StreamBuilder<RelationshipGroup?>(
        stream:
            (db.select(db.relationshipGroups)..where(
                  (g) =>
                      g.relationshipGroupId.equals(_group.relationshipGroupId),
                ))
                .watchSingleOrNull(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            _group = snapshot.data!;
          }

          // Recompute accent after potential stream update
          final streamAccent = _accentColour(a11y);

          final hasBanner =
              _group.bannerPath != null &&
              File(_group.bannerPath!).existsSync();
          final hasNetworkBanner =
              !hasBanner && (_group.bannerUrl?.isNotEmpty == true);
          final hasAvatar =
              _group.avatarPath != null &&
              File(_group.avatarPath!).existsSync();
          final hasNetworkAvatar =
              !hasAvatar && (_group.avatarUrl?.isNotEmpty == true);

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: a11y.cardBackground2,
                iconTheme: const IconThemeData(color: Colors.white),
                bottom: TabBar(
                  controller: _tabController,
                  indicatorColor: streamAccent,
                  indicatorWeight: 3,
                  labelColor: streamAccent,
                  unselectedLabelColor: a11y.secondaryText,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  tabs: const [
                    Tab(text: 'OVERVIEW'),
                    Tab(text: 'NOTES'),
                  ],
                ),
                actions: [
                  if (_group.bannerPath != null || _group.bannerUrl != null)
                    IconButton(
                      icon: const Icon(
                        Icons.hide_image_outlined,
                        color: Colors.white,
                      ),
                      onPressed: () async {
                        await (db.update(db.relationshipGroups)..where(
                              (g) => g.relationshipGroupId.equals(
                                _group.relationshipGroupId,
                              ),
                            ))
                            .write(
                              const RelationshipGroupsCompanion(
                                bannerPath: Value(null),
                                bannerUrl: Value(null),
                              ),
                            );
                      },
                      tooltip: 'Remove banner',
                    ),
                  IconButton(
                    icon: const Icon(Icons.image_outlined, color: Colors.white),
                    onPressed: _pickBanner,
                    tooltip: 'Change banner',
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                    onPressed: _openEditSheet,
                    tooltip: 'Edit group',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Banner
                      if (hasBanner)
                        Image.file(File(_group.bannerPath!), fit: BoxFit.cover)
                      else if (hasNetworkBanner)
                        CachedNetworkImage(
                          imageUrl: _group.bannerUrl!,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) =>
                              _bannerFallback(streamAccent),
                          placeholder: (_, __) => _bannerFallback(streamAccent),
                        )
                      else
                        _bannerFallback(streamAccent),
                      // Scrim
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.65),
                            ],
                          ),
                        ),
                      ),
                      // Avatar + name
                      Align(
                        alignment: Alignment.bottomLeft,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 56),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: _pickAvatar,
                                child: Stack(
                                  children: [
                                    ClipOval(
                                      child: SizedBox(
                                        width: 64,
                                        height: 64,
                                        child: hasAvatar
                                            ? Image.file(
                                                File(_group.avatarPath!),
                                                fit: BoxFit.cover,
                                              )
                                            : hasNetworkAvatar
                                            ? CachedNetworkImage(
                                                imageUrl: _group.avatarUrl!,
                                                fit: BoxFit.cover,
                                                errorWidget: (_, __, ___) =>
                                                    _avatarFallback(
                                                      streamAccent,
                                                    ),
                                                placeholder: (_, __) =>
                                                    _avatarFallback(
                                                      streamAccent,
                                                    ),
                                              )
                                            : _avatarFallback(streamAccent),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          color: streamAccent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.black,
                                            width: 2,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt_outlined,
                                          color: Colors.white,
                                          size: 9,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _group.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black54,
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (_group.label != null)
                                      Container(
                                        margin: const EdgeInsets.only(top: 4),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: streamAccent.withValues(
                                            alpha: 0.8,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          _group.label!,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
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
                    ],
                  ),
                ),
              ),

              SliverFillRemaining(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(a11y, streamAccent),
                    _buildNotesTab(a11y, streamAccent),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ── Overview tab ──────────────────────────────────────────────────────────

  Widget _buildOverviewTab(AccessibilityService a11y, Color accent) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_group.description != null && _group.description!.isNotEmpty) ...[
          _sectionTitle('About', a11y, accent),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: MdRenderer(data: _group.description!),
          ),
        ],

        Row(
          children: [
            _sectionTitle('Members', a11y, accent),
            const Spacer(),
            GestureDetector(
              onTap: _openAddMemberSheet,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_add_outlined, color: accent, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      'Add',
                      style: TextStyle(
                        color: accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _MembersSection(groupId: _group.relationshipGroupId),
        const SizedBox(height: 32),
      ],
    );
  }

  // ── Notes tab ─────────────────────────────────────────────────────────────

  Widget _buildNotesTab(AccessibilityService a11y, Color accent) {
    return StreamBuilder<List<RelationshipNote>>(
      stream:
          (db.select(db.relationshipNotes)
                ..where((n) => n.groupId.equals(_group.relationshipGroupId))
                ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]))
              .watch(),
      builder: (context, snapshot) {
        final notes = snapshot.data ?? [];
        return Stack(
          children: [
            if (notes.isEmpty)
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.notes_outlined,
                      color: a11y.dividerColor,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No notes yet.',
                      style: TextStyle(color: a11y.secondaryText, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tap + to add one.',
                      style: TextStyle(color: a11y.dividerColor, fontSize: 13),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: notes.length,
                itemBuilder: (context, i) {
                  final note = notes[i];
                  return _NoteCard(note: note, a11y: a11y, accent: accent);
                },
              ),
            Positioned(
              bottom: 16,
              right: 16,
              child: FloatingActionButton(
                onPressed: _openAddNoteSheet,
                backgroundColor: accent,
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _sectionTitle(String title, AccessibilityService a11y, Color accent) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          title,
          style: TextStyle(
            color: accent,
            fontWeight: FontWeight.w800,
            fontSize: 13,
            letterSpacing: 1.2,
          ),
        ),
      );

  Widget _bannerFallback(Color accent) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          accent.withValues(alpha: 0.7),
          // keep cardBackground2 as a fallback tint — resolved at call site
          accent.withValues(alpha: 0.05),
        ],
      ),
    ),
  );

  Widget _avatarFallback(Color accent) => Container(
    color: accent.withValues(alpha: 0.3),
    child: Icon(Icons.favorite, color: accent, size: 28),
  );
}

// ── Members Section ───────────────────────────────────────────────────────────

class _MembersSection extends StatelessWidget {
  final int groupId;
  const _MembersSection({required this.groupId});

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return StreamBuilder<List<RelationshipMember>>(
      stream:
          (db.select(db.relationshipMembers)
                ..where((m) => m.groupId.equals(groupId))
                ..orderBy([(m) => OrderingTerm.asc(m.memberId)]))
              .watch(),
      builder: (context, snapshot) {
        final members = snapshot.data ?? [];
        if (members.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'No members yet. Tap Add to get started.',
              style: TextStyle(color: a11y.secondaryText, fontSize: 13),
            ),
          );
        }
        return Column(
          children: members.map((member) {
            return FutureBuilder<Alter?>(
              future:
                  (db.select(db.alters)
                        ..where((a) => a.alterId.equals(member.alterId)))
                      .getSingleOrNull(),
              builder: (context, snap) {
                if (!snap.hasData || snap.data == null) return const SizedBox();
                final alter = snap.data!;
                final colour = _parseColour(alter.colour);
                final hasAvatar =
                    alter.avatarPath != null &&
                    File(alter.avatarPath!).existsSync();
                final hasNetworkAvatar =
                    !hasAvatar && (alter.avatarUrl?.isNotEmpty == true);
                ImageProvider? img;
                if (hasAvatar)
                  img = FileImage(File(alter.avatarPath!));
                else if (hasNetworkAvatar)
                  img = NetworkImage(alter.avatarUrl!);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: a11y.cardBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: colour,
                        backgroundImage: img,
                        child: img == null
                            ? Text(
                                alter.name[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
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
                              alter.displayName ?? alter.name,
                              style: TextStyle(
                                color: a11y.primaryText,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                            if (alter.pronouns != null)
                              Text(
                                alter.pronouns!,
                                style: TextStyle(
                                  color: a11y.secondaryText,
                                  fontSize: 12,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (member.role != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colour.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: colour.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            member.role!,
                            style: TextStyle(
                              color: colour,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () =>
                            _showMemberOptions(context, member, alter, a11y),
                        child: Icon(
                          Icons.more_vert,
                          color: a11y.secondaryText,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }).toList(),
        );
      },
    );
  }

  void _showMemberOptions(
    BuildContext context,
    RelationshipMember member,
    Alter alter,
    AccessibilityService a11y,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _MemberOptionsSheet(member: member, alter: alter),
    );
  }
}

// ── Member Options Sheet ──────────────────────────────────────────────────────

class _MemberOptionsSheet extends StatefulWidget {
  final RelationshipMember member;
  final Alter alter;
  const _MemberOptionsSheet({required this.member, required this.alter});

  @override
  State<_MemberOptionsSheet> createState() => _MemberOptionsSheetState();
}

class _MemberOptionsSheetState extends State<_MemberOptionsSheet> {
  String? _selectedRole;
  bool _useCustomRole = false;
  final _customRoleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.member.role != null) {
      if (kRoleLabels.contains(widget.member.role)) {
        _selectedRole = widget.member.role;
      } else {
        _useCustomRole = true;
        _customRoleController.text = widget.member.role!;
      }
    }
  }

  @override
  void dispose() {
    _customRoleController.dispose();
    super.dispose();
  }

  String? get _effectiveRole {
    if (_useCustomRole) {
      final t = _customRoleController.text.trim();
      return t.isEmpty ? null : t;
    }
    return _selectedRole;
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  widget.alter.displayName ?? widget.alter.name,
                  style: TextStyle(
                    color: a11y.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () async {
                    await (db.delete(db.relationshipMembers)..where(
                          (m) => m.memberId.equals(widget.member.memberId),
                        ))
                        .go();
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.person_remove_outlined,
                    color: Color(0xFFFF6B6B),
                    size: 16,
                  ),
                  label: const Text(
                    'Remove',
                    style: TextStyle(color: Color(0xFFFF6B6B), fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Role in this relationship',
              style: TextStyle(color: a11y.secondaryText, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kRoleLabels.map((role) {
                final isSelected = !_useCustomRole && _selectedRole == role;
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedRole = role;
                    _useCustomRole = false;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? a11y.primaryColor.withValues(alpha: 0.25)
                          : a11y.cardBackground2,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? a11y.primaryColor
                            : Colors.transparent,
                      ),
                    ),
                    child: Text(
                      role,
                      style: TextStyle(
                        color: isSelected
                            ? a11y.primaryColor
                            : a11y.secondaryText,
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
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => setState(() {
                _useCustomRole = !_useCustomRole;
                if (_useCustomRole) _selectedRole = null;
              }),
              child: Row(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: _useCustomRole
                          ? a11y.primaryColor
                          : Colors.transparent,
                      border: Border.all(
                        color: _useCustomRole
                            ? a11y.primaryColor
                            : a11y.dividerColor,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _useCustomRole
                        ? const Icon(Icons.check, color: Colors.white, size: 12)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Custom role',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (_useCustomRole) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _customRoleController,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: a11y.primaryText),
                decoration: InputDecoration(
                  hintText: 'e.g. "anchor"',
                  hintStyle: TextStyle(color: a11y.dividerColor),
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
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await (db.update(db.relationshipMembers)..where(
                        (m) => m.memberId.equals(widget.member.memberId),
                      ))
                      .write(
                        RelationshipMembersCompanion(
                          role: Value(_effectiveRole),
                        ),
                      );
                  if (context.mounted) Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: a11y.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Save Role',
                  style: TextStyle(fontWeight: FontWeight.w700),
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

// ── Add Member Sheet ──────────────────────────────────────────────────────────

class _AddMemberSheet extends StatefulWidget {
  final int groupId;
  const _AddMemberSheet({required this.groupId});

  @override
  State<_AddMemberSheet> createState() => _AddMemberSheetState();
}

class _AddMemberSheetState extends State<_AddMemberSheet> {
  List<Alter> _alters = [];
  Set<int> _existingIds = {};
  final _searchController = TextEditingController();

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final alters = await (db.select(
      db.alters,
    )..where((a) => a.isArchived.equals(false))).get();
    alters.sort(
      (a, b) => (a.displayName ?? a.name).toLowerCase().compareTo(
        (b.displayName ?? b.name).toLowerCase(),
      ),
    );
    final members = await (db.select(
      db.relationshipMembers,
    )..where((m) => m.groupId.equals(widget.groupId))).get();
    if (mounted) {
      setState(() {
        _alters = alters;
        _existingIds = members.map((m) => m.alterId).toSet();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final query = _searchController.text.toLowerCase();
    final filtered = query.isEmpty
        ? _alters
        : _alters
              .where(
                (a) =>
                    (a.displayName ?? a.name).toLowerCase().contains(query) ||
                    a.name.toLowerCase().contains(query),
              )
              .toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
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
              'Add Member',
              style: TextStyle(
                color: a11y.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (_) => setState(() {}),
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
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: filtered.length,
              itemBuilder: (_, i) {
                final alter = filtered[i];
                final colour = _parseColour(alter.colour);
                final alreadyAdded = _existingIds.contains(alter.alterId);
                final hasAvatar =
                    alter.avatarPath != null &&
                    File(alter.avatarPath!).existsSync();
                final hasNetworkAvatar =
                    !hasAvatar && (alter.avatarUrl?.isNotEmpty == true);
                ImageProvider? img;
                if (hasAvatar)
                  img = FileImage(File(alter.avatarPath!));
                else if (hasNetworkAvatar)
                  img = NetworkImage(alter.avatarUrl!);

                return ListTile(
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: colour,
                    backgroundImage: img,
                    child: img == null
                        ? Text(
                            alter.name[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        : null,
                  ),
                  title: Text(
                    alter.displayName ?? alter.name,
                    style: TextStyle(
                      color: alreadyAdded
                          ? a11y.secondaryText
                          : a11y.primaryText,
                      fontWeight: FontWeight.w600,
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
                  trailing: alreadyAdded
                      ? Icon(
                          Icons.check_circle,
                          color: a11y.primaryColor,
                          size: 18,
                        )
                      : Icon(
                          Icons.add_circle_outline,
                          color: a11y.primaryColor,
                          size: 18,
                        ),
                  onTap: alreadyAdded
                      ? null
                      : () async {
                          await db
                              .into(db.relationshipMembers)
                              .insert(
                                RelationshipMembersCompanion(
                                  groupId: Value(widget.groupId),
                                  alterId: Value(alter.alterId),
                                ),
                              );
                          setState(() => _existingIds.add(alter.alterId));
                        },
                );
              },
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ── Note Card ─────────────────────────────────────────────────────────────────

class _NoteCard extends StatelessWidget {
  final RelationshipNote note;
  final AccessibilityService a11y;
  final Color accent;
  const _NoteCard({
    required this.note,
    required this.a11y,
    required this.accent,
  });

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today ${_time(dt)}';
    if (diff.inDays == 1) return 'Yesterday ${_time(dt)}';
    return '${dt.day}/${dt.month}/${dt.year} ${_time(dt)}';
  }

  String _time(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return DeleteActionCard(
      key: ValueKey('note_${note.noteId}'),
      onDelete: () async {
        await (db.delete(
          db.relationshipNotes,
        )..where((n) => n.noteId.equals(note.noteId))).go();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: a11y.cardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notes_outlined, color: accent, size: 13),
                const SizedBox(width: 6),
                Text(
                  _formatDate(note.createdAt),
                  style: TextStyle(
                    color: a11y.secondaryText,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            MdRenderer(data: note.content, small: true),
          ],
        ),
      ),
    );
  }
}

// ── Edit Group Sheet ──────────────────────────────────────────────────────────

class _EditGroupSheet extends StatefulWidget {
  final RelationshipGroup group;
  const _EditGroupSheet({required this.group});

  @override
  State<_EditGroupSheet> createState() => _EditGroupSheetState();
}

class _EditGroupSheetState extends State<_EditGroupSheet> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _customLabelController;
  String? _selectedLabel;
  bool _useCustomLabel = false;
  bool _previewDescription = false;
  Color? _selectedColour;

  // ── Preset colours passed to the custom colour picker ──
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
    _nameController = TextEditingController(text: widget.group.name);
    _descriptionController = TextEditingController(
      text: widget.group.description ?? '',
    );
    _customLabelController = TextEditingController();

    if (widget.group.colour != null) {
      try {
        _selectedColour = Color(
          int.parse(widget.group.colour!.replaceFirst('#', '0xFF')),
        );
      } catch (_) {}
    }

    if (widget.group.label != null) {
      if (kRelationshipTypeLabels.contains(widget.group.label)) {
        _selectedLabel = widget.group.label;
      } else {
        _useCustomLabel = true;
        _customLabelController.text = widget.group.label!;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _customLabelController.dispose();
    super.dispose();
  }

  String? get _effectiveLabel {
    if (_useCustomLabel) {
      final t = _customLabelController.text.trim();
      return t.isEmpty ? null : t;
    }
    return _selectedLabel;
  }

  String? get _colourHex => _selectedColour != null
      ? '#${_selectedColour!.toARGB32().toRadixString(16).substring(2).toUpperCase()}'
      : null;

  // ── Replaced: now uses showCustomColourPicker ──────────────────────────
  Future<void> _pickColour(AccessibilityService a11y) async {
    final result = await showCustomColourPicker(
      context,
      currentColour: _selectedColour ?? a11y.primaryColor,
      presets: _colourPresets,
    );
    if (result != null) setState(() => _selectedColour = result);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    await (db.update(db.relationshipGroups)..where(
          (g) => g.relationshipGroupId.equals(widget.group.relationshipGroupId),
        ))
        .write(
          RelationshipGroupsCompanion(
            name: Value(name),
            label: Value(_effectiveLabel),
            colour: Value(_colourHex),
            description: Value(
              _descriptionController.text.trim().isEmpty
                  ? null
                  : _descriptionController.text.trim(),
            ),
          ),
        );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _deleteGroup() async {
    final a11y = context.read<AccessibilityService>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text('Delete group?', style: TextStyle(color: a11y.primaryText)),
        content: Text(
          'This cannot be undone.',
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
    if (confirm != true || !mounted) return;
    await (db.delete(
      db.relationshipMembers,
    )..where((m) => m.groupId.equals(widget.group.relationshipGroupId))).go();
    await (db.delete(
      db.relationshipNotes,
    )..where((n) => n.groupId.equals(widget.group.relationshipGroupId))).go();
    await (db.delete(db.relationshipGroups)..where(
          (g) => g.relationshipGroupId.equals(widget.group.relationshipGroupId),
        ))
        .go();
    if (mounted) {
      Navigator.pop(context); // close sheet
      Navigator.pop(context); // close profile page
    }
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
              'Edit Group',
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
                labelText: 'Group name *',
                labelStyle: TextStyle(color: a11y.secondaryText),
                filled: true,
                fillColor: a11y.cardBackground2,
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
            const SizedBox(height: 16),
            // ── Description with markdown preview ──
            Row(
              children: [
                Text(
                  'Description',
                  style: TextStyle(color: a11y.secondaryText, fontSize: 13),
                ),
                const Spacer(),
                UseTemplateButton(
                  controller: _descriptionController,
                  onInserted: () => setState(() {}),
                  colour: effectiveColour,
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => setState(
                    () => _previewDescription = !_previewDescription,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: effectiveColour.withValues(alpha: 0.12),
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
                          color: effectiveColour,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _previewDescription ? 'Edit' : 'Preview',
                          style: TextStyle(
                            color: effectiveColour,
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
            const SizedBox(height: 6),
            if (_previewDescription)
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 100),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: a11y.cardBackground2,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _descriptionController.text.trim().isEmpty
                    ? Text(
                        'Nothing to preview yet...',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontStyle: FontStyle.italic,
                        ),
                      )
                    : MdRenderer(data: _descriptionController.text),
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: a11y.cardBackground2,
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    TextField(
                      controller: _descriptionController,
                      maxLines: 6,
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(color: a11y.primaryText),
                      decoration: InputDecoration(
                        hintText: 'About this group… supports **markdown**',
                        hintStyle: TextStyle(color: a11y.dividerColor),
                        filled: true,
                        fillColor: a11y.cardBackground2,
                        border: const OutlineInputBorder(
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Text(
              'Type',
              style: TextStyle(color: a11y.secondaryText, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kRelationshipTypeLabels.map((label) {
                final isSelected = !_useCustomLabel && _selectedLabel == label;
                return GestureDetector(
                  onTap: () => setState(() {
                    _selectedLabel = label;
                    _useCustomLabel = false;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? effectiveColour.withValues(alpha: 0.25)
                          : a11y.cardBackground2,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? effectiveColour
                            : Colors.transparent,
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isSelected
                            ? effectiveColour
                            : a11y.secondaryText,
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
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () => setState(() {
                _useCustomLabel = !_useCustomLabel;
                if (_useCustomLabel) _selectedLabel = null;
              }),
              child: Row(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: _useCustomLabel
                          ? effectiveColour
                          : Colors.transparent,
                      border: Border.all(
                        color: _useCustomLabel
                            ? effectiveColour
                            : a11y.dividerColor,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: _useCustomLabel
                        ? const Icon(Icons.check, color: Colors.white, size: 12)
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Custom type',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (_useCustomLabel) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _customLabelController,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: a11y.primaryText),
                decoration: InputDecoration(
                  hintText: 'e.g. "inner circle"',
                  hintStyle: TextStyle(color: a11y.dividerColor),
                  filled: true,
                  fillColor: a11y.cardBackground2,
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
            ],
            const SizedBox(height: 16),
            // ── Colour picker row ──────────────────────────────────────
            Text(
              'Colour',
              style: TextStyle(color: a11y.secondaryText, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _pickColour(a11y),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: effectiveColour,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: a11y.dividerColor, width: 2),
                    ),
                    child: const Icon(
                      Icons.palette_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '#${effectiveColour.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                  style: TextStyle(
                    color: effectiveColour,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (_selectedColour != null) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() => _selectedColour = null),
                    child: Icon(
                      Icons.close,
                      color: a11y.secondaryText,
                      size: 16,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _nameController.text.trim().isEmpty ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: effectiveColour,
                  disabledBackgroundColor: effectiveColour.withValues(
                    alpha: 0.3,
                  ),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Save Changes',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _deleteGroup,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFFF6B6B),
                  side: const BorderSide(color: Color(0xFFFF6B6B)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Delete Group'),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _ImageSourceSheet extends StatefulWidget {
  final Future<void> Function() onGallery;
  final Future<void> Function(String url) onUrl;
  const _ImageSourceSheet({required this.onGallery, required this.onUrl});

  @override
  State<_ImageSourceSheet> createState() => _ImageSourceSheetState();
}

class _ImageSourceSheetState extends State<_ImageSourceSheet> {
  final _urlController = TextEditingController();
  bool _isResolving = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set Image',
            style: TextStyle(
              color: a11y.primaryText,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: a11y.primaryColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.photo_library_outlined,
                color: a11y.primaryColor,
              ),
            ),
            title: Text(
              'Choose from gallery',
              style: TextStyle(
                color: a11y.primaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              'Supports GIF, PNG, JPG',
              style: TextStyle(color: a11y.secondaryText, fontSize: 12),
            ),
            onTap: () async {
              Navigator.pop(context);
              await widget.onGallery();
            },
          ),
          Divider(color: a11y.dividerColor),
          const SizedBox(height: 4),
          Text(
            'Or paste an image URL',
            style: TextStyle(color: a11y.secondaryText, fontSize: 13),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _urlController,
            style: TextStyle(color: a11y.primaryText),
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: 'https://...',
              hintStyle: TextStyle(color: a11y.secondaryText),
              filled: true,
              fillColor: a11y.inputFill,
              prefixIcon: Icon(Icons.link, color: a11y.primaryColor, size: 18),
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
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isResolving
                  ? null
                  : () async {
                      final raw = _urlController.text.trim();
                      if (raw.isEmpty) return;
                      setState(() => _isResolving = true);
                      final resolved = await UrlResolverService.instance
                          .resolve(raw);
                      if (mounted) Navigator.pop(context);
                      await widget.onUrl(resolved);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: a11y.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isResolving
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Use URL',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
