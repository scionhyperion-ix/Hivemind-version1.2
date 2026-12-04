import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' show Value, OrderingTerm;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';

class TextTemplatesPage extends StatefulWidget {
  const TextTemplatesPage({super.key});

  @override
  State<TextTemplatesPage> createState() => _TextTemplatesPageState();
}

class _TextTemplatesPageState extends State<TextTemplatesPage> {
  List<TextTemplate> _templates = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final templates = await (db.select(
      db.textTemplates,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).get();
    if (!mounted) return;
    setState(() {
      _templates = templates;
      _loading = false;
    });
  }

  Future<void> _openEditor({TextTemplate? existing}) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final contentController = TextEditingController(
      text: existing?.content ?? '',
    );
    final a11y = AccessibilityService.instance;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: a11y.cardBackground,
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
                existing == null ? 'Add Template' : 'Edit Template',
                style: TextStyle(
                  color: a11y.primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                onChanged: (_) => setSheet(() {}),
                style: TextStyle(color: a11y.primaryText),
                decoration: InputDecoration(
                  labelText: 'Template Name *',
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
              TextField(
                controller: contentController,
                onChanged: (_) => setSheet(() {}),
                maxLines: 6,
                style: TextStyle(color: a11y.primaryText),
                decoration: InputDecoration(
                  labelText: 'Content *',
                  hintText: 'The text that gets inserted...',
                  hintStyle: TextStyle(
                    color: a11y.secondaryText.withValues(alpha: 0.6),
                  ),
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
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      (nameController.text.trim().isEmpty ||
                          contentController.text.trim().isEmpty)
                      ? null
                      : () async {
                          final name = nameController.text.trim();
                          final content = contentController.text.trim();
                          if (existing == null) {
                            await db
                                .into(db.textTemplates)
                                .insert(
                                  TextTemplatesCompanion.insert(
                                    name: name,
                                    content: content,
                                  ),
                                );
                          } else {
                            await (db.update(db.textTemplates)..where(
                                  (t) =>
                                      t.templateId.equals(existing.templateId),
                                ))
                                .write(
                                  TextTemplatesCompanion(
                                    name: Value(name),
                                    content: Value(content),
                                  ),
                                );
                          }
                          if (context.mounted) Navigator.pop(context);
                          await _load();
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: a11y.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    existing == null ? 'Add Template' : 'Save Changes',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _delete(TextTemplate template) async {
    final a11y = AccessibilityService.instance;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text(
          'Delete Template',
          style: TextStyle(color: a11y.primaryText),
        ),
        content: Text(
          'Delete "${template.name}"?',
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
        db.textTemplates,
      )..where((t) => t.templateId.equals(template.templateId))).go();
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: a11y.scaffoldBackground,
        elevation: 0,
        title: Text('Templates', style: TextStyle(color: a11y.primaryText)),
        iconTheme: IconThemeData(color: a11y.primaryText),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        backgroundColor: a11y.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _templates.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_outlined,
                      color: a11y.secondaryText,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No templates yet',
                      style: TextStyle(
                        color: a11y.primaryText,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Add reusable snippets of text here, then insert '
                      'them anywhere with the "Use Template" button.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: a11y.secondaryText, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: _templates.length,
              itemBuilder: (context, i) {
                final t = _templates[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: a11y.cardBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    onTap: () => _openEditor(existing: t),
                    title: Text(
                      t.name,
                      style: TextStyle(
                        color: a11y.primaryText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      t.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: a11y.secondaryText),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Color(0xFFFF6B6B),
                      ),
                      onPressed: () => _delete(t),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
