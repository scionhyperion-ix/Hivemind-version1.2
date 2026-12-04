import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import '../services/scheduled_backup_service.dart';

class ScheduledBackupsPage extends StatefulWidget {
  const ScheduledBackupsPage({super.key});
  @override
  State<ScheduledBackupsPage> createState() => _ScheduledBackupsPageState();
}

class _ScheduledBackupsPageState extends State<ScheduledBackupsPage> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  int _days = 1;
  bool _enabled = false;
  bool _busy = false;
  String? _message;
  List<File> _files = [];
  String? _last;
  @override
  void initState() {
    super.initState();
    _run(() async {});
  }

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final files = await ScheduledBackupService.files();
    if (!mounted) return;
    setState(() {
      _enabled = prefs.containsKey('scheduled_backup_days');
      _days = prefs.getInt('scheduled_backup_days') ?? 1;
      _files = files;
      _message = prefs.getString('scheduled_backup_error');
      final last = prefs.getInt('scheduled_backup_last');
      _last = last == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(
              last,
            ).toLocal().toString().split('.').first;
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      await _load();
    } catch (error) {
      if (mounted)
        setState(
          () => _message = error is FormatException
              ? error.message
              : 'The operation could not finish. Please retry.',
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Scheduled backups')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Android can save an encrypted backup daily or weekly, even when HiveMind is closed. Timing depends on Android. The latest seven copies are kept on this device. Export copies elsewhere to protect against device loss or uninstalling the app.',
        ),
        const SizedBox(height: 12),
        Text(_enabled ? 'Schedule enabled' : 'Schedule disabled'),
        Text(
          _last == null
              ? 'No scheduled backup completed yet.'
              : 'Last successful backup: $_last',
        ),
        if (_message != null)
          Text(
            _message!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        if (!ScheduledBackupService.supported)
          const Text('Background scheduling is available on Android only.'),
        DropdownButton<int>(
          value: _days,
          items: const [
            DropdownMenuItem(value: 1, child: Text('Daily')),
            DropdownMenuItem(value: 7, child: Text('Weekly')),
          ],
          onChanged: _busy ? null : (value) => setState(() => _days = value!),
        ),
        const Text(
          'Choose a backup password and keep it separately. HiveMind stores it in secure device storage to encrypt automatic backups.',
        ),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Backup password (12+ characters)',
          ),
        ),
        TextField(
          controller: _confirm,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Confirm password'),
        ),
        FilledButton(
          onPressed: _busy || !ScheduledBackupService.supported
              ? null
              : () => _run(() async {
                  if (_password.text != _confirm.text)
                    throw const FormatException('Passwords do not match.');
                  await ScheduledBackupService.configure(_days, _password.text);
                  _password.clear();
                  _confirm.clear();
                }),
          child: const Text('Save schedule'),
        ),
        if (_enabled) ...[
          OutlinedButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                    if (!await ScheduledBackupService.runDue(force: true))
                      throw const FormatException(
                        'Backup failed. Check storage and try again.',
                      );
                  }),
            child: const Text('Back up now'),
          ),
          TextButton(
            onPressed: _busy
                ? null
                : () => _run(ScheduledBackupService.disable),
            child: const Text('Disable schedule'),
          ),
        ],
        if (_busy) const LinearProgressIndicator(),
        const SizedBox(height: 16),
        for (final file in _files)
          ListTile(
            title: Text(p.basename(file.path)),
            trailing: const Icon(Icons.save_alt),
            onTap: _busy
                ? null
                : () => _run(() async {
                    final bytes = await file.readAsBytes();
                    final destination = await FilePicker.platform.saveFile(
                      dialogTitle: 'Export encrypted backup',
                      fileName: p.basename(file.path),
                      type: FileType.custom,
                      allowedExtensions: ['hivemind'],
                      bytes: bytes,
                    );
                    if (destination != null &&
                        !Platform.isAndroid &&
                        !Platform.isIOS) {
                      await File(destination).writeAsBytes(bytes, flush: true);
                    }
                  }),
          ),
      ],
    ),
  );
}
