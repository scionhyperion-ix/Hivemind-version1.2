import 'package:flutter/material.dart';
import '../services/accessibility_service.dart';
import '../services/page_names_service.dart';

class PageNamesDialog extends StatefulWidget {
  const PageNamesDialog({super.key});

  @override
  State<PageNamesDialog> createState() => _PageNamesDialogState();
}

class _PageNamesDialogState extends State<PageNamesDialog> {
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    final svc = PageNamesService.instance;
    _controllers = List.generate(
      PageNamesService.pages.length,
      (i) => TextEditingController(text: svc.labelAt(i)),
    );
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final svc = PageNamesService.instance;
    for (int i = 0; i < _controllers.length; i++) {
      final text = _controllers[i].text.trim();
      if (text.isNotEmpty) await svc.setLabel(i, text);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _resetAll() async {
    await PageNamesService.instance.resetAll();
    final svc = PageNamesService.instance;
    for (int i = 0; i < _controllers.length; i++) {
      _controllers[i].text = svc.labelAt(i);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityService.instance;

    return AlertDialog(
      title: const Text('Customise Page Names'),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.of(context).size.height * 0.45,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rename each page to terminology that suits your system.',
              style: TextStyle(color: a11y.secondaryText, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: PageNamesService.pages.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final page = PageNamesService.pages[i];
                  return Row(
                    children: [
                      // Default label as a fixed-width reference
                      SizedBox(
                        width: 88,
                        child: Text(
                          page.defaultLabel,
                          style: TextStyle(
                            color: a11y.secondaryText,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _controllers[i],
                          style: TextStyle(
                            color: a11y.primaryText,
                            fontSize: 14,
                          ),
                          decoration: InputDecoration(
                            hintText: page.defaultLabel,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                          textCapitalization: TextCapitalization.words,
                          maxLength: 24,
                          // Hide the built-in character counter
                          buildCounter:
                              (
                                _, {
                                required currentLength,
                                required isFocused,
                                maxLength,
                              }) => null,
                        ),
                      ),
                      // Per-row reset button
                      IconButton(
                        icon: Icon(
                          Icons.restart_alt,
                          size: 18,
                          color: a11y.secondaryText,
                        ),
                        tooltip: 'Reset to "${page.defaultLabel}"',
                        onPressed: () => setState(
                          () => _controllers[i].text = page.defaultLabel,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _resetAll,
          child: Text('Reset all', style: TextStyle(color: a11y.secondaryText)),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: a11y.secondaryText)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: a11y.primaryColor),
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
