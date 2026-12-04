import 'dart:async';
import 'package:flutter/material.dart';

class DeleteActionCard extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final Future<bool?> Function()? confirmDelete;
  final FutureOr<void> Function() onDelete;
  const DeleteActionCard({
    super.key,
    required this.child,
    required this.onDelete,
    this.confirmDelete,
    this.enabled = true,
  });
  @override
  State<DeleteActionCard> createState() => _DeleteActionCardState();
}

class _DeleteActionCardState extends State<DeleteActionCard> {
  bool _busy = false;
  Future<void> _delete() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final confirmed = widget.confirmDelete != null
          ? await widget.confirmDelete!()
          : await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Delete this item?'),
                content: const Text('This cannot be undone.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
      if (confirmed == true && mounted) await widget.onDelete();
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to delete. Please retry.')),
        );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(child: widget.child),
      if (widget.enabled)
        IconButton(
          tooltip: 'Delete item',
          onPressed: _busy ? null : _delete,
          icon: const Icon(Icons.delete_outline),
        ),
    ],
  );
}
