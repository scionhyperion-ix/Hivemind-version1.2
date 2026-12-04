import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import '../services/system_status_service.dart';

class SystemStatusCard extends StatefulWidget {
  const SystemStatusCard({super.key});
  @override
  State<SystemStatusCard> createState() => _SystemStatusCardState();
}

class _SystemStatusCardState extends State<SystemStatusCard> {
  late final _system = (db.select(
    db.systemTable,
  )..where((s) => s.systemId.equals(1))).watchSingleOrNull();
  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return StreamBuilder<SystemTableData?>(
      stream: _system,
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return const Text('Unable to load system status.');
        final system = snapshot.data;
        return Card(
          color: a11y.cardBackground,
          margin: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(
              Icons.mode_comment_outlined,
              color: a11y.primaryColor,
            ),
            title: Text(
              'System Status',
              style: TextStyle(
                color: a11y.primaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              system?.status ?? 'No system status set',
              style: TextStyle(color: a11y.secondaryText),
            ),
            trailing: Icon(Icons.edit_outlined, color: a11y.primaryColor),
            onTap: system == null
                ? null
                : () => showDialog<void>(
                    context: context,
                    builder: (_) => _StatusEditor(system: system),
                  ),
          ),
        );
      },
    );
  }
}

class _StatusEditor extends StatefulWidget {
  final SystemTableData system;
  const _StatusEditor({required this.system});
  @override
  State<_StatusEditor> createState() => _StatusEditorState();
}

class _StatusEditorState extends State<_StatusEditor> {
  late final _text = TextEditingController(text: widget.system.status ?? '');
  late final SystemStatusService _service;
  @override
  void initState() {
    super.initState();
    _service = SystemStatusService(db);
  }

  bool _saving = false;
  String? _error;
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save({bool clear = false}) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _service.save(
        systemId: widget.system.systemId,
        expected: widget.system.status,
        value: clear ? '' : _text.text,
      );
      if (mounted) Navigator.pop(context);
    } catch (error) {
      if (mounted)
        setState(() {
          _error = error is FormatException
              ? error.message
              : 'Unable to save the status. Please retry.';
        });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('System Status'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'A status for your whole system, even when nobody is fronting.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _text,
            enabled: !_saving,
            autofocus: true,
            maxLength: 200,
            minLines: 1,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Status',
              hintText: 'For example: Resting',
            ),
          ),
          if (_error != null)
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _saving ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      if (widget.system.status != null)
        TextButton(
          onPressed: _saving ? null : () => _save(clear: true),
          child: const Text('Clear status'),
        ),
      FilledButton(
        onPressed: _saving ? null : _save,
        child: Text(_saving ? 'Saving...' : 'Save'),
      ),
    ],
  );
}
