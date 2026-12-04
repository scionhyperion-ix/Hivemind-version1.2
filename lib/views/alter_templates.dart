import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value, OrderingTerm;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';

// ── Template roles ─────────────────────────────────────────────────────────
const kAlterRoles = [
  'Protector',
  'Caretaker',
  'Gatekeeper',
  'Host',
  'Persecutor',
  'Trauma Holder',
  'Little',
  'Mediator',
  'Emotional Anchor',
  'Memory Holder',
  'Social Fronter',
  'Other',
];

// ── Template service helpers ───────────────────────────────────────────────
Future<AlterTemplate> saveTemplateFromAlter({
  required Alter alter,
  required String templateName,
  required String? role,
}) async {
  // Grab this alter's custom fields
  final fields =
      await (db.select(db.customFields)
            ..where((cf) => cf.alterId.equals(alter.alterId))
            ..orderBy([
              (cf) => OrderingTerm.asc(cf.sortOrder),
              (cf) => OrderingTerm.asc(cf.fieldId),
            ]))
          .get();

  final fieldJson = jsonEncode(
    fields
        .map(
          (f) => {
            'fieldName': f.fieldName,
            'fieldValue': f.fieldValue,
            'sortOrder': f.sortOrder,
            'fieldType': f.fieldType,
            'isPrivate': f.isPrivate,
          },
        )
        .toList(),
  );

  final id = await db
      .into(db.alterTemplates)
      .insert(
        AlterTemplatesCompanion(
          templateName: Value(templateName),
          role: Value(role),
          pronouns: Value(alter.pronouns),
          description: Value(alter.description),
          colour: Value(alter.colour),
          customFieldsJson: Value(fieldJson),
        ),
      );

  return await (db.select(
    db.alterTemplates,
  )..where((t) => t.templateId.equals(id))).getSingle();
}

List<Map<String, dynamic>> parseTemplateFields(AlterTemplate template) {
  if (template.customFieldsJson == null) return [];
  try {
    return List<Map<String, dynamic>>.from(
      jsonDecode(template.customFieldsJson!),
    );
  } catch (_) {
    return [];
  }
}

