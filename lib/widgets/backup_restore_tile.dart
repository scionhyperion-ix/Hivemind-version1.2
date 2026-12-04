import 'package:flutter/material.dart';
import '../services/backup_service.dart';
import '../services/pin_service.dart';
import '../views/pin_lock_screen.dart';

class BackupRestoreTile extends StatefulWidget {
  const BackupRestoreTile({super.key});
  @override
  State<BackupRestoreTile> createState() => _BackupRestoreTileState();
}

class _BackupRestoreTileState extends State<BackupRestoreTile> {
  bool _working = false;

  Future<bool> _authenticate() async {
    if (!await PinService.instance.isLockEnabled()) return true;
    if (!mounted) return false;
    return await requestCurrentPin(context) != null;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_working) return;
    setState(() => _working = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        _showResult(
          BackupResult(
            success: false,
            message: error is FormatException
                ? error.message
                : 'Unable to complete the operation. Please try again.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<String?> _password({required bool creating}) => showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _BackupPasswordDialog(creating: creating),
  );

  Future<void> _export() => _run(() async {
    if (!await _authenticate() || !mounted) return;
    final password = await _password(creating: true);
    if (password == null || !mounted) return;
    final result = await BackupService.instance.exportBackup(password);
    if (mounted) _showResult(result);
  });

  Future<void> _import() => _run(() async {
    if (!await _authenticate() || !mounted) return;
    final bytes = await BackupService.instance.pickBackup();
    if (bytes == null || !mounted) return;
    final legacy = BackupService.instance.isLegacy(bytes);
    final password = await _password(creating: legacy);
    if (password == null || !mounted) return;
    final payload = await BackupService.instance.prepareImport(bytes, password);
    if (!mounted) return;
    final tables = payload['tables'] as Map;
    final summary = {
      'Members': (tables['alters'] as List).length,
      'Subsystems': (tables['subsystems'] as List).length,
      'Journal entries': (tables['journal_entries'] as List).length,
      'Chat rooms': (tables['chat_rooms'] as List).length,
      'Chat messages': (tables['chat_messages'] as List).length,
      'Front records': (tables['front_entries'] as List).length,
      'Relationship groups': (tables['relationship_groups'] as List).length,
      'Templates':
          (tables['alter_templates'] as List).length +
          (tables['text_templates'] as List).length,
      'Local images': (payload['assets'] as Map).length,
    }.entries.map((e) => '${e.key}: ${e.value}').join('\n');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Review backup restore'),
        content: SingleChildScrollView(
          child: Text(
            '$summary\n\n'
            'Restoring replaces ALL current local data with this backup. It does not merge records. '
            'Your app PIN stays unchanged.\n\n'
            'Before replacement, an encrypted safety copy of your current data will be saved inside the app. '
            'It uses the password you just entered. If current data is damaged, the copy is a recovery archive for manual recovery, not a backup you can restore here. Missing images cannot be recovered.\n\n'
            '${legacy ? 'This is an older, incomplete backup. It does not contain chats, relationships, templates, or app preferences. Only the data listed above can be recovered.\n\n' : ''}'
            'Keep the app open until the restore finishes.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Replace local data'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final result = await BackupService.instance.importBackup(payload, password);
    if (mounted) _showResult(result);
  });

  Future<void> _wipe() => _run(() async {
    if (!await _authenticate() || !mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _WipeDialog(),
    );
    if (confirmed != true || !mounted) return;
    final result = await BackupService.instance.wipeAllData();
    if (mounted) _showResult(result);
  });

  void _showResult(BackupResult result) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(result.success ? 'Complete' : 'Not completed'),
        content: SingleChildScrollView(child: SelectableText(result.message)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      if (_working) const LinearProgressIndicator(),
      ListTile(
        leading: const Icon(Icons.upload_outlined),
        title: const Text('Export encrypted backup'),
        subtitle: const Text(
          'All records, preferences, and local images. A separate password is required.',
        ),
        onTap: _working ? null : _export,
      ),
      const Divider(height: 1),
      ListTile(
        leading: const Icon(Icons.download_outlined),
        title: const Text('Restore backup'),
        subtitle: const Text(
          'Review and replace local data. A safety copy is saved first.',
        ),
        onTap: _working ? null : _import,
      ),
      const Divider(height: 1),
      const ListTile(
        leading: Icon(Icons.sync_outlined),
        title: Text('Sync'),
        subtitle: Text('Not available yet'),
        enabled: false,
      ),
      const Divider(height: 1),
      ListTile(
        leading: Icon(
          Icons.delete_forever_outlined,
          color: Theme.of(context).colorScheme.error,
        ),
        title: const Text('Wipe local app data'),
        subtitle: const Text(
          'Includes chats, images, settings, PIN, and internal safety copies.',
        ),
        onTap: _working ? null : _wipe,
      ),
    ],
  );
}

class _BackupPasswordDialog extends StatefulWidget {
  final bool creating;
  const _BackupPasswordDialog({required this.creating});
  @override
  State<_BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<_BackupPasswordDialog> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _visible = false;
  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) Navigator.pop(context, _password.text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.creating ? 'Choose a backup password' : 'Enter backup password',
    ),
    content: SingleChildScrollView(
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.creating
                  ? 'Use at least 12 characters. Keep this password separately. It cannot be recovered if forgotten.'
                  : 'This is the password used when the backup was created. It also protects the safety copy saved before restoring.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              obscureText: !_visible,
              autocorrect: false,
              enableSuggestions: false,
              maxLength: 1024,
              decoration: InputDecoration(
                labelText: 'Backup password',
                counterText: '',
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _visible = !_visible),
                  tooltip: _visible ? 'Hide password' : 'Show password',
                  icon: Icon(
                    _visible ? Icons.visibility_off : Icons.visibility,
                  ),
                ),
              ),
              validator: (value) => value == null || value.length < 12
                  ? 'Use at least 12 characters.'
                  : null,
              onFieldSubmitted: (_) {
                if (!widget.creating) _submit();
              },
            ),
            if (widget.creating) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _confirmation,
                obscureText: !_visible,
                autocorrect: false,
                enableSuggestions: false,
                maxLength: 1024,
                decoration: const InputDecoration(
                  labelText: 'Confirm password',
                  counterText: '',
                ),
                validator: (value) =>
                    value != _password.text ? 'Passwords do not match.' : null,
                onFieldSubmitted: (_) => _submit(),
              ),
            ],
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _submit, child: const Text('Continue')),
    ],
  );
}

class _WipeDialog extends StatefulWidget {
  const _WipeDialog();
  @override
  State<_WipeDialog> createState() => _WipeDialogState();
}

class _WipeDialogState extends State<_WipeDialog> {
  final _confirmation = TextEditingController();
  @override
  void dispose() {
    _confirmation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Delete local app data?'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'This permanently deletes every local record, chat, journal, app image, setting, PIN, and internal safety copy. '
            'Exported backups and unreferenced legacy images in shared Documents folders remain. '
            'There is no undo.\n\nType DELETE to confirm.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirmation,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'DELETE'),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: _confirmation.text == 'DELETE'
            ? () => Navigator.pop(context, true)
            : null,
        child: const Text('Delete local data'),
      ),
    ],
  );
}
