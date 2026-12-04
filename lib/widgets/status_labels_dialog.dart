import 'package:flutter/material.dart';
import '../services/status_labels.dart';

class StatusLabelsDialog extends StatefulWidget {
  final String initial;
  final List<String> suggestions;
  final String memberName;
  const StatusLabelsDialog({
    super.key,
    required this.initial,
    required this.suggestions,
    required this.memberName,
  });
  @override
  State<StatusLabelsDialog> createState() => _StatusLabelsDialogState();
}

class _StatusLabelsDialogState extends State<StatusLabelsDialog> {
  late final _text = TextEditingController(text: widget.initial);
  String? _error;
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Statuses for ${widget.memberName}'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _text,
            maxLines: 3,
            minLines: 1,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Status labels',
              helperMaxLines: 4,
              helperText:
                  'Separate labels with semicolons. Leave blank to clear.',
              errorText: _error,
            ),
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final label in widget.suggestions)
                FilterChip(
                  label: Text(label),
                  selected: StatusLabels.parse(
                    _text.text,
                  ).any((value) => value.toLowerCase() == label.toLowerCase()),
                  onSelected: (_) => setState(
                    () => _text.text = StatusLabels.toggle(_text.text, label),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          try {
            Navigator.pop(context, StatusLabels.normalize(_text.text) ?? '');
          } on FormatException catch (error) {
            setState(() => _error = error.message);
          }
        },
        child: const Text('Save'),
      ),
    ],
  );
}
