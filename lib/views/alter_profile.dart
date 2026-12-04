import 'journal.dart';
import 'dart:io';
import 'package:gif/gif.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:drift/drift.dart' show Value, Expression, OrderingTerm;
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/custom_field_service.dart';
import '../services/accessibility_service.dart';
import '../services/image_service.dart';
import '../services/url_resolver_service.dart';
import '../widgets/markdown_renderer.dart';
import '../widgets/text_template_picker.dart';
import 'members.dart';
import 'relationships.dart';
import 'member_front_history.dart';
import 'direct_relationships.dart';
import 'relationship_group_profile.dart';

class AlterProfilePage extends StatefulWidget {
  final Alter alter;
  const AlterProfilePage({super.key, required this.alter});

  @override
  State<AlterProfilePage> createState() => _AlterProfilePageState();
}

class _AlterProfilePageState extends State<AlterProfilePage>
    with SingleTickerProviderStateMixin {
  late Alter _alter;
  late TabController _tabController;
  int _detailsRebuildKey = 0;
  final _detailsScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _alter = widget.alter;
    _tabController = TabController(length: 2, vsync: this);
    _sanitizeImagePaths();
  }

  Future<void> _sanitizeImagePaths() async {
    bool needsUpdate = false;
    AltersCompanion update = const AltersCompanion();

    if (_alter.avatarPath != null && !File(_alter.avatarPath!).existsSync()) {
      update = update.copyWith(avatarPath: const Value(null));
      needsUpdate = true;
    }

    if (_alter.bannerPath != null && !File(_alter.bannerPath!).existsSync()) {
      update = update.copyWith(bannerPath: const Value(null));
      needsUpdate = true;
    }

    if (needsUpdate) {
      await (db.update(
        db.alters,
      )..where((a) => a.alterId.equals(_alter.alterId))).write(update);
    }
  }

  @override
  void dispose() {
    _detailsScrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Color get _colour => _parseColour(_alter.colour);

  Widget _buildImage(
    String path, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
  }) {
    if (path.toLowerCase().endsWith('.gif')) {
      return Gif(
        image: FileImage(File(path)),
        autostart: Autostart.loop,
        fit: fit,
        width: width,
        height: height,
        placeholder: (context) => const SizedBox(),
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

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  ImageProvider? _getAvatarImage() {
    if (_alter.avatarUrl != null && _alter.avatarUrl!.isNotEmpty) {
      return NetworkImage(_alter.avatarUrl!);
    }
    return null;
  }

  bool _hasNetworkAvatar() =>
      _alter.avatarUrl != null && _alter.avatarUrl!.isNotEmpty;

  Future<List<Tag>> _getAlterTags() async {
    final alterTags = await (db.select(
      db.alterTags,
    )..where((at) => at.alterId.equals(_alter.alterId))).get();
    if (alterTags.isEmpty) return [];
    final tagIds = alterTags.map((at) => at.tagId).toList();
    return (db.select(db.tags)..where((t) => t.tagId.isIn(tagIds))).get();
  }

  Future<Subsystem?> _getSubsystem() async {
    if (_alter.subsystemId == null) return null;
    return (db.select(db.subsystems)
          ..where((s) => s.subsystemId.equals(_alter.subsystemId!)))
        .getSingleOrNull();
  }

  Future<List<CustomField>> _getCustomFields() async {
    final all =
        await (db.select(db.customFields)
              ..where((cf) => cf.alterId.equals(_alter.alterId))
              ..orderBy([
                (cf) => OrderingTerm.asc(cf.sortOrder),
                (cf) => OrderingTerm.asc(cf.fieldId),
              ]))
            .get();
    return all
        .where(
          (f) =>
              (f.fieldValue != null && f.fieldValue!.isNotEmpty) ||
              f.sortOrder > 0,
        )
        .toList();
  }

  Future<List<CustomField>> _getUnusedGlobalFields() async {
    final globalFields = await CustomFieldService(db).globals();
    final existingFields = await (db.select(
      db.customFields,
    )..where((cf) => cf.alterId.equals(_alter.alterId))).get();
    final usedNames = existingFields
        .where(
          (f) =>
              (f.fieldValue != null && f.fieldValue!.isNotEmpty) ||
              f.sortOrder > 0,
        )
        .map((f) => f.fieldName)
        .toSet();
    return globalFields.where((f) => !usedNames.contains(f.fieldName)).toList();
  }

  Future<void> _addFieldToAlter(CustomField global) async {
    final existing = await _getCustomFields();
    final nextOrder =
        existing.fold<int>(
          0,
          (order, f) => f.sortOrder > order ? f.sortOrder : order,
        ) +
        1;
    final existingRow =
        await (db.select(db.customFields)..where(
              (cf) => Expression.and([
                cf.alterId.equals(_alter.alterId),
                cf.fieldName.equals(global.fieldName),
              ]),
            ))
            .getSingleOrNull();
    if (existingRow != null) {
      await (db.update(db.customFields)
            ..where((cf) => cf.fieldId.equals(existingRow.fieldId)))
          .write(CustomFieldsCompanion(sortOrder: Value(nextOrder)));
    } else {
      await db
          .into(db.customFields)
          .insert(
            CustomFieldsCompanion.insert(
              alterId: _alter.alterId,
              fieldName: global.fieldName,
              fieldType: Value(global.fieldType),
              isPrivate: Value(global.isPrivate),
              sortOrder: Value(nextOrder),
            ),
          );
    }
    setState(() => _detailsRebuildKey++);
  }

  Future<void> _reorderFields(List<CustomField> fields) async {
    await db.transaction(() async {
      for (var i = 0; i < fields.length; i++) {
        await (db.update(db.customFields)
              ..where((cf) => cf.fieldId.equals(fields[i].fieldId)))
            .write(CustomFieldsCompanion(sortOrder: Value(i + 1)));
      }
    });
  }

  /// Returns all RelationshipGroups that this alter is a member of.
  Future<List<RelationshipGroup>> _getRelationshipGroups() async {
    final memberships = await (db.select(
      db.relationshipMembers,
    )..where((m) => m.alterId.equals(_alter.alterId))).get();
    if (memberships.isEmpty) return [];
    final groupIds = memberships.map((m) => m.groupId).toList();
    return (db.select(
      db.relationshipGroups,
    )..where((g) => g.relationshipGroupId.isIn(groupIds))).get();
  }

  void _editField(CustomField field) async {
    switch (field.fieldType) {
      case 'date':
        await _editDateField(field);
        break;
      case 'number':
        await _editTextField(field, numeric: true);
        break;
      case 'link':
        await _editTextField(field, isLink: true);
        break;
      default:
        await _editTextField(field);
    }
  }

  Future<void> _confirmRemoveField(CustomField field) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove field?'),
        content: Text(
          'Remove "${field.fieldName}" and its value from this member? The global definition and other members stay unchanged.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (remove == true && mounted) await _deleteFieldFromAlter(field);
  }

  Future<void> _deleteFieldFromAlter(CustomField field) async {
    try {
      await CustomFieldService(db).deleteField(field);
      if (mounted) setState(() => _detailsRebuildKey++);
    } catch (error) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is FormatException
                  ? error.message
                  : 'Could not remove this field. Please try again.',
            ),
          ),
        );
    }
  }

  Future<void> _editDateField(CustomField field) async {
    if (!mounted) return;
    final a11y = context.read<AccessibilityService>();
    final colour = _colour;
    final cardBg = a11y.cardBackground;
    final primaryTx = a11y.primaryText;

    final initial =
        CustomFieldService.parseDate(field.fieldValue) ?? DateTime.now();

    if (!mounted) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(initial.year < 1900 ? initial.year : 1900),
      lastDate: DateTime(initial.year > 2100 ? initial.year + 1 : 2100, 12, 31),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.dark(
            primary: colour,
            onPrimary: Colors.white,
            surface: cardBg,
            onSurface: primaryTx,
          ),
          dialogTheme: DialogThemeData(backgroundColor: cardBg),
        ),
        child: child!,
      ),
    );

    if (picked == null || !mounted) return;

    final formatted =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';

    await (db.update(db.customFields)
          ..where((cf) => cf.fieldId.equals(field.fieldId)))
        .write(CustomFieldsCompanion(fieldValue: Value(formatted)));
    if (mounted) setState(() => _detailsRebuildKey++);
  }

  Future<void> _editTextField(
    CustomField field, {
    bool numeric = false,
    bool isLink = false,
  }) async {
    if (!mounted) return;
    final a11y = context.read<AccessibilityService>();
    final colour = _colour;
    final cardBg = a11y.cardBackground;
    final primaryTx = a11y.primaryText;
    final secondaryTx = a11y.secondaryText;
    final inputFill = a11y.inputFill;
    final navigator = Navigator.of(context);

    final controller = TextEditingController(text: field.fieldValue ?? '');

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardBg,
        title: Row(
          children: [
            Icon(_fieldTypeIcon(field.fieldType), color: colour, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(field.fieldName, style: TextStyle(color: primaryTx)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!numeric && !isLink) ...[
              UseTemplateButton(controller: controller, colour: colour),
              const SizedBox(height: 8),
            ],
            TextField(
              controller: controller,
              style: TextStyle(color: primaryTx),
              maxLines: numeric || isLink ? 1 : 5,
              keyboardType: numeric
                  ? TextInputType.number
                  : isLink
                  ? TextInputType.url
                  : TextInputType.multiline,
              inputFormatters: numeric
                  ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
                  : null,
              decoration: InputDecoration(
                hintText: isLink
                    ? 'https://...'
                    : 'Supports **bold**, *italic*, [links](url)',
                hintStyle: TextStyle(color: secondaryTx),
                filled: true,
                fillColor: inputFill,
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
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => navigator.pop(),
            child: Text('Cancel', style: TextStyle(color: secondaryTx)),
          ),
          TextButton(
            onPressed: () async {
              await (db.update(
                db.customFields,
              )..where((cf) => cf.fieldId.equals(field.fieldId))).write(
                CustomFieldsCompanion(
                  fieldValue: Value(controller.text.trim()),
                ),
              );
              if (!dialogContext.mounted) return;
              navigator.pop();
              if (mounted) setState(() => _detailsRebuildKey++);
            },
            child: Text('Save', style: TextStyle(color: colour)),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    String target = url;
    if (!target.startsWith('http://') && !target.startsWith('https://')) {
      target = 'https://$target';
    }
    final uri = Uri.tryParse(target);
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  IconData _fieldTypeIcon(String type) {
    switch (type) {
      case 'number':
        return Icons.numbers_outlined;
      case 'date':
        return Icons.calendar_today_outlined;
      case 'link':
        return Icons.link_outlined;
      default:
        return Icons.text_fields_outlined;
    }
  }

  void _openEditModal() {
    final a11y = context.read<AccessibilityService>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => AlterModal(alter: _alter),
    );
  }

  Future<void> _showImageSourceSheet({
    required Future<void> Function() onGallery,
    required Future<void> Function(String url) onUrl,
  }) async {
    if (!mounted) return;
    final cardBg = context.read<AccessibilityService>().cardBackground;
    await showModalBottomSheet(
      context: context,
      backgroundColor: cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (context) => _ImageSourceSheet(
        colour: _colour,
        onGallery: onGallery,
        onUrl: onUrl,
      ),
    );
  }

  Future<void> _pickAvatar() async {
    await _showImageSourceSheet(
      onGallery: () async {
        final path = await ImageService.instance.pickAndSaveImage(
          'avatars',
          context: context,
          cropAspectRatio: 1.0,
        );
        if (path == null) return;
        await (db.update(
          db.alters,
        )..where((a) => a.alterId.equals(_alter.alterId))).write(
          AltersCompanion(
            avatarPath: Value(path),
            avatarUrl: const Value(null),
          ),
        );
      },
      onUrl: (url) async {
        await (db.update(
          db.alters,
        )..where((a) => a.alterId.equals(_alter.alterId))).write(
          AltersCompanion(avatarUrl: Value(url), avatarPath: const Value(null)),
        );
      },
    );
  }

  Future<void> _pickBanner() async {
    await _showImageSourceSheet(
      onGallery: () async {
        final path = await ImageService.instance.pickAndSaveImage(
          'banners',
          context: context,
          cropAspectRatio: 3.0,
        );
        if (path == null) return;
        await (db.update(db.alters)
              ..where((a) => a.alterId.equals(_alter.alterId)))
            .write(AltersCompanion(bannerPath: Value(path)));
      },
      onUrl: (url) async {
        await (db.update(
          db.alters,
        )..where((a) => a.alterId.equals(_alter.alterId))).write(
          AltersCompanion(bannerUrl: Value(url), bannerPath: const Value(null)),
        );
      },
    );
  }

  Widget _fieldCard(CustomField field) {
    final a11y = context.read<AccessibilityService>();
    final isEmpty = field.fieldValue == null || field.fieldValue!.isEmpty;
    final isLink = field.fieldType == 'link';
    final isText = field.fieldType == 'text';
    final colour = _colour;

    return KeyedSubtree(
      key: ValueKey(field.fieldId),
      child: _card(
        margin: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: () => _editField(field),
          borderRadius: BorderRadius.circular(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _fieldTypeIcon(field.fieldType),
                          size: 12,
                          color: colour,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            field.fieldName,
                            style: TextStyle(
                              color: a11y.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (!isEmpty && isLink)
                      GestureDetector(
                        onTap: () => _launchUrl(field.fieldValue!),
                        child: Text(
                          field.fieldValue!,
                          style: const TextStyle(
                            color: Color(0xFF3498DB),
                            decoration: TextDecoration.underline,
                            decorationColor: Color(0xFF3498DB),
                          ),
                        ),
                      )
                    else if (!isEmpty && isText)
                      MdRenderer(
                        data: field.fieldValue!,
                        small: true,
                        accentOverride: colour,
                      )
                    else
                      Text(
                        isEmpty ? 'Tap to add...' : field.fieldValue!,
                        style: TextStyle(
                          color: isEmpty
                              ? a11y.secondaryText
                              : a11y.primaryText,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit ${field.fieldName}',
                onPressed: () => _editField(field),
                icon: Icon(
                  isEmpty ? Icons.add_outlined : Icons.edit_outlined,
                  color: a11y.secondaryText,
                  size: 18,
                ),
              ),
              IconButton(
                tooltip: 'Remove ${field.fieldName}',
                onPressed: () => _confirmRemoveField(field),
                icon: Icon(
                  Icons.delete_outline,
                  color: a11y.secondaryText,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final colour = _colour;

    return Scaffold(
      backgroundColor: a11y.cardBackground2,
      body: StreamBuilder<Alter?>(
        stream: (db.select(
          db.alters,
        )..where((a) => a.alterId.equals(_alter.alterId))).watchSingleOrNull(),
        builder: (context, snapshot) {
          if (snapshot.hasData && snapshot.data != null) {
            _alter = snapshot.data!;
          }

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                backgroundColor: a11y.cardBackground2,
                iconTheme: IconThemeData(color: a11y.primaryText),
                bottom: TabBar(
                  controller: _tabController,
                  indicatorColor: colour,
                  indicatorWeight: 3,
                  labelColor: colour,
                  unselectedLabelColor: a11y.secondaryText,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  tabs: const [
                    Tab(text: 'PROFILE'),
                    Tab(text: 'DETAILS'),
                  ],
                ),
                actions: [
                  if (_alter.bannerPath != null || _alter.bannerUrl != null)
                    IconButton(
                      icon: const Icon(
                        Icons.hide_image_outlined,
                        color: Colors.white,
                      ),
                      onPressed: () async {
                        await (db.update(db.alters)
                              ..where((a) => a.alterId.equals(_alter.alterId)))
                            .write(
                              const AltersCompanion(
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
                    onPressed: _openEditModal,
                    tooltip: 'Edit member',
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_alter.bannerPath != null &&
                          File(_alter.bannerPath!).existsSync())
                        _buildImage(_alter.bannerPath!, fit: BoxFit.cover)
                      else if (_alter.bannerUrl != null &&
                          _alter.bannerUrl!.isNotEmpty)
                        CachedNetworkImage(
                          imageUrl: _alter.bannerUrl!,
                          fit: BoxFit.cover,
                          fadeInDuration: const Duration(milliseconds: 200),
                          errorWidget: (_, __, ___) => Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  _colour.withValues(alpha: 0.8),
                                  a11y.cardBackground2,
                                ],
                              ),
                            ),
                          ),
                          placeholder: (_, __) =>
                              Container(color: _colour.withValues(alpha: 0.2)),
                        )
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
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 60),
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
                                            _alter.avatarPath != null &&
                                                File(
                                                  _alter.avatarPath!,
                                                ).existsSync()
                                            ? _buildImage(
                                                _alter.avatarPath!,
                                                width: 72,
                                                height: 72,
                                              )
                                            : _hasNetworkAvatar()
                                            ? CachedNetworkImage(
                                                imageUrl: _alter.avatarUrl!,
                                                width: 72,
                                                height: 72,
                                                fit: BoxFit.cover,
                                                fadeInDuration: const Duration(
                                                  milliseconds: 200,
                                                ),
                                                errorWidget: (_, __, ___) =>
                                                    CircleAvatar(
                                                      radius: 36,
                                                      backgroundColor: _colour,
                                                      child: Text(
                                                        _alter.name[0]
                                                            .toUpperCase(),
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 28,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                      ),
                                                    ),
                                                placeholder: (_, __) =>
                                                    CircleAvatar(
                                                      radius: 36,
                                                      backgroundColor: _colour
                                                          .withValues(
                                                            alpha: 0.4,
                                                          ),
                                                    ),
                                              )
                                            : CircleAvatar(
                                                radius: 36,
                                                backgroundColor: colour,
                                                backgroundImage:
                                                    _getAvatarImage(),
                                                child: _getAvatarImage() == null
                                                    ? Text(
                                                        _alter.name[0]
                                                            .toUpperCase(),
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                          fontSize: 28,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                      )
                                                    : null,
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
                                      _alter.displayName ?? _alter.name,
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
                                    if (_alter.displayName != null)
                                      Text(
                                        _alter.name,
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.7,
                                          ),
                                          fontSize: 14,
                                        ),
                                      ),
                                    if (_alter.pronouns != null)
                                      Text(
                                        _alter.pronouns!,
                                        style: TextStyle(
                                          color: Colors.white.withValues(
                                            alpha: 0.7,
                                          ),
                                          fontSize: 14,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (_alter.isPinned)
                                const Icon(
                                  Icons.push_pin,
                                  color: Colors.white,
                                  size: 20,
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
                  children: [_buildProfileTab(), _buildDetailsTab()],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProfileTab() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final a11y = context.watch<AccessibilityService>();
        final colour = _colour;
        final isDesktop = constraints.maxWidth > 600;

        Widget descriptionSection() {
          if (_alter.description == null || _alter.description!.isEmpty) {
            return const SizedBox();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionTitle('About'),
              const SizedBox(height: 4),
              _card(
                child: MdRenderer(
                  data: _alter.description!,
                  accentOverride: colour,
                ),
              ),
              const SizedBox(height: 16),
            ],
          );
        }

        Widget frontingStats() {
          return FutureBuilder<List<FrontEntry>>(
            future:
                (db.select(db.frontEntries)
                      ..where((f) => f.alterId.equals(_alter.alterId))
                      ..where((f) => f.endTime.isNotNull()))
                    .get(),
            builder: (context, snap) {
              if (!snap.hasData || snap.data!.isEmpty) return const SizedBox();
              final entries = snap.data!;
              final count = entries.length;
              Duration total = Duration.zero;
              for (final e in entries) {
                if (e.endTime != null) {
                  total += e.endTime!.difference(e.startTime);
                }
              }
              final hours = total.inHours;
              final mins = total.inMinutes % 60;
              final timeStr = hours > 0 ? '${hours}h ${mins}m' : '${mins}m';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Fronting'),
                  const SizedBox(height: 4),
                  _card(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statPill(
                          Icons.swap_horiz_outlined,
                          '$count',
                          'sessions',
                          colour,
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: a11y.dividerColor,
                        ),
                        _statPill(
                          Icons.timer_outlined,
                          timeStr,
                          'total',
                          colour,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
          );
        }

        Widget tagsSection() {
          return FutureBuilder<List<Tag>>(
            future: _getAlterTags(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isEmpty)
                return const SizedBox();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Tags'),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: snapshot.data!.map((tag) {
                      final c = _parseColour(tag.colour);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: c.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: c),
                        ),
                        child: Text(
                          tag.name,
                          style: TextStyle(
                            color: c,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
          );
        }

        Widget subsystemSection() {
          return FutureBuilder<Subsystem?>(
            future: _getSubsystem(),
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data == null)
                return const SizedBox();
              final sub = snapshot.data!;
              final c = _parseColour(sub.colour);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle('Subsystem'),
                  const SizedBox(height: 4),
                  _card(
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: c,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          sub.name,
                          style: TextStyle(
                            color: a11y.primaryText,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            },
          );
        }

        Widget relationshipsSection() {
          return FutureBuilder<List<RelationshipGroup>>(
            future: _getRelationshipGroups(),
            builder: (context, snapshot) {
              final groups = snapshot.data ?? [];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _sectionTitle('Relationships'),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RelationshipsPage(),
                          ),
                        ),
                        child: Text(
                          'View all',
                          style: TextStyle(color: colour, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DirectRelationshipsPage(memberId: _alter.alterId),
                      ),
                    ),
                    icon: const Icon(Icons.compare_arrows),
                    label: const Text('Direct relationships'),
                  ),
                  const SizedBox(height: 4),
                  if (groups.isEmpty)
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RelationshipsPage(),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: a11y.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.add_circle_outline,
                              color: colour,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Add a relationship group',
                                style: TextStyle(color: colour, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...groups.map((group) {
                      Widget leading;
                      if (group.avatarPath != null &&
                          File(group.avatarPath!).existsSync()) {
                        leading = ClipOval(
                          child: Image.file(
                            File(group.avatarPath!),
                            width: 32,
                            height: 32,
                            fit: BoxFit.cover,
                          ),
                        );
                      } else if (group.avatarUrl != null &&
                          group.avatarUrl!.isNotEmpty) {
                        leading = ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: group.avatarUrl!,
                            width: 32,
                            height: 32,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => CircleAvatar(
                              radius: 16,
                              backgroundColor: colour.withValues(alpha: 0.3),
                            ),
                            errorWidget: (_, __, ___) => CircleAvatar(
                              radius: 16,
                              backgroundColor: colour,
                              child: const Icon(
                                Icons.people_outline,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        );
                      } else {
                        leading = CircleAvatar(
                          radius: 16,
                          backgroundColor: colour.withValues(alpha: 0.2),
                          child: Icon(
                            Icons.people_outline,
                            color: colour,
                            size: 16,
                          ),
                        );
                      }

                      return GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                RelationshipGroupProfilePage(group: group),
                          ),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: a11y.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              leading,
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      group.name,
                                      style: TextStyle(
                                        color: a11y.primaryText,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    if (group.label != null &&
                                        group.label!.isNotEmpty)
                                      Text(
                                        group.label!,
                                        style: TextStyle(
                                          color: colour,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: a11y.secondaryText,
                                size: 18,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 16),
                ],
              );
            },
          );
        }

        if (isDesktop) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 5, child: descriptionSection()),
                const SizedBox(width: 20),
                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      tagsSection(),
                      subsystemSection(),
                      TextButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => Scaffold(
                              appBar: AppBar(
                                title: const Text('Member journals'),
                              ),
                              body: JournalPage(memberId: _alter.alterId),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.book_outlined),
                        label: const Text('Journals'),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                MemberFrontHistoryPage(member: _alter),
                          ),
                        ),
                        icon: const Icon(Icons.history),
                        label: const Text('Front history'),
                      ),
                      frontingStats(),
                      relationshipsSection(),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              descriptionSection(),
              tagsSection(),
              subsystemSection(),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: const Text('Member journals')),
                      body: JournalPage(memberId: _alter.alterId),
                    ),
                  ),
                ),
                icon: const Icon(Icons.book_outlined),
                label: const Text('Journals'),
              ),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MemberFrontHistoryPage(member: _alter),
                  ),
                ),
                icon: const Icon(Icons.history),
                label: const Text('Front history'),
              ),
              frontingStats(),
              relationshipsSection(),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailsTab() {
    return FutureBuilder<List<CustomField>>(
      future: _getCustomFields(),
      builder: (context, snapshot) {
        final a11y = context.watch<AccessibilityService>();
        final colour = _colour;
        if (!snapshot.hasData) {
          return Center(child: CircularProgressIndicator(color: colour));
        }
        final fields = snapshot.data!;
        final publicFields = fields.where((f) => !f.isPrivate).toList();
        final privateFields = fields.where((f) => f.isPrivate).toList();

        return SingleChildScrollView(
          key: PageStorageKey('member-details-${_alter.alterId}'),
          controller: _detailsScrollController,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('Details'),
                  FutureBuilder<List<CustomField>>(
                    key: ValueKey(_detailsRebuildKey),
                    future: _getUnusedGlobalFields(),
                    builder: (context, unusedSnap) {
                      final unused = unusedSnap.data ?? [];
                      if (unused.isEmpty) return const SizedBox();
                      return IconButton(
                        icon: Icon(
                          Icons.add_circle_outline,
                          color: colour,
                          size: 20,
                        ),
                        tooltip: 'Add field',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: () => _showAddFieldSheet(unused, a11y),
                      );
                    },
                  ),
                ],
              ),

              if (fields.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: a11y.cardBackground,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.text_fields_outlined,
                        color: a11y.secondaryText,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No fields added yet.',
                        style: TextStyle(color: a11y.secondaryText),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap + to add fields from Settings',
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

              if (publicFields.isNotEmpty) ...[
                ReorderableListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  onReorder: (oldIndex, newIndex) async {
                    if (newIndex > oldIndex) newIndex--;
                    final updated = List<CustomField>.from(publicFields);
                    final item = updated.removeAt(oldIndex);
                    updated.insert(newIndex, item);
                    await _reorderFields([...updated, ...privateFields]);
                    setState(() => _detailsRebuildKey++);
                  },
                  children: publicFields
                      .map(
                        (f) => Container(
                          key: ValueKey(f.fieldId),
                          child: _fieldCard(f),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
              ],

              if (privateFields.isNotEmpty) ...[
                _sectionTitleWithIcon('Private Details', Icons.lock_outline),
                ReorderableListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  onReorder: (oldIndex, newIndex) async {
                    if (newIndex > oldIndex) newIndex--;
                    final updated = List<CustomField>.from(privateFields);
                    final item = updated.removeAt(oldIndex);
                    updated.insert(newIndex, item);
                    await _reorderFields([...publicFields, ...updated]);
                    setState(() => _detailsRebuildKey++);
                  },
                  children: privateFields
                      .map(
                        (f) => Container(
                          key: ValueKey(f.fieldId),
                          child: _fieldCard(f),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
              ],
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  void _showAddFieldSheet(List<CustomField> unused, AccessibilityService a11y) {
    final searchController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final query = searchController.text.toLowerCase();
          final filtered = query.isEmpty
              ? unused
              : unused
                    .where((f) => f.fieldName.toLowerCase().contains(query))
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Text(
                    'Add Field',
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: TextField(
                    controller: searchController,
                    autofocus: true,
                    onChanged: (_) => setSheetState(() {}),
                    style: TextStyle(color: a11y.primaryText),
                    decoration: InputDecoration(
                      hintText: 'Search fields...',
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
                    maxHeight: MediaQuery.of(ctx).size.height * 0.45,
                  ),
                  child: filtered.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'No fields found.',
                            style: TextStyle(color: a11y.secondaryText),
                          ),
                        )
                      : ListView(
                          shrinkWrap: true,
                          children: filtered
                              .map(
                                (field) => ListTile(
                                  leading: Icon(
                                    _fieldTypeIcon(field.fieldType),
                                    color: _colour,
                                    size: 20,
                                  ),
                                  title: Text(
                                    field.fieldName,
                                    style: TextStyle(color: a11y.primaryText),
                                  ),
                                  subtitle: field.isPrivate
                                      ? Text(
                                          'Private',
                                          style: TextStyle(
                                            color: a11y.secondaryText,
                                            fontSize: 11,
                                          ),
                                        )
                                      : null,
                                  onTap: () async {
                                    Navigator.pop(ctx);
                                    await _addFieldToAlter(field);
                                  },
                                ),
                              )
                              .toList(),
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

  Widget _statPill(IconData icon, String value, String label, Color colour) {
    final a11y = context.read<AccessibilityService>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: colour, size: 18),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: a11y.primaryText,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
        Text(label, style: TextStyle(color: a11y.secondaryText, fontSize: 11)),
      ],
    );
  }

  Widget _sectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: TextStyle(
        color: _colour,
        fontWeight: FontWeight.w800,
        fontSize: 13,
        letterSpacing: 1.2,
      ),
    ),
  );

  Widget _sectionTitleWithIcon(String title, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Icon(icon, color: _colour, size: 14),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            color: _colour,
            fontWeight: FontWeight.w800,
            fontSize: 13,
            letterSpacing: 1.2,
          ),
        ),
      ],
    ),
  );

  Widget _card({required Widget child, EdgeInsets? margin}) {
    final a11y = context.read<AccessibilityService>();
    return Container(
      margin: margin ?? const EdgeInsets.only(bottom: 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _ImageSourceSheet extends StatefulWidget {
  final Future<void> Function() onGallery;
  final Future<void> Function(String url) onUrl;
  final Color colour;

  const _ImageSourceSheet({
    required this.onGallery,
    required this.onUrl,
    required this.colour,
  });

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
    final colour = widget.colour;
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
                color: colour.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.photo_library_outlined, color: colour),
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
            'Or paste any image URL or share link',
            style: TextStyle(color: a11y.secondaryText, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            'Pinterest, Tumblr, short links all work!',
            style: TextStyle(color: a11y.secondaryText, fontSize: 11),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _urlController,
            style: TextStyle(color: a11y.primaryText),
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: 'https://pin.it/... or any image link',
              hintStyle: TextStyle(color: a11y.secondaryText),
              filled: true,
              fillColor: a11y.inputFill,
              prefixIcon: Icon(Icons.link, color: colour, size: 18),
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
                backgroundColor: colour,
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
