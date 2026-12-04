import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/accessibility_service.dart';

// ─── Center inline syntax ────────────────────────────────────────────────────

class _CenterSyntax extends md.InlineSyntax {
  _CenterSyntax() : super(r'->(.+?)<-');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final el = md.Element('center', [md.Text(match[1]!.trim())]);
    parser.addNode(el);
    return true;
  }
}

class _CenterElementBuilder extends MarkdownElementBuilder {
  final MarkdownStyleSheet styleSheet;
  final md.ExtensionSet extensionSet;

  _CenterElementBuilder({required this.styleSheet, required this.extensionSet});

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    return Align(
      alignment: Alignment.center,
      child: MarkdownBody(
        data: element.textContent,
        styleSheet: styleSheet,
        extensionSet: extensionSet,
        softLineBreak: true,
      ),
    );
  }
}

// ─── Table block syntax ──────────────────────────────────────────────────────

class _TableBlockSyntax extends md.BlockSyntax {
  @override
  RegExp get pattern => RegExp(r'^:::table$');

  @override
  bool canParse(md.BlockParser parser) =>
      parser.current.content.trim() == ':::table';

  @override
  md.Node parse(md.BlockParser parser) {
    parser.advance(); // skip :::table
    final rows = <String>[];
    while (!parser.isDone && parser.current.content.trim() != ':::end') {
      rows.add(parser.current.content);
      parser.advance();
    }
    if (!parser.isDone) parser.advance(); // skip :::end

    final el = md.Element.empty('customTable');
    el.attributes['alignments'] = '';
    el.attributes['rows'] = rows.join('||ROW||');
    return el;
  }

  // ignore: unused_element
  String _parseAlignments(String sepRow) {
    if (sepRow.isEmpty) return '';
    return _splitRow(sepRow)
        .map((cell) {
          final c = cell.trim();
          if (c.startsWith(':') && c.endsWith(':')) return 'center';
          if (c.endsWith(':')) return 'right';
          return 'left';
        })
        .join(',');
  }

  List<String> _splitRow(String row) {
    final trimmed = row.trim();
    if (trimmed.length < 2) return [];
    final inner = trimmed.substring(1, trimmed.length - 1);
    return inner.split('|');
  }
}

class _TableElementBuilder extends MarkdownElementBuilder {
  final AccessibilityService a11y;
  final double baseFontSize;

  _TableElementBuilder(this.a11y, this.baseFontSize);

  @override
  bool isBlockElement() => true;

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final alignments = (element.attributes['alignments'] ?? '').split(',').map((
      a,
    ) {
      if (a == 'center') return TextAlign.center;
      if (a == 'right') return TextAlign.right;
      return TextAlign.left;
    }).toList();

    final rawRows = (element.attributes['rows'] ?? '').split('||ROW||');
    final rows = rawRows.where((r) => r.trim().isNotEmpty).map((row) {
      final trimmed = row.trim();
      final inner = trimmed.length >= 2
          ? trimmed.substring(1, trimmed.length - 1)
          : trimmed;
      return inner.split('|').map((c) => c.trim()).toList();
    }).toList();

    if (rows.isEmpty) return const SizedBox.shrink();

    final colCount = rows.fold<int>(
      0,
      (max, r) => r.length > max ? r.length : max,
    );

