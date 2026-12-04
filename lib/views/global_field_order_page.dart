import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import '../services/custom_field_service.dart';

class GlobalFieldOrderPage extends StatefulWidget {
  const GlobalFieldOrderPage({super.key});
  @override
  State<GlobalFieldOrderPage> createState() => _GlobalFieldOrderPageState();
}

class _GlobalFieldOrderPageState extends State<GlobalFieldOrderPage> {
  late Future<List<CustomField>> _fields = CustomFieldService(db).globals();
  bool _saving = false;
  String? _error;
  Future<void> _move(List<CustomField> fields, int index, int offset) async {
    if (_saving) return;
    final ids = fields.map((f) => f.fieldId).toList();
    final id = ids.removeAt(index);
    ids.insert(index + offset, id);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await CustomFieldService(db).reorderGlobals(fields, ids);
      if (mounted) setState(() => _fields = CustomFieldService(db).globals());
    } catch (error) {
      if (mounted)
        setState(
          () => _error = error is FormatException
              ? error.message
              : 'Could not save the order. Please retry.',
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(title: const Text('Global field order')),
      body: FutureBuilder<List<CustomField>>(
        future: _fields,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return Center(
              child: TextButton(
                onPressed: () =>
                    setState(() => _fields = CustomFieldService(db).globals()),
                child: const Text('Retry loading fields'),
              ),
            );
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final fields = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Choose the order in Settings and the Add Field picker. Members keep their individual field order.',
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(_error!),
                ),
              if (fields.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No global fields yet.'),
                ),
              for (var i = 0; i < fields.length; i++)
                Card(
                  key: ValueKey(fields[i].fieldId),
                  color: a11y.cardBackground,
                  child: ListTile(
                    title: Text(fields[i].fieldName),
                    subtitle: Text(fields[i].fieldType),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Move ${fields[i].fieldName} up',
                          onPressed: _saving || i == 0
                              ? null
                              : () => _move(fields, i, -1),
                          icon: const Icon(Icons.arrow_upward),
                        ),
                        IconButton(
                          tooltip: 'Move ${fields[i].fieldName} down',
                          onPressed: _saving || i == fields.length - 1
                              ? null
                              : () => _move(fields, i, 1),
                          icon: const Icon(Icons.arrow_downward),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
