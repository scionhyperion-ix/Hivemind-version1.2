import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' show Value;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';

// ══════════════════════════════════════════════════════════════════════════════
// Custom Field Modal — create or edit a custom field shared across members.
// ══════════════════════════════════════════════════════════════════════════════

class CustomFieldModal extends StatefulWidget {
  final CustomField? field;
  const CustomFieldModal({super.key, this.field});

  @override
  State<CustomFieldModal> createState() => _CustomFieldModalState();
}

class _CustomFieldModalState extends State<CustomFieldModal> {
  final _nameController = TextEditingController();
  String _fieldType = 'text';

  @override
  void initState() {
    super.initState();
    if (widget.field != null) {
      _nameController.text = widget.field!.fieldName;
      _fieldType = widget.field!.fieldType;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameController.text.trim().isEmpty) return;

    if (widget.field == null) {
      await db.into(db.customFields).insert(CustomFieldsCompanion(
            alterId: const Value(0),
            fieldName: Value(_nameController.text.trim()),
            fieldType: Value(_fieldType),
            isPrivate: const Value(false),
          ));

      final alters = await (db.select(db.alters)
            ..where((a) => a.isArchived.equals(false)))
          .get();
      for (final alter in alters) {
        await db.into(db.customFields).insert(CustomFieldsCompanion(
              alterId: Value(alter.alterId),
              fieldName: Value(_nameController.text.trim()),
              fieldType: Value(_fieldType),
              isPrivate: const Value(false),
            ));
      }
    } else {
      await (db.update(db.customFields)
            ..where((cf) => cf.fieldName.equals(widget.field!.fieldName)))
          .write(CustomFieldsCompanion(
        fieldName: Value(_nameController.text.trim()),
        fieldType: Value(_fieldType),
        isPrivate: const Value(false),
      ));
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final isEditing = widget.field != null;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isEditing ? 'Edit Field' : 'New Custom Field',
              style: TextStyle(
                  color: a11y.primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              onChanged: (_) => setState(() {}),
              style: TextStyle(color: a11y.primaryText),
              decoration: InputDecoration(
                labelText: 'Field Name *',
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
            const SizedBox(height: 16),
            Text('Field Type', style: TextStyle(color: a11y.secondaryText)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['text', 'number', 'date', 'link'].map((type) {
                final isSelected = _fieldType == type;
                return ChoiceChip(
                  label: Text(type),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _fieldType = type),
                  selectedColor: a11y.primaryColor,
                  backgroundColor: a11y.cardBackground2,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : a11y.secondaryText,
                    fontWeight:
                        isSelected ? FontWeight.w700 : FontWeight.w400,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    _nameController.text.trim().isEmpty ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: a11y.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(isEditing ? 'Save Changes' : 'Create Field',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
