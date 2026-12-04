import 'package:flutter/material.dart';
import '../services/accessibility_service.dart';
import '../services/image_service.dart';
import 'local_image_picker_sheet.dart';

enum _ImageSource { newPhoto, existing }

class MdToolbar extends StatelessWidget {
  final TextEditingController controller;
  final AccessibilityService a11y;

  final bool enableImages;

  const MdToolbar({
    super.key,
    required this.controller,
    required this.a11y,
    this.enableImages = true,
  });

  void _wrap(String before, String after, {String placeholder = 'text'}) {
    final sel = controller.selection;
    final text = controller.text;
    if (!sel.isValid) {
      _insertAtCursor('$before$placeholder$after');
      return;
    }
    final selected = sel.textInside(text);
    final replacement = selected.isEmpty
        ? '$before$placeholder$after'
        : '$before$selected$after';
    final newText = text.replaceRange(sel.start, sel.end, replacement);
    final cursorPos = selected.isEmpty
        ? sel.start + before.length
        : sel.start + replacement.length;
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: cursorPos),
    );
  }

  void _insertAtLineStart(String prefix) {
    final sel = controller.selection;
    final text = controller.text;
    final pos = sel.isValid ? sel.start : text.length;
    int lineStart = pos;
    while (lineStart > 0 && text[lineStart - 1] != '\n') lineStart--;
    final line = text.substring(lineStart, pos);
    if (line.startsWith(prefix)) {
      final newText = text.replaceRange(
        lineStart,
        lineStart + prefix.length,
        '',
      );
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: pos - prefix.length),
      );
    } else {
      final newText = text.replaceRange(lineStart, lineStart, prefix);
      controller.value = TextEditingValue(
        text: newText,
        selection: TextSelection.collapsed(offset: pos + prefix.length),
      );
    }
  }

  void _insertAtCursor(String snippet) {
    final sel = controller.selection;
    final text = controller.text;
    final pos = sel.isValid ? sel.start : text.length;
    final newText = text.replaceRange(
      pos,
      sel.isValid ? sel.end : pos,
      snippet,
    );
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: pos + snippet.length),
    );
  }

  void _insertLink() {
    final sel = controller.selection;
    final text = controller.text;
    final selected = sel.isValid ? sel.textInside(text) : '';
    final snippet = selected.isEmpty ? '[link text](url)' : '[$selected](url)';
    final newText = text.replaceRange(
      sel.isValid ? sel.start : text.length,
      sel.isValid ? sel.end : text.length,
      snippet,
    );
    final urlStart =
        (sel.isValid ? sel.start : text.length) + snippet.indexOf('url');
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection(
        baseOffset: urlStart,
        extentOffset: urlStart + 3,
      ),
    );
  }

  Future<void> _insertImage(BuildContext context) async {
    final source = await showModalBottomSheet<_ImageSource>(
      context: context,
      backgroundColor: a11y.cardBackground2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                Icons.add_a_photo_outlined,
                color: a11y.primaryColor,
              ),
              title: Text(
                'New photo',
                style: TextStyle(color: a11y.primaryText),
              ),
              subtitle: Text(
                'Saved on your device',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
              onTap: () => Navigator.pop(sheetContext, _ImageSource.newPhoto),
            ),
            ListTile(
              leading: Icon(
                Icons.photo_library_outlined,
                color: a11y.primaryColor,
              ),
              title: Text(
                'Choose from local images',
                style: TextStyle(color: a11y.primaryText),
              ),
              subtitle: Text(
                'Reuse an image already saved — no new slot used',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
              onTap: () => Navigator.pop(sheetContext, _ImageSource.existing),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    if (source == _ImageSource.existing) {
      if (!context.mounted) return;
      final path = await showLocalImagePickerSheet(context, a11y);
      if (path != null) _insertAtCursor('\n![]($path)\n');
      return;
    }

    final result = await ImageService.instance.pickAndSaveMarkdownImage();
    if (result.isCancelled) return;

    if (result.error != null) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(result.error!)));
      }
      return;
    }

    _insertAtCursor('\n![](${result.path})\n');
  }

  @override
  Widget build(BuildContext context) {
    final colour = a11y.primaryColor;

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: a11y.cardBackground2,
        border: Border(
          top: BorderSide(color: a11y.dividerColor, width: 0.5),
          bottom: BorderSide(color: a11y.dividerColor, width: 0.5),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        children: [
          _Btn(
            icon: Icons.format_bold,
            tooltip: 'Bold',
            colour: colour,
            a11y: a11y,
            onTap: () => _wrap('**', '**', placeholder: 'bold'),
          ),
          _Btn(
            icon: Icons.format_italic,
            tooltip: 'Italic',
            colour: colour,
            a11y: a11y,
            onTap: () => _wrap('*', '*', placeholder: 'italic'),
          ),
          _Btn(
            icon: Icons.format_strikethrough,
            tooltip: 'Strikethrough',
            colour: colour,
            a11y: a11y,
            onTap: () => _wrap('~~', '~~', placeholder: 'text'),
          ),
          _Divider(a11y: a11y),
          _Btn(
            icon: Icons.title,
            tooltip: 'Heading',
            colour: colour,
            a11y: a11y,
            onTap: () => _insertAtLineStart('## '),
          ),
          _Btn(
            icon: Icons.format_quote,
            tooltip: 'Blockquote',
            colour: colour,
            a11y: a11y,
            onTap: () => _insertAtLineStart('> '),
          ),
          _Divider(a11y: a11y),
          _Btn(
            icon: Icons.format_list_bulleted,
            tooltip: 'Bullet list',
            colour: colour,
            a11y: a11y,
            onTap: () => _insertAtLineStart('- '),
          ),
          _Btn(
            icon: Icons.format_list_numbered,
            tooltip: 'Numbered list',
            colour: colour,
            a11y: a11y,
            onTap: () => _insertAtLineStart('1. '),
          ),
          _Btn(
            icon: Icons.checklist,
            tooltip: 'Task list item',
            colour: colour,
            a11y: a11y,
            onTap: () => _insertAtLineStart('- [ ] '),
          ),
          _Divider(a11y: a11y),
          _Btn(
            icon: Icons.link,
            tooltip: 'Link',
            colour: colour,
            a11y: a11y,
            onTap: _insertLink,
          ),
          if (enableImages)
            _Btn(
              icon: Icons.image_outlined,
              tooltip: 'Insert image (saved on your device)',
              colour: colour,
              a11y: a11y,
              onTap: () => _insertImage(context),
            ),
          _Btn(
            icon: Icons.code,
            tooltip: 'Inline code',
            colour: colour,
            a11y: a11y,
            onTap: () => _wrap('`', '`', placeholder: 'code'),
          ),
          _Btn(
            icon: Icons.horizontal_rule,
            tooltip: 'Divider',
            colour: colour,
            a11y: a11y,
            onTap: () => _insertAtCursor('\n---\n'),
          ),
          _Btn(
            icon: Icons.format_align_center,
            tooltip: 'Center align (->text<-)',
            colour: colour,
            a11y: a11y,
            onTap: () => _wrap('->', '<-', placeholder: 'centered text'),
          ),
          _Btn(
            icon: Icons.format_align_right,
            tooltip: 'Right align (->text->)',
            colour: colour,
            a11y: a11y,
            onTap: () => _wrap('->', '->', placeholder: 'right text'),
          ),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color colour;
  final AccessibilityService a11y;
  final VoidCallback onTap;

  const _Btn({
    required this.icon,
    required this.tooltip,
    required this.colour,
    required this.a11y,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
          child: Icon(icon, size: 18, color: a11y.secondaryText),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final AccessibilityService a11y;
  const _Divider({required this.a11y});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      color: a11y.dividerColor,
    );
  }
}