// ── Save-as-template bottom sheet ──────────────────────────────────────────
Future<void> showSaveTemplateSheet(BuildContext context, Alter alter) async {
  final nameController = TextEditingController(
    text: alter.displayName ?? alter.name,
  );
  String? selectedRole;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AccessibilityService.instance.cardBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => StatefulBuilder(
      builder: (context, setSheet) => Padding(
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
            // Handle
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AccessibilityService.instance.secondaryText.withValues(
                    alpha: 0.6,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Save as Template',
              style: TextStyle(
                color: AccessibilityService.instance.primaryText,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Saves pronouns, description, colour and custom fields, including their values and privacy settings.',
              style: TextStyle(
                color: AccessibilityService.instance.secondaryText,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),
            // Template name
            TextField(
              controller: nameController,
              onChanged: (_) => setSheet(() {}),
              style: TextStyle(
                color: AccessibilityService.instance.primaryText,
              ),
              decoration: InputDecoration(
                labelText: 'Template Name *',
                labelStyle: TextStyle(
                  color: AccessibilityService.instance.secondaryText,
                ),
                filled: true,
                fillColor: AccessibilityService.instance.cardBackground2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: AccessibilityService.instance.primaryColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Role picker
            Text(
              'Role / Type',
              style: TextStyle(
                color: AccessibilityService.instance.secondaryText,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: kAlterRoles.map((role) {
                final isSelected = selectedRole == role;
                return GestureDetector(
                  onTap: () =>
                      setSheet(() => selectedRole = isSelected ? null : role),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AccessibilityService.instance.primaryColor
                                .withValues(alpha: 0.3)
                          : AccessibilityService.instance.cardBackground2,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AccessibilityService.instance.primaryColor
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      role,
                      style: TextStyle(
                        color: isSelected
                            ? AccessibilityService.instance.primaryColor
                            : AccessibilityService.instance.secondaryText,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        fontSize: 13,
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
                onPressed: nameController.text.trim().isEmpty
                    ? null
                    : () async {
                        await saveTemplateFromAlter(
                          alter: alter,
                          templateName: nameController.text.trim(),
                          role: selectedRole,
                        );
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Template "${nameController.text.trim()}" saved!',
                              ),
                              backgroundColor: const Color(0xFF2ECC71),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AccessibilityService.instance.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Save Template',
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

// ── Use-template picker sheet ──────────────────────────────────────────────
Future<AlterTemplate?> showTemplatePicker(BuildContext context) async {
  final templates = await (db.select(
    db.alterTemplates,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();

  if (!context.mounted) return null;

  if (templates.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'No templates yet save one from an existing member first.',
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    return null;
  }

  return showModalBottomSheet<AlterTemplate>(
    context: context,
    backgroundColor: AccessibilityService.instance.cardBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _TemplatePickerSheet(templates: templates),
  );
}

class _TemplatePickerSheet extends StatefulWidget {
  final List<AlterTemplate> templates;
  const _TemplatePickerSheet({required this.templates});

  @override
  State<_TemplatePickerSheet> createState() => _TemplatePickerSheetState();
}

class _TemplatePickerSheetState extends State<_TemplatePickerSheet> {
  String _filter = '';

  Color _parseColour(String? hex) {
    if (hex == null) return AccessibilityService.instance.primaryColor;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AccessibilityService.instance.primaryColor;
    }
  }

  Future<void> _deleteTemplate(AlterTemplate template) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AccessibilityService.instance.cardBackground,
        title: Text(
          'Delete Template',
          style: TextStyle(color: AccessibilityService.instance.primaryText),
        ),
        content: Text(
          'Delete "${template.templateName}"?',
          style: TextStyle(color: AccessibilityService.instance.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: AccessibilityService.instance.secondaryText,
              ),
            ),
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
        db.alterTemplates,
      )..where((t) => t.templateId.equals(template.templateId))).go();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.templates
        .where(
          (t) =>
              t.templateName.toLowerCase().contains(_filter.toLowerCase()) ||
              (t.role?.toLowerCase().contains(_filter.toLowerCase()) ?? false),
        )
        .toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AccessibilityService.instance.secondaryText.withValues(
                  alpha: 0.6,
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Use a Template',
            style: TextStyle(
              color: AccessibilityService.instance.primaryText,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          // Search
          TextField(
            onChanged: (v) => setState(() => _filter = v),
            style: TextStyle(color: AccessibilityService.instance.primaryText),
            decoration: InputDecoration(
              hintText: 'Search templates...',
              hintStyle: TextStyle(
                color: AccessibilityService.instance.secondaryText.withValues(
                  alpha: 0.6,
                ),
              ),
              prefixIcon: Icon(
                Icons.search,
                color: AccessibilityService.instance.secondaryText,
              ),
              filled: true,
              fillColor: AccessibilityService.instance.cardBackground2,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: filtered.length,
              itemBuilder: (context, i) {
                final t = filtered[i];
                final colour = _parseColour(t.colour);
                final fields = parseTemplateFields(t);
                return GestureDetector(
                  onTap: () => Navigator.pop(context, t),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AccessibilityService.instance.cardBackground2,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colour.withValues(alpha: 0.4),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Colour dot
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colour,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              t.templateName[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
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
                                t.templateName,
                                style: TextStyle(
                                  color:
                                      AccessibilityService.instance.primaryText,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  if (t.role != null) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colour.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        t.role!,
                                        style: TextStyle(
                                          color: colour,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  if (t.pronouns != null)
                                    Text(
                                      t.pronouns!,
                                      style: TextStyle(
                                        color: AccessibilityService
                                            .instance
                                            .secondaryText,
                                        fontSize: 12,
                                      ),
                                    ),
                                  if (fields.isNotEmpty)
                                    Text(
                                      '  · ${fields.length} field${fields.length == 1 ? '' : 's'}',
                                      style: TextStyle(
                                        color: AccessibilityService
                                            .instance
                                            .secondaryText
                                            .withValues(alpha: 0.6),
                                        fontSize: 11,
                                      ),
                                    ),
                                ],
                              ),
                              if (t.description != null) ...[
                                const SizedBox(height: 4),
                                Text(
                                  t.description!,
                                  style: TextStyle(
                                    color: AccessibilityService
                                        .instance
                                        .secondaryText,
                                    fontSize: 12,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Color(0xFFFF6B6B),
                            size: 18,
                          ),
                          onPressed: () => _deleteTemplate(t),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
