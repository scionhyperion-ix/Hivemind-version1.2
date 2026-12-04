import 'package:flutter/material.dart';
import '../services/backup_service.dart';
import '../services/data_maintenance.dart';

class DataMaintenanceGate extends StatelessWidget {
  final Widget child;
  const DataMaintenanceGate({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: DataMaintenance.instance,
    builder: (context, _) {
      final state = DataMaintenance.instance;
      final blocked =
          state.working || state.needsRecovery || state.notice != null;
      return Stack(
        children: [
          Offstage(
            offstage: blocked,
            child: ExcludeFocus(
              excluding: blocked,
              child: AbsorbPointer(absorbing: blocked, child: child),
            ),
          ),
          if (blocked)
            Positioned.fill(
              child: Scaffold(
                body: SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (state.working) ...[
                              const CircularProgressIndicator(),
                              const SizedBox(height: 20),
                              const Text(
                                'Preparing your data. Please keep the app open.',
                              ),
                            ] else if (state.needsRecovery) ...[
                              const Text(
                                'The data operation could not finish. Retry to complete recovery before continuing.',
                              ),
                              if (state.notice != null)
                                SelectableText(state.notice!),
                              TextButton(
                                onPressed: BackupService.instance.retryRecovery,
                                child: const Text('Retry recovery'),
                              ),
                            ] else ...[
                              SelectableText(state.notice!),
                              const SizedBox(height: 20),
                              FilledButton(
                                onPressed: state.dismissNotice,
                                child: const Text('Continue'),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
