import 'relationship_map.dart';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value, OrderingTerm;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'package:provider/provider.dart';
import 'relationship_group_profile.dart';
import 'direct_relationships.dart';

// ── Preset labels ─────────────────────────────────────────────────────────────

const List<String> kRelationshipTypeLabels = [
  'polycule',
  'found family',
  'trauma bond',
  'sibling group',
  'protector network',
  'inner circle',
  'headmates',
  'rivals',
  'support system',
  'chosen family',
];

const List<String> kRoleLabels = [
  'protector',
  'caretaker',
  'twin',
  'sibling',
  'partner',
  'gatekeeper',
  'trauma holder',
  'persecutor',
  'fictive',
  'friend',
];

// ── RelationshipsPage ─────────────────────────────────────────────────────────

class RelationshipsPage extends StatefulWidget {
  const RelationshipsPage({super.key});

  @override
  State<RelationshipsPage> createState() => _RelationshipsPageState();
}

class _RelationshipsPageState extends State<RelationshipsPage> {
  Stream<List<RelationshipGroup>> get _groupStream => (db.select(
    db.relationshipGroups,
  )..orderBy([(g) => OrderingTerm.desc(g.createdAt)])).watch();

  void _openCreateSheet() {
    final a11y = context.read<AccessibilityService>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _CreateGroupSheet(),
    );
  }

  Future<void> _deleteGroup(
    RelationshipGroup group,
    AccessibilityService a11y,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text(
          'Delete "${group.name}"?',
          style: TextStyle(color: a11y.primaryText),
        ),
        content: Text(
          'This will remove the group and all its members and notes.',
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
    if (confirm != true) return;
    try {
      await db.transaction(() async {
        await (db.delete(
          db.relationshipMembers,
        )..where((m) => m.groupId.equals(group.relationshipGroupId))).go();
        await (db.delete(
          db.relationshipNotes,
        )..where((n) => n.groupId.equals(group.relationshipGroupId))).go();
        await (db.delete(db.relationshipGroups)..where(
              (g) => g.relationshipGroupId.equals(group.relationshipGroupId),
            ))
            .go();
      });
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to delete the group. Nothing was removed. Please retry.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Relationship map',
            icon: const Icon(Icons.hub_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RelationshipMapPage()),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DirectRelationshipsPage(),
              ),
            ),
            icon: const Icon(Icons.compare_arrows),
            label: const Text('Direct relationships'),
          ),
        ),
        backgroundColor: a11y.cardBackground,
        iconTheme: IconThemeData(color: a11y.primaryColor),
        title: Text(
          'Relationships',
          style: TextStyle(
            color: a11y.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateSheet,
        backgroundColor: a11y.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<RelationshipGroup>>(
        stream: _groupStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: a11y.primaryColor),
            );
          }
          final groups = snapshot.data!;
          if (groups.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    color: a11y.dividerColor,
                    size: 56,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No relationships yet.',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to create a relationship group.',
                    style: TextStyle(color: a11y.dividerColor, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: _openCreateSheet,
                    child: Text(
                      'Create one',
                      style: TextStyle(color: a11y.primaryColor),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            cacheExtent: 500,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: groups.length,
            itemBuilder: (context, i) {
              final group = groups[i];
              return RepaintBoundary(
                child: _GroupCard(
                  key: ValueKey('group_card_${group.relationshipGroupId}'),
                  group: group,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RelationshipGroupProfilePage(group: group),
                    ),
                  ),
                  onDelete: () => _deleteGroup(group, a11y),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ── Group Card ────────────────────────────────────────────────────────────────

class _GroupCard extends StatelessWidget {
  final RelationshipGroup group;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _GroupCard({
    super.key,
    required this.group,
    required this.onTap,
    required this.onDelete,
  });

  Color? _parseColour(String? hex) {
    if (hex == null) return null;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final groupColour = _parseColour(group.colour) ?? a11y.primaryColor;

    final bannerFile = group.bannerPath != null
        ? File(group.bannerPath!)
        : null;
    final hasBanner = bannerFile != null && bannerFile.existsSync();
    final hasNetworkBanner =
        !hasBanner && (group.bannerUrl?.isNotEmpty == true);

    final avatarFile = group.avatarPath != null
        ? File(group.avatarPath!)
        : null;
    final hasAvatar = avatarFile != null && avatarFile.existsSync();
    final hasNetworkAvatar =
        !hasAvatar && (group.avatarUrl?.isNotEmpty == true);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: a11y.cardBackground,
          borderRadius: BorderRadius.circular(16),
          // ── Subtle left accent border using group colour ──
          border: Border(left: BorderSide(color: groupColour, width: 4)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Banner ────────────────────────────────────────────────
              SizedBox(
                height: 90,
                width: double.infinity,
                child: hasBanner
                    ? Image.file(bannerFile, fit: BoxFit.cover)
                    : hasNetworkBanner
                    ? CachedNetworkImage(
                        imageUrl: group.bannerUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) =>
                            _gradientBanner(a11y, groupColour),
                        placeholder: (_, __) =>
                            _gradientBanner(a11y, groupColour),
                      )
                    : _gradientBanner(a11y, groupColour),
              ),
              // ── Content ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    // Avatar
                    ClipOval(
                      child: SizedBox(
                        width: 48,
                        height: 48,
                        child: hasAvatar
                            ? Image.file(avatarFile, fit: BoxFit.cover)
                            : hasNetworkAvatar
                            ? CachedNetworkImage(
                                imageUrl: group.avatarUrl!,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) =>
                                    _avatarFallback(a11y, groupColour),
                                placeholder: (_, __) =>
                                    _avatarFallback(a11y, groupColour),
                              )
                            : _avatarFallback(a11y, groupColour),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.name,
                            style: TextStyle(
                              color: a11y.primaryText,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          if (group.label != null) ...[
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                // ── Use group colour for the label chip ──
                                color: groupColour.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                group.label!,
                                style: TextStyle(
                                  color: groupColour,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Delete relationship group',
                      onPressed: onDelete,
                      icon: Icon(
                        Icons.delete_outline,
                        color: a11y.secondaryText,
                      ),
                    ),
                    _MemberAvatarStack(
                      key: ValueKey('avatars_${group.relationshipGroupId}'),
                      groupId: group.relationshipGroupId,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gradientBanner(AccessibilityService a11y, Color groupColour) =>
      Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [groupColour.withValues(alpha: 0.5), a11y.cardBackground2],
          ),
        ),
      );

  Widget _avatarFallback(AccessibilityService a11y, Color groupColour) =>
      Container(
        color: groupColour.withValues(alpha: 0.3),
        child: Icon(Icons.favorite, color: groupColour, size: 22),
      );
}

// ── Member avatar stack ───────────────────────────────────────────────────────

class _MemberAvatarStack extends StatefulWidget {
  final int groupId;
  const _MemberAvatarStack({super.key, required this.groupId});

  @override
  State<_MemberAvatarStack> createState() => _MemberAvatarStackState();
}

class _MemberAvatarStackState extends State<_MemberAvatarStack> {
  late final Future<List<_AlterDisplay>> _altersFuture;

  @override
  void initState() {
    super.initState();
    _altersFuture = _loadAlters();
  }

  Future<List<_AlterDisplay>> _loadAlters() async {
    final members =
        await (db.select(db.relationshipMembers)
              ..where((m) => m.groupId.equals(widget.groupId))
              ..limit(4))
            .get();

    if (members.isEmpty) return [];

    final alters = await Future.wait(
      members.map(
        (m) => (db.select(
          db.alters,
        )..where((a) => a.alterId.equals(m.alterId))).getSingleOrNull(),
      ),
    );

    return alters.whereType<Alter>().map((alter) {
      final avatarFile = alter.avatarPath != null
          ? File(alter.avatarPath!)
          : null;
      final hasAvatar = avatarFile != null && avatarFile.existsSync();
      final hasNetworkAvatar =
          !hasAvatar && (alter.avatarUrl?.isNotEmpty == true);

      ImageProvider? img;
      if (hasAvatar) {
        img = FileImage(avatarFile);
      } else if (hasNetworkAvatar) {
        img = NetworkImage(alter.avatarUrl!);
      }

      return _AlterDisplay(
        name: alter.name,
        colour: _parseColour(alter.colour),
        image: img,
      );
    }).toList();
  }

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

    return FutureBuilder<List<_AlterDisplay>>(
      future: _altersFuture,
      builder: (context, snap) {
        if (!snap.hasData || snap.data!.isEmpty) return const SizedBox();

        final alters = snap.data!;
        const size = 28.0;
        const overlap = 16.0;
        final total = alters.length;

        return SizedBox(
          width: size + (total - 1) * overlap,
          height: size,
          child: Stack(
            children: List.generate(total, (i) {
              final alter = alters[i];
              return Positioned(
                left: i * overlap,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: a11y.cardBackground, width: 2),
                  ),
                  child: CircleAvatar(
                    radius: size / 2,
                    backgroundColor: alter.colour,
                    backgroundImage: alter.image,
                    child: alter.image == null
                        ? Text(
                            alter.name[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        : null,
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}

class _AlterDisplay {
  final String name;
  final Color colour;
  final ImageProvider? image;
  const _AlterDisplay({
    required this.name,
    required this.colour,
    required this.image,
  });
}

// ── Create Group Sheet ────────────────────────────────────────────────────────

class _CreateGroupSheet extends StatefulWidget {
  const _CreateGroupSheet();

  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final _nameController = TextEditingController();
  String? _selectedLabel;
  Color? _selectedColour;
  bool _useCustomLabel = false;
  final _customLabelController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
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

  void _pickColour(AccessibilityService a11y) {
    final hexController = TextEditingController(
      text: _selectedColour != null
          ? _selectedColour!
                .toARGB32()
                .toRadixString(16)
                .substring(2)
                .toUpperCase()
          : '',
    );
    Color previewColour = _selectedColour ?? a11y.primaryColor;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialog) {
            return AlertDialog(
              backgroundColor: a11y.cardBackground,
              title: Text(
                'Pick a colour',
                style: TextStyle(color: a11y.primaryText),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Preset swatches ──
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        [
                          0xFF9B59B6,
                          0xFF3498DB,
                          0xFF2ECC71,
                          0xFFE74C3C,
                          0xFFF39C12,
                          0xFF1ABC9C,
                          0xFFE91E63,
                          0xFF00BCD4,
                          0xFF8BC34A,
                          0xFFFF5722,
                          0xFF607D8B,
                          0xFFCDDC39,
                          0xFF795548,
                          0xFF9E9E9E,
                          0xFF000000,
                          0xFFFFFFFF,
                        ].map((c) {
                          final colour = Color(c);
                          final isSelected =
                              previewColour.toARGB32() == colour.toARGB32();
                          return GestureDetector(
                            onTap: () {
                              previewColour = colour;
                              hexController.text = colour
                                  .toARGB32()
                                  .toRadixString(16)
                                  .substring(2)
                                  .toUpperCase();
                              setDialog(() {});
                            },
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: colour,
                                borderRadius: BorderRadius.circular(8),
                                border: isSelected
                                    ? Border.all(
                                        color: a11y.primaryColor,
                                        width: 3,
                                      )
                                    : Border.all(
                                        color: a11y.dividerColor,
                                        width: 1,
                                      ),
                              ),
                              child: isSelected
                                  ? Icon(
                                      Icons.check,
                                      color: colour.computeLuminance() > 0.5
                                          ? Colors.black
                                          : Colors.white,
                                      size: 18,
                                    )
                                  : null,
                            ),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: 16),
                  // ── Hex input ──
                  Text(
                    'Custom hex',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: previewColour,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: a11y.dividerColor),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: hexController,
                          style: TextStyle(color: a11y.primaryText),
                          maxLength: 6,
                          textCapitalization: TextCapitalization.characters,
                          decoration: InputDecoration(
                            prefixText: '#',
                            prefixStyle: TextStyle(color: a11y.secondaryText),
                            counterText: '',
                            filled: true,
                            fillColor: a11y.cardBackground2,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(color: previewColour),
                            ),
                          ),
                          onChanged: (val) {
                            final clean = val.replaceAll('#', '');
                            if (clean.length == 6) {
                              try {
                                previewColour = Color(int.parse('0xFF$clean'));
                                setDialog(() {});
                              } catch (_) {}
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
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
                  onPressed: () {
                    setState(() => _selectedColour = previewColour);
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Apply',
                    style: TextStyle(
                      color: previewColour,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _create() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    final groupId = await db
        .into(db.relationshipGroups)
        .insert(
          RelationshipGroupsCompanion(
            systemId: const Value(1),
            name: Value(name),
            label: Value(_effectiveLabel),
            colour: Value(_colourHex), // ← saves colour
            createdAt: Value(DateTime.now()),
          ),
        );
    if (!mounted) return;
    Navigator.pop(context);
    final group = await (db.select(
      db.relationshipGroups,
    )..where((g) => g.relationshipGroupId.equals(groupId))).getSingleOrNull();
    if (group != null && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RelationshipGroupProfilePage(group: group),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final canCreate = _nameController.text.trim().isNotEmpty;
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
              'New Relationship Group',
              style: TextStyle(
                color: a11y.primaryText,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              autofocus: true,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: a11y.primaryText),
              decoration: InputDecoration(
                labelText: 'Group name *',
                labelStyle: TextStyle(color: a11y.secondaryText),
                hintText: 'e.g. "The Inner Circle"',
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
            const SizedBox(height: 16),
            Text(
              'Type (optional)',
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
                  hintText: 'e.g. "found family"',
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
            // ── Colour picker row ──────────────────────────────────────────
            Text(
              'Colour (optional)',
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
                onPressed: canCreate ? _create : null,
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
                  'Create & Continue',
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