    TextAlign alignFor(int col) =>
        col < alignments.length ? alignments[col] : TextAlign.left;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: a11y.dividerColor),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        border: TableBorder.symmetric(
          inside: BorderSide(color: a11y.dividerColor),
        ),
        columnWidths: {
          for (int i = 0; i < colCount; i++) i: const FlexColumnWidth(),
        },
        children: rows.asMap().entries.map((entry) {
          final isEven = entry.key.isEven;
          final cells = entry.value;
          return TableRow(
            decoration: BoxDecoration(
              color: isEven ? a11y.cardBackground2 : a11y.cardBackground3,
            ),
            children: List.generate(colCount, (col) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                child: Text(
                  col < cells.length ? cells[col] : '',
                  style: TextStyle(
                    color: a11y.primaryText,
                    fontSize: baseFontSize,
                  ),
                  textAlign: alignFor(col),
                ),
              );
            }),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Main widget ─────────────────────────────────────────────────────────────

class MdRenderer extends StatelessWidget {
  final String data;

  /// Use smaller font sizes — good for list previews, cards, etc.
  final bool small;

  /// If true, wraps in a card container (used in profile About section).
  final bool inCard;

  /// Override the accent colour (e.g. pass the alter's own colour so headings,
  /// bullets and blockquote borders match that alter instead of the global accent).
  final Color? accentOverride;

  const MdRenderer({
    super.key,
    required this.data,
    this.small = false,
    this.inCard = false,
    this.accentOverride,
  });

  static String _fixDividers(String input) {
    return input.replaceAllMapped(
      RegExp(r'^---\s*$', multiLine: true),
      (_) => '\n---\n',
    );
  }

  static String _fixTables(String input) {
    final lines = input.split('\n');
    final result = <String>[];
    var i = 0;

    while (i < lines.length) {
      if (RegExp(r'^\|.+\|').hasMatch(lines[i])) {
        // Collect all consecutive table lines
        final tableLines = <String>[];
        while (i < lines.length && RegExp(r'^\|.+\|').hasMatch(lines[i])) {
          tableLines.add(lines[i]);
          i++;
        }
        // Filter out separator row
        final filtered = tableLines
            .where((l) => !RegExp(r'^\|[-| :]+\|').hasMatch(l.trim()))
            .toList();
        if (filtered.isNotEmpty) {
          result.add(':::table');
          result.addAll(filtered);
          result.add(':::end');
        }
      } else {
        result.add(lines[i]);
        i++;
      }
    }

    return result.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    final textColour = a11y.primaryText;
    final mutedColour = a11y.secondaryText;
    final accentColour = accentOverride ?? a11y.accentText;
    final codeBackground = a11y.cardBackground2;
    final hrColour = a11y.dividerColor;
    final blockquoteBg = a11y.cardBackground3;
    final blockquoteBorder = accentOverride ?? a11y.primaryColor;

    final baseFontSize = small ? 13.0 : 15.0;

    final styleSheet = MarkdownStyleSheet(
      p: TextStyle(color: textColour, fontSize: baseFontSize, height: 1.6),
      strong: TextStyle(
        color: textColour,
        fontSize: baseFontSize,
        fontWeight: FontWeight.w800,
      ),
      em: TextStyle(
        color: textColour,
        fontSize: baseFontSize,
        fontStyle: FontStyle.italic,
      ),
      h1: TextStyle(
        color: accentColour,
        fontSize: baseFontSize + 8,
        fontWeight: FontWeight.w800,
        height: 1.4,
      ),
      h2: TextStyle(
        color: accentColour,
        fontSize: baseFontSize + 5,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ),
      h3: TextStyle(
        color: accentColour,
        fontSize: baseFontSize + 2,
        fontWeight: FontWeight.w700,
        height: 1.4,
      ),
      h4: TextStyle(
        color: mutedColour,
        fontSize: baseFontSize + 1,
        fontWeight: FontWeight.w700,
      ),
      code: TextStyle(
        color: accentColour,
        fontSize: baseFontSize - 1,
        fontFamily: 'monospace',
        backgroundColor: codeBackground,
      ),
      codeblockDecoration: BoxDecoration(
        color: codeBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      codeblockPadding: const EdgeInsets.all(12),
      blockquote: TextStyle(
        color: mutedColour,
        fontSize: baseFontSize,
        fontStyle: FontStyle.italic,
        height: 1.6,
      ),
      blockquoteDecoration: BoxDecoration(
        color: blockquoteBg,
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: blockquoteBorder, width: 3)),
      ),
      blockquotePadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      listBullet: TextStyle(color: accentColour, fontSize: baseFontSize),
      listIndent: 20,
      a: const TextStyle(
        color: Color(0xFF3498DB),
        decoration: TextDecoration.underline,
        decorationColor: Color(0xFF3498DB),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: hrColour, width: 1)),
      ),
      pPadding: const EdgeInsets.only(bottom: 4),
      h1Padding: const EdgeInsets.only(bottom: 8, top: 4),
      h2Padding: const EdgeInsets.only(bottom: 6, top: 4),
      h3Padding: const EdgeInsets.only(bottom: 4, top: 4),
    );

    // Build the extension set separately so it can be shared with _CenterElementBuilder
    final extensionSet = md.ExtensionSet(
      [
        _TableBlockSyntax(),
        ...md.ExtensionSet.gitHubFlavored.blockSyntaxes
            .where((s) => s.runtimeType.toString() != 'TableSyntax')
            .toList(),
      ],
      [
        md.EmojiSyntax(),
        _CenterSyntax(),
        ...md.ExtensionSet.gitHubFlavored.inlineSyntaxes,
      ],
    );

    final centerBuilder = _CenterElementBuilder(
      styleSheet: styleSheet,
      extensionSet: extensionSet,
    );
    final tableBuilder = _TableElementBuilder(a11y, baseFontSize);

    final content = SizedBox(
      width: double.infinity,
      child: MarkdownBody(
        data: _fixTables(_fixDividers(data)),
        styleSheet: styleSheet,
        extensionSet: extensionSet,
        shrinkWrap: false,
        builders: {'center': centerBuilder, 'customTable': tableBuilder},
        sizedImageBuilder: (config) {
          final uri = config.uri;
          final cleanSrc = uri
              .replace(fragment: '')
              .toString()
              .replaceAll(RegExp(r'\?$'), '');
          final width =
              config.width ??
              (uri.fragment.isNotEmpty
                  ? double.tryParse(
                      RegExp(
                            r'^(\d+)x\d+$',
                          ).firstMatch(uri.fragment)?.group(1) ??
                          '',
                    )
                  : null);
          final height =
              config.height ??
              (uri.fragment.isNotEmpty
                  ? double.tryParse(
                      RegExp(
                            r'^\d+x(\d+)$',
                          ).firstMatch(uri.fragment)?.group(1) ??
                          '',
                    )
                  : null);
          return _buildImage(cleanSrc, width, height, a11y);
        },
        onTapLink: (text, href, title) async {
          if (href == null) return;
          final url = Uri.tryParse(href);
          if (url == null) return;
          if (await canLaunchUrl(url)) {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          }
        },
        softLineBreak: true,
      ),
    );

    if (!inCard) {
      return SizedBox(width: double.infinity, child: content);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: content,
    );
  }

  Widget _buildImage(
    String cleanSrc,
    double? width,
    double? height,
    AccessibilityService a11y,
  ) {
    Widget image;

    if (cleanSrc.startsWith('http://') || cleanSrc.startsWith('https://')) {
      image = Image.network(
        cleanSrc,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _brokenImage(null, a11y),
      );
    } else {
      final file = File(cleanSrc);
      if (file.existsSync()) {
        image = Image.file(
          file,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _brokenImage(null, a11y),
        );
      } else {
        image = _brokenImage(null, a11y);
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ClipRRect(borderRadius: BorderRadius.circular(8), child: image),
    );
  }

  Widget _brokenImage(String? alt, AccessibilityService a11y) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: a11y.cardBackground2,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.broken_image_outlined, color: a11y.secondaryText, size: 16),
        if (alt != null && alt.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text(alt, style: TextStyle(color: a11y.secondaryText, fontSize: 12)),
        ],
      ],
    ),
  );
}
