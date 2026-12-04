import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';

void insertTextAtCursor(TextEditingController controller, String text) {
  final oldText = controller.text;
  final selection = controller.selection;

  if (!selection.isValid || selection.start < 0 || selection.end < 0) {
    final needsNewline = oldText.isNotEmpty && !oldText.endsWith('\n');
    final insertion = needsNewline ? '\n$text' : text;
    final newText = oldText + insertion;
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
    return;
  }

  final start = selection.start;
  final end = selection.end;
  final newText = oldText.replaceRange(start, end, text);
  controller.value = TextEditingValue(
    text: newText,
    selection: TextSelection.collapsed(offset: start + text.length),
  );
}

Future<bool> useTextTemplate(
  BuildContext context,
  TextEditingController controller,
) async {
  final templates = await (db.select(
    db.textTemplates,
  )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();

  if (!context.mounted) return false;

  if (templates.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'No templates yet — add one in Settings → Templates.',
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    return false;
  }

  final picked = await showModalBottomSheet<TextTemplate>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AccessibilityService.instance.cardBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _TextTemplatePickerSheet(templates: templates),
  );

  if (picked == null) return false;
  insertTextAtCursor(controller, picked.content);
  return true;
}

class UseTemplateButton extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback? onInserted;
  final Color? colour;

  const UseTemplateButton({
    super.key,
    required this.controller,
    this.onInserted,
    this.colour,
  });

  @override
  Widget build(BuildContext context) {
    final tint = colour ?? AccessibilityService.instance.primaryColor;
    return TextButton.icon(
      onPressed: () async {
        final inserted = await useTextTemplate(context, controller);
        if (inserted) onInserted?.call();
      },
      icon: Icon(Icons.auto_awesome, color: tint, size: 14),
      label: Text(
        'Use Template',
        style: TextStyle(
          color: tint,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: tint.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class _TextTemplatePickerSheet extends StatefulWidget {
  final List<TextTemplate> templates;
  const _TextTemplatePickerSheet({required this.templates});

  @override
  State<_TextTemplatePickerSheet> createState() =>
      _TextTemplatePickerSheetState();
}

class _TextTemplatePickerSheetState extends State<_TextTemplatePickerSheet> {
  String _filter = '';

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;
    final filtered = widget.templates
        .where(
          (t) =>
              t.name.toLowerCase().contains(_filter.toLowerCase()) ||
              t.content.toLowerCase().contains(_filter.toLowerCase()),
        )
        .toList();

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: a11y.secondaryText.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Use a Template',
            style: TextStyle(
              color: a11y.primaryText,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            onChanged: (v) => setState(() => _filter = v),
            style: TextStyle(color: a11y.primaryText),
            decoration: InputDecoration(
              hintText: 'Search templates...',
              hintStyle: TextStyle(
                color: a11y.secondaryText.withValues(alpha: 0.6),
              ),
              prefixIcon: Icon(Icons.search, color: a11y.secondaryText),
              filled: true,
              fillColor: a11y.cardBackground2,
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
                return GestureDetector(
                  onTap: () => Navigator.pop(context, t),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: a11y.cardBackground2,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.name,
                          style: TextStyle(
                            color: a11y.primaryText,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t.content,
                          style: TextStyle(
                            color: a11y.secondaryText,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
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
