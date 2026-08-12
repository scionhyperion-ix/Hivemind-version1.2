import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/accessibility_service.dart';
import '../services/backup_service.dart';

class BackupRestoreTile extends StatefulWidget {
  const BackupRestoreTile({super.key});

  @override
  State<BackupRestoreTile> createState() => _BackupRestoreTileState();
}

class _BackupRestoreTileState extends State<BackupRestoreTile> {
  bool _isWorking = false;

  Future<void> _export() async {
    setState(() => _isWorking = true);
    final result = await BackupService.instance.exportBackup();
    if (!mounted) return;
    setState(() => _isWorking = false);
    _showResult(result);
  }

  Future<void> _import() async {
    final a11y = context.read<AccessibilityService>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text('Import Backup',
            style: TextStyle(color: a11y.primaryText)),
        content: Text(
          'This will merge the backup into your current data. '
          'Existing members, tags, and entries will not be overwritten — '
          'only new items will be added.\n\n'
          '⚠️ Journal entries imported from another device may be '
          'unreadable if the encryption key is different.',
          style: TextStyle(color: a11y.secondaryText, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel',
                style: TextStyle(color: a11y.secondaryText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child:
                Text('Continue', style: TextStyle(color: a11y.primaryColor)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _isWorking = true);
    final result = await BackupService.instance.importBackup();
    if (!mounted) return;
    setState(() => _isWorking = false);
    _showResult(result);
  }

  Future<void> _sync() async {
    setState(() => _isWorking = true);
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() => _isWorking = false);
    _showResult(BackupResult(
      success: false,
      message: 'Sync isn\'t available yet — coming soon!',
    ));
  }

  Future<void> _wipe() async {
    final a11y = context.read<AccessibilityService>();

    final first = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title:
            Text('Wipe All Data?', style: TextStyle(color: a11y.primaryText)),
        content: Text(
          'This will permanently delete every member, journal entry, front record, tag, and system profile. There is no undo.',
          style: TextStyle(color: a11y.secondaryText, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel',
                style: TextStyle(color: a11y.secondaryText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue',
                style: TextStyle(color: Color(0xFFFF6B6B))),
          ),
        ],
      ),
    );
    if (first != true) return;
    if (!mounted) return;

    final controller = TextEditingController();
    final second = await showDialog<bool>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialog) => AlertDialog(
          backgroundColor: a11y.cardBackground,
          title: Text('Are you absolutely sure?',
              style: TextStyle(color: a11y.primaryText)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Type DELETE to confirm.',
                  style: TextStyle(color: a11y.secondaryText, height: 1.5)),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                onChanged: (_) => setDialog(() {}),
                style: TextStyle(color: a11y.primaryText),
                decoration: InputDecoration(
                  hintText: 'DELETE',
                  hintStyle: TextStyle(color: a11y.secondaryText),
                  filled: true,
                  fillColor: a11y.cardBackground2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: Color(0xFFFF6B6B)),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel',
                  style: TextStyle(color: a11y.secondaryText)),
            ),
            TextButton(
              onPressed: controller.text == 'DELETE'
                  ? () => Navigator.pop(context, true)
                  : null,
              child: const Text('Wipe Everything',
                  style: TextStyle(color: Color(0xFFFF6B6B))),
            ),
          ],
        ),
      ),
    );
    if (second != true) return;

    setState(() => _isWorking = true);
    final result = await BackupService.instance.wipeAllData();
    if (!mounted) return;
    setState(() => _isWorking = false);
    _showResult(result);
  }

  void _showResult(BackupResult result) {
    final a11y = context.read<AccessibilityService>();
    if (result.hasJournalWarning) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: a11y.cardBackground,
          title: Text('Import Complete',
              style: TextStyle(color: a11y.primaryText)),
          content: Text(result.message,
              style: TextStyle(color: a11y.secondaryText, height: 1.5)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child:
                  Text('OK', style: TextStyle(color: a11y.primaryColor)),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: result.success
              ? const Color(0xFF2ECC71)
              : const Color(0xFFFF6B6B),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Column(
      children: [
        ListTile(
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: a11y.primaryColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.upload_outlined,
                color: a11y.primaryColor, size: 18),
          ),
          title: Text('Export Backup',
              style: TextStyle(
                  color: a11y.primaryText, fontWeight: FontWeight.w500)),
          subtitle: Text('Save a full backup of all your data',
              style: TextStyle(color: a11y.secondaryText, fontSize: 12)),
          trailing: _isWorking
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: a11y.primaryColor, strokeWidth: 2),
                )
              : Icon(Icons.chevron_right, color: a11y.secondaryText),
          onTap: _isWorking ? null : _export,
        ),
        Divider(color: a11y.dividerColor, height: 1, indent: 16),
        ListTile(
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFFFAA26).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.download_outlined,
                color: Color(0xFFFFAA26), size: 18),
          ),
          title: Text('Import Backup',
              style: TextStyle(
                  color: a11y.primaryText, fontWeight: FontWeight.w500)),
          subtitle: Text('Restore from a backup file',
              style: TextStyle(color: a11y.secondaryText, fontSize: 12)),
          trailing: _isWorking
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Color(0xFFFFAA26), strokeWidth: 2),
                )
              : Icon(Icons.chevron_right, color: a11y.secondaryText),
          onTap: _isWorking ? null : _import,
        ),
        Divider(color: a11y.dividerColor, height: 1, indent: 16),
        ListTile(
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFF4FC3F7).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.sync_outlined,
                color: Color(0xFF4FC3F7), size: 18),
          ),
          title: Text('Sync',
              style: TextStyle(
                  color: a11y.primaryText, fontWeight: FontWeight.w500)),
          subtitle: Text('Keep your data in sync across devices',
              style: TextStyle(color: a11y.secondaryText, fontSize: 12)),
          trailing: _isWorking
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Color(0xFF4FC3F7), strokeWidth: 2),
                )
              : Icon(Icons.chevron_right, color: a11y.secondaryText),
          onTap: _isWorking ? null : _sync,
        ),
        Divider(color: a11y.dividerColor, height: 1, indent: 16),
        ListTile(
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFFF6B6B).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.delete_forever_outlined,
                color: Color(0xFFFF6B6B), size: 18),
          ),
          title: const Text('Wipe All Data',
              style: TextStyle(
                  color: Color(0xFFFF6B6B), fontWeight: FontWeight.w500)),
          subtitle: Text('Permanently delete everything',
              style: TextStyle(color: a11y.secondaryText, fontSize: 12)),
          trailing: _isWorking
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Color(0xFFFF6B6B), strokeWidth: 2),
                )
              : const Icon(Icons.chevron_right, color: Color(0xFFFF6B6B)),
          onTap: _isWorking ? null : _wipe,
        ),
      ],
    );
  }
}