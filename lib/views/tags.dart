import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart'
    show Value, Expression, OrderingTerm, countAll;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'alter_profile.dart';

class TagsPage extends StatefulWidget {
  const TagsPage({super.key});

  @override
  State<TagsPage> createState() => _TagsPageState();
}

class _TagsPageState extends State<TagsPage> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  bool _selectMode = false;
  final Set<int> _selected = {};

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(
        () => _searchQuery = _searchController.text.toLowerCase().trim(),
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Stream<List<Tag>> get _tagsStream =>
      (db.select(db.tags)..where((t) => t.systemId.equals(1))).watch();

  void _openModal({Tag? tag}) {
    final a11y = context.read<AccessibilityService>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _TagModal(tag: tag),
    );
  }

  Future<int> _memberCountForTag(int tagId) {
    final countExp = countAll();
    return (db.selectOnly(db.alterTags)
          ..addColumns([countExp])
          ..where(db.alterTags.tagId.equals(tagId)))
        .map((row) => row.read(countExp) ?? 0)
        .getSingle();
  }

  Future<void> _confirmDeleteTag(Tag tag) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete tag?'),
        content: Text(
          'Remove "${tag.name}"? It will be removed from all members and journals.',
        ),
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
    if (confirmed != true || !mounted) return;
    try {
      await _deleteTag(tag.tagId);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unable to delete the tag. Nothing was removed. Please retry.',
            ),
          ),
        );
    }
  }

  Future<void> _deleteTag(int tagId) async {
    await db.transaction(() async {
      await (db.delete(
        db.alterTags,
      )..where((at) => at.tagId.equals(tagId))).go();
      await (db.delete(
        db.journalTags,
      )..where((jt) => jt.tagId.equals(tagId))).go();
      await (db.delete(db.tags)..where((t) => t.tagId.equals(tagId))).go();
    });
  }

  Future<void> _bulkDeleteSelected(List<Tag> allTags) async {
    final a11y = context.read<AccessibilityService>();
    final count = _selected.length;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text(
          'Delete $count tag${count == 1 ? '' : 's'}?',
          style: TextStyle(color: a11y.primaryText),
        ),
        content: Text(
          'This will remove ${count == 1 ? 'this tag' : 'these tags'} from all members. This can\'t be undone.',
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

    for (final tagId in _selected) {
      await _deleteTag(tagId);
    }
    if (!mounted) return;
    setState(() {
      _selected.clear();
      _selectMode = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: a11y.cardBackground2,
        title: Text(
          _selectMode ? '${_selected.length} selected' : 'Tags',
          style: TextStyle(
            color: a11y.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: IconThemeData(color: a11y.primaryColor),
        actions: [
          if (_selectMode) ...[
            IconButton(
              icon: Icon(Icons.close, color: a11y.primaryText),
              tooltip: 'Cancel',
              onPressed: () => setState(() {
                _selected.clear();
                _selectMode = false;
              }),
            ),
          ],
        ],
      ),
      floatingActionButton: _selectMode
          ? (_selected.isNotEmpty
                ? FloatingActionButton.extended(
                    onPressed: () async {
                      final all = await _tagsStream.first;
                      _bulkDeleteSelected(all);
                    },
                    backgroundColor: const Color(0xFFFF6B6B),
                    icon: const Icon(Icons.delete_outline, color: Colors.white),
                    label: Text(
                      'Delete ${_selected.length}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  )
                : null)
          : FloatingActionButton(
              onPressed: () => _openModal(),
              backgroundColor: a11y.primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            ),
      body: Column(
        children: [
          // ── Search bar ──────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              style: TextStyle(color: a11y.primaryText),
              decoration: InputDecoration(
                hintText: 'Search tags…',
                hintStyle: TextStyle(color: a11y.secondaryText),
                prefixIcon: Icon(
                  Icons.search,
                  color: a11y.secondaryText,
                  size: 20,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close,
                          color: a11y.secondaryText,
                          size: 18,
                        ),
                        onPressed: () => _searchController.clear(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      )
                    : null,
                filled: true,
                fillColor: a11y.cardBackground,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // ── Select-all row (only in select mode) ───────────────────
          if (_selectMode)
            StreamBuilder<List<Tag>>(
              stream: _tagsStream,
              builder: (context, snapshot) {
                final all = snapshot.data ?? [];
                final tags = _searchQuery.isEmpty
                    ? all
                    : all
                          .where(
                            (t) => t.name.toLowerCase().contains(_searchQuery),
                          )
                          .toList();
                final allSelected =
                    tags.isNotEmpty &&
                    tags.every((t) => _selected.contains(t.tagId));
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: () => setState(() {
                          if (allSelected) {
                            _selected.removeWhere(
                              (id) => tags.any((t) => t.tagId == id),
                            );
                          } else {
                            _selected.addAll(tags.map((t) => t.tagId));
                          }
                        }),
                        icon: Icon(
                          allSelected ? Icons.deselect : Icons.select_all,
                          color: a11y.primaryColor,
                          size: 18,
                        ),
                        label: Text(
                          allSelected ? 'Deselect all' : 'Select all',
                          style: TextStyle(color: a11y.primaryColor),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          // ── Tag list ────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<List<Tag>>(
              stream: _tagsStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(
                    child: CircularProgressIndicator(color: a11y.primaryColor),
                  );
                }
                final all = snapshot.data!;
                final tags = _searchQuery.isEmpty
                    ? all
                    : all
                          .where(
                            (t) => t.name.toLowerCase().contains(_searchQuery),
                          )
                          .toList();

                if (all.isEmpty) {
                  return Center(
                    child: Text(
                      'No tags yet.\nTap + to create one!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: a11y.secondaryText, fontSize: 16),
                    ),
                  );
                }
                if (tags.isEmpty) {
                  return Center(
                    child: Text(
                      'No tags match "$_searchQuery".',
                      style: TextStyle(color: a11y.secondaryText, fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tags.length,
                  itemBuilder: (context, index) {
                    final tag = tags[index];
                    final colour = _parseColour(tag.colour);
                    final isSelected = _selected.contains(tag.tagId);

                    final tile = GestureDetector(
                      onLongPress: () => setState(() {
                        _selectMode = true;
                        _selected.add(tag.tagId);
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? colour.withValues(alpha: 0.15)
                              : a11y.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          border: isSelected
                              ? Border.all(color: colour, width: 1.5)
                              : null,
                        ),
                        child: Material(
                          type: MaterialType.transparency,
                          borderRadius: BorderRadius.circular(16),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            onTap: _selectMode
                                ? () => setState(() {
                                    if (isSelected) {
                                      _selected.remove(tag.tagId);
                                    } else {
                                      _selected.add(tag.tagId);
                                    }
                                    if (_selected.isEmpty) {
                                      _selectMode = false;
                                    }
                                  })
                                : () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TagDetailPage(tag: tag),
                                    ),
                                  ),
                            leading: isSelected
                                ? CircleAvatar(
                                    radius: 8,
                                    backgroundColor: colour,
                                    child: const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 12,
                                    ),
                                  )
                                : Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      color: colour,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                            trailing: _selectMode
                                ? null
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          color: colour,
                                          size: 18,
                                        ),
                                        onPressed: () => _openModal(tag: tag),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete tag',
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          size: 20,
                                        ),
                                        onPressed: () => _confirmDeleteTag(tag),
                                      ),
                                      Icon(Icons.chevron_right, color: colour),
                                    ],
                                  ),
                            subtitle: FutureBuilder<int>(
                              future: _memberCountForTag(tag.tagId),
                              builder: (context, countSnapshot) {
                                final count = countSnapshot.data;
                                if (count == null)
                                  return const SizedBox.shrink();
                                return Text(
                                  count == 1 ? '1 member' : '$count members',
                                  style: TextStyle(
                                    color: a11y.secondaryText,
                                    fontSize: 12,
                                  ),
                                );
                              },
                            ),
                            title: Text(
                              tag.name,
                              style: TextStyle(
                                color: a11y.primaryText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                    return tile;
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColour(String? hex) {
    final a11y = context.read<AccessibilityService>();
    if (hex == null) return a11y.primaryColor;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return a11y.primaryColor;
    }
  }
}

// ── Hex colour picker ──────────────────────────────────────────────────────────

class _HexColourPicker extends StatefulWidget {
  final Color initialColour;
  const _HexColourPicker({required this.initialColour});

  @override
  State<_HexColourPicker> createState() => _HexColourPickerState();
}

class _HexColourPickerState extends State<_HexColourPicker> {
  late TextEditingController _hexController;
  late Color _current;
  late double _hue, _sat, _val;
  bool _hexError = false;

  // Quick-pick swatches
  static const List<Color> _swatches = [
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

  @override
  void initState() {
    super.initState();
    _current = widget.initialColour;
    final hsv = HSVColor.fromColor(_current);
    _hue = hsv.hue;
    _sat = hsv.saturation;
    _val = hsv.value;
    _hexController = TextEditingController(text: _colourToHex(_current));
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  String _colourToHex(Color c) =>
      '#${c.value.toRadixString(16).substring(2).toUpperCase()}';

  void _updateFromHSV() {
    final newColour = HSVColor.fromAHSV(1.0, _hue, _sat, _val).toColor();
    setState(() {
      _current = newColour;
      _hexController.text = _colourToHex(newColour);
      _hexController.selection = TextSelection.collapsed(
        offset: _hexController.text.length,
      );
      _hexError = false;
    });
  }

  void _onHexChanged(String raw) {
    var s = raw.replaceAll('#', '').toUpperCase();
    if (s.length == 6) {
      try {
        final c = Color(int.parse('0xFF$s'));
        final hsv = HSVColor.fromColor(c);
        setState(() {
          _current = c;
          _hue = hsv.hue;
          _sat = hsv.saturation;
          _val = hsv.value;
          _hexError = false;
        });
      } catch (_) {
        setState(() => _hexError = true);
      }
    } else {
      setState(() => _hexError = s.isNotEmpty && s.length != 6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return AlertDialog(
      backgroundColor: a11y.cardBackground,
      title: Text(
        'Pick a colour',
        style: TextStyle(color: a11y.primaryText, fontWeight: FontWeight.w700),
      ),
      content: SizedBox(
        width: 280,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Preview swatch ────────────────────────────────────────
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: _current,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: _current.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Hue slider ────────────────────────────────────────────
            _SliderRow(
              label: 'H',
              value: _hue / 360,
              trackGradient: LinearGradient(
                colors: [
                  for (int i = 0; i <= 360; i += 30)
                    HSVColor.fromAHSV(1, i.toDouble(), 1, 1).toColor(),
                ],
              ),
              thumbColor: HSVColor.fromAHSV(1, _hue, 1, 1).toColor(),
              onChanged: (v) {
                _hue = v * 360;
                _updateFromHSV();
              },
            ),
            const SizedBox(height: 8),

            // ── Saturation slider ─────────────────────────────────────
            _SliderRow(
              label: 'S',
              value: _sat,
              trackGradient: LinearGradient(
                colors: [
                  HSVColor.fromAHSV(1, _hue, 0, _val).toColor(),
                  HSVColor.fromAHSV(1, _hue, 1, _val).toColor(),
                ],
              ),
              thumbColor: _current,
              onChanged: (v) {
                _sat = v;
                _updateFromHSV();
              },
            ),
            const SizedBox(height: 8),

            // ── Brightness slider ─────────────────────────────────────
            _SliderRow(
              label: 'B',
              value: _val,
              trackGradient: LinearGradient(
                colors: [
                  Colors.black,
                  HSVColor.fromAHSV(1, _hue, _sat, 1).toColor(),
                ],
              ),
              thumbColor: _current,
              onChanged: (v) {
                _val = v;
                _updateFromHSV();
              },
            ),
            const SizedBox(height: 14),

            // ── Hex input ─────────────────────────────────────────────
            TextField(
              controller: _hexController,
              onChanged: _onHexChanged,
              style: TextStyle(
                color: a11y.primaryText,
                fontFamily: 'monospace',
                letterSpacing: 1.5,
              ),
              maxLength: 7,
              inputFormatters: [
                TextInputFormatter.withFunction((old, newVal) {
                  var s = newVal.text.toUpperCase();
                  if (!s.startsWith('#')) s = '#$s';
                  if (s.length > 7) s = s.substring(0, 7);
                  return newVal.copyWith(
                    text: s,
                    selection: TextSelection.collapsed(offset: s.length),
                  );
                }),
              ],
              decoration: InputDecoration(
                labelText: 'Hex',
                labelStyle: TextStyle(color: a11y.secondaryText),
                counterText: '',
                errorText: _hexError ? 'Invalid hex' : null,
                filled: true,
                fillColor: a11y.cardBackground2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: _current),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Quick swatches ────────────────────────────────────────
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _swatches.map((c) {
                final isActive = _current.value == c.value;
                return GestureDetector(
                  onTap: () {
                    final hsv = HSVColor.fromColor(c);
                    setState(() {
                      _current = c;
                      _hue = hsv.hue;
                      _sat = hsv.saturation;
                      _val = hsv.value;
                      _hexController.text = _colourToHex(c);
                      _hexError = false;
                    });
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(6),
                      border: isActive
                          ? Border.all(color: Colors.white, width: 2.5)
                          : null,
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: c.withValues(alpha: 0.5),
                                blurRadius: 6,
                              ),
                            ]
                          : null,
                    ),
                    child: isActive
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: a11y.secondaryText)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _current),
          child: Text(
            'Apply',
            style: TextStyle(color: _current, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

// ── Thin slider row helper ─────────────────────────────────────────────────────

class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final LinearGradient trackGradient;
  final Color thumbColor;
  final ValueChanged<double> onChanged;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.trackGradient,
    required this.thumbColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final a11y = context.read<AccessibilityService>();
    return Row(
      children: [
        SizedBox(
          width: 16,
          child: Text(
            label,
            style: TextStyle(
              color: a11y.secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 10,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: Colors.transparent,
              inactiveTrackColor: Colors.transparent,
              thumbColor: thumbColor,
              overlayColor: thumbColor.withValues(alpha: 0.2),
              trackShape: _GradientTrackShape(gradient: trackGradient),
            ),
            child: Slider(value: value.clamp(0.0, 1.0), onChanged: onChanged),
          ),
        ),
      ],
    );
  }
}

class _GradientTrackShape extends SliderTrackShape {
  final LinearGradient gradient;
  const _GradientTrackShape({required this.gradient});

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final trackHeight = sliderTheme.trackHeight ?? 10;
    final trackLeft = offset.dx;
    final trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    return Rect.fromLTWH(
      trackLeft,
      trackTop,
      parentBox.size.width,
      trackHeight,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(5));
    final paint = Paint()..shader = gradient.createShader(rect);
    context.canvas.drawRRect(rRect, paint);
  }
}

// ── Tag Modal ──────────────────────────────────────────────────────────────────

class _TagModal extends StatefulWidget {
  final Tag? tag;
  const _TagModal({this.tag});

  @override
  State<_TagModal> createState() => _TagModalState();
}

class _TagModalState extends State<_TagModal> {
  final _nameController = TextEditingController();
  Color? _selectedColour;

  @override
  void initState() {
    super.initState();
    if (widget.tag != null) {
      _nameController.text = widget.tag!.name;
      _selectedColour = _parseColour(widget.tag!.colour);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Color _parseColour(String? hex) {
    if (hex == null) return context.read<AccessibilityService>().primaryColor;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return context.read<AccessibilityService>().primaryColor;
    }
  }

  String _colourToHex(Color c) =>
      '#${c.value.toRadixString(16).substring(2).toUpperCase()}';

  Future<void> _save() async {
    final a11y = context.read<AccessibilityService>();
    if (_nameController.text.trim().isEmpty) return;
    final companion = TagsCompanion(
      systemId: const Value(1),
      name: Value(_nameController.text.trim()),
      colour: Value(_colourToHex(_selectedColour ?? a11y.primaryColor)),
    );
    if (widget.tag == null) {
      await db.into(db.tags).insert(companion);
    } else {
      await (db.update(
        db.tags,
      )..where((t) => t.tagId.equals(widget.tag!.tagId))).write(companion);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final a11y = context.read<AccessibilityService>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text('Delete Tag', style: TextStyle(color: a11y.primaryText)),
        content: Text(
          'Delete "${widget.tag!.name}"? It will be removed from all members.',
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
    if (confirm == true) {
      await (db.delete(
        db.tags,
      )..where((t) => t.tagId.equals(widget.tag!.tagId))).go();
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _pickColour() async {
    final a11y = context.read<AccessibilityService>();
    final picked = await showDialog<Color>(
      context: context,
      builder: (_) =>
          _HexColourPicker(initialColour: _selectedColour ?? a11y.primaryColor),
    );
    if (picked != null) setState(() => _selectedColour = picked);
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final isEditing = widget.tag != null;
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
              isEditing ? 'Edit Tag' : 'New Tag',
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
                labelText: 'Tag Name *',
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
            // ── Colour row ──────────────────────────────────────────
            GestureDetector(
              onTap: _pickColour,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: a11y.cardBackground2,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: effectiveColour,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: effectiveColour.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Colour',
                            style: TextStyle(
                              color: a11y.primaryText,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '#${effectiveColour.value.toRadixString(16).substring(2).toUpperCase()}',
                            style: TextStyle(
                              color: a11y.secondaryText,
                              fontSize: 12,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.colorize_outlined,
                      color: a11y.secondaryText,
                      size: 18,
                    ),
                  ],
                ),
              ),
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
                  isEditing ? 'Save Changes' : 'Create Tag',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            if (isEditing) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _delete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFF6B6B),
                    side: const BorderSide(color: Color(0xFFFF6B6B)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Delete Tag'),
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class TagDetailPage extends StatefulWidget {
  final Tag tag;
  const TagDetailPage({super.key, required this.tag});

  @override
  State<TagDetailPage> createState() => _TagDetailPageState();
}

class _TagDetailPageState extends State<TagDetailPage> {
  final Set<int> _selected = {};
  bool _selectMode = false;
  List<Alter> _alters = [];
  bool _loading = true;

  Color _parseColour(String? hex, Color fallback) {
    if (hex == null) return fallback;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return fallback;
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final alterTags = await (db.select(
      db.alterTags,
    )..where((at) => at.tagId.equals(widget.tag.tagId))).get();
    if (alterTags.isEmpty) {
      if (mounted) {
        setState(() {
          _alters = [];
          _loading = false;
        });
      }
      return;
    }
    final ids = alterTags.map((at) => at.alterId).toList();
    final alters =
        await (db.select(db.alters)
              ..where(
                (a) => Expression.and([
                  a.alterId.isIn(ids),
                  a.isArchived.equals(false),
                ]),
              )
              ..orderBy([(a) => OrderingTerm.asc(a.name)]))
            .get();
    if (mounted) {
      setState(() {
        _alters = alters;
        _loading = false;
      });
    }
  }

  Future<void> _removeSelected() async {
    for (final alterId in _selected) {
      await (db.delete(db.alterTags)..where(
            (at) => Expression.and([
              at.alterId.equals(alterId),
              at.tagId.equals(widget.tag.tagId),
            ]),
          ))
          .go();
    }
    _selected.clear();
    _selectMode = false;
    _load();
  }

  Future<void> _showAddAltersSheet(AccessibilityService a11y) async {
    final taggedIds = _alters.map((a) => a.alterId).toSet();
    final all =
        await (db.select(db.alters)
              ..where((a) => a.isArchived.equals(false))
              ..orderBy([(a) => OrderingTerm.asc(a.name)]))
            .get();
    final untagged = all.where((a) => !taggedIds.contains(a.alterId)).toList();
    if (!mounted) return;

    final colour = _parseColour(widget.tag.colour, a11y.primaryColor);
    final picked = <int>{};

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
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
                        'Add members to tag',
                        style: TextStyle(
                          color: a11y.primaryText,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      if (picked.isNotEmpty)
                        TextButton(
                          onPressed: () async {
                            Navigator.pop(ctx);
                            for (final id in picked) {
                              await db
                                  .into(db.alterTags)
                                  .insertOnConflictUpdate(
                                    AlterTagsCompanion.insert(
                                      alterId: id,
                                      tagId: widget.tag.tagId,
                                    ),
                                  );
                            }
                            _load();
                          },
                          child: Text(
                            'Add ${picked.length}',
                            style: TextStyle(
                              color: colour,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (untagged.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'All members already have this tag.',
                      style: TextStyle(color: a11y.secondaryText),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(ctx).size.height * 0.5,
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: untagged.length,
                      itemBuilder: (_, i) {
                        final alter = untagged[i];
                        final ac = _parseColour(alter.colour, colour);
                        ImageProvider? img;
                        if (alter.avatarPath != null &&
                            File(alter.avatarPath!).existsSync()) {
                          img = FileImage(File(alter.avatarPath!));
                        } else if (alter.avatarUrl != null &&
                            alter.avatarUrl!.isNotEmpty) {
                          img = NetworkImage(alter.avatarUrl!);
                        }
                        final isSelected = picked.contains(alter.alterId);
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
                            style: TextStyle(color: a11y.primaryText),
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
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final colour = _parseColour(widget.tag.colour, a11y.primaryColor);

    return Scaffold(
      backgroundColor: a11y.cardBackground2,
      appBar: AppBar(
        backgroundColor: a11y.cardBackground,
        foregroundColor: a11y.primaryText,
        title: Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: colour,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _selectMode ? '${_selected.length} selected' : widget.tag.name,
              style: TextStyle(
                color: a11y.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        actions: [
          if (_selectMode) ...[
            IconButton(
              icon: Icon(Icons.select_all, color: a11y.primaryText),
              tooltip: 'Select all',
              onPressed: () => setState(() {
                if (_selected.length == _alters.length) {
                  _selected.clear();
                } else {
                  _selected.addAll(_alters.map((a) => a.alterId));
                }
              }),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(() {
                _selected.clear();
                _selectMode = false;
              }),
            ),
          ] else ...[
            IconButton(
              icon: Icon(Icons.person_add_outlined, color: a11y.primaryText),
              tooltip: 'Add members',
              onPressed: () => _showAddAltersSheet(a11y),
            ),
          ],
        ],
      ),
      floatingActionButton: _selectMode && _selected.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: a11y.cardBackground,
                    title: Text(
                      'Remove ${_selected.length} member(s)?',
                      style: TextStyle(color: a11y.primaryText),
                    ),
                    content: Text(
                      'They will be removed from this tag.',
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
                          'Remove',
                          style: TextStyle(color: Color(0xFFFF6B6B)),
                        ),
                      ),
                    ],
                  ),
                );
                if (confirm == true) _removeSelected();
              },
              backgroundColor: const Color(0xFFFF6B6B),
              icon: const Icon(Icons.label_off_outlined, color: Colors.white),
              label: Text(
                'Remove ${_selected.length}',
                style: const TextStyle(color: Colors.white),
              ),
            )
          : null,
      body: _loading
          ? Center(child: CircularProgressIndicator(color: colour))
          : _alters.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.people_outline,
                    color: a11y.dividerColor,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No members with this tag yet.',
                    style: TextStyle(color: a11y.secondaryText),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => _showAddAltersSheet(a11y),
                    icon: Icon(Icons.person_add_outlined, color: colour),
                    label: Text('Add members', style: TextStyle(color: colour)),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _alters.length,
              itemBuilder: (context, i) {
                final alter = _alters[i];
                final alterColour = _parseColour(alter.colour, colour);
                final isSelected = _selected.contains(alter.alterId);
                ImageProvider? img;
                if (alter.avatarPath != null &&
                    File(alter.avatarPath!).existsSync()) {
                  img = FileImage(File(alter.avatarPath!));
                } else if (alter.avatarUrl != null &&
                    alter.avatarUrl!.isNotEmpty) {
                  img = NetworkImage(alter.avatarUrl!);
                }
                return GestureDetector(
                  onLongPress: () => setState(() {
                    _selectMode = true;
                    _selected.add(alter.alterId);
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colour.withValues(alpha: 0.15)
                          : a11y.cardBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: isSelected
                          ? Border.all(color: colour, width: 1.5)
                          : null,
                    ),
                    child: ListTile(
                      onTap: _selectMode
                          ? () => setState(() {
                              if (isSelected) {
                                _selected.remove(alter.alterId);
                              } else {
                                _selected.add(alter.alterId);
                              }
                              if (_selected.isEmpty) {
                                _selectMode = false;
                              }
                            })
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AlterProfilePage(alter: alter),
                              ),
                            ),
                      leading: isSelected
                          ? CircleAvatar(
                              radius: 20,
                              backgroundColor: colour,
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 18,
                              ),
                            )
                          : CircleAvatar(
                              radius: 20,
                              backgroundColor: alterColour,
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
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: alter.pronouns != null
                          ? Text(
                              alter.pronouns!,
                              style: TextStyle(
                                color: a11y.secondaryText,
                                fontSize: 12,
                              ),
                            )
                          : null,
                      trailing: _selectMode
                          ? null
                          : Icon(Icons.chevron_right, color: a11y.dividerColor),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
