import 'scheduled_backups_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/accessibility_service.dart';
import '../widgets/backup_restore_tile.dart';

class BackupRestorePage extends StatelessWidget {
  const BackupRestorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(title: const Text('Backup & Restore')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Scheduled backups'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ScheduledBackupsPage()),
            ),
          ),
          Text(
            'Save encrypted backups regularly and keep the password separately. '
            'Automatic Android app-data backup is disabled.',
            style: TextStyle(color: a11y.secondaryText, fontSize: 13),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const BackupRestoreTile(),
          ),
        ],
      ),
    );
  }
}
