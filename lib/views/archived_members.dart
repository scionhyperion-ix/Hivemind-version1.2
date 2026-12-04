import 'dart:io';
import 'package:flutter/material.dart';
import 'package:drift/drift.dart' show Value, OrderingTerm;
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'package:provider/provider.dart';

class ArchivedMembersPage extends StatelessWidget {
  const ArchivedMembersPage({super.key});

  Stream<List<Alter>> get _archivedStream =>
      (db.select(db.alters)
            ..where((a) => a.isArchived.equals(true))
            ..orderBy([(a) => OrderingTerm.asc(a.name)]))
          .watch();

  Color _parseColour(String? hex) {
    if (hex == null) return const Color(0xFF9B59B6);
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF9B59B6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: a11y.cardBackground,
        title: Text(
          'Archived Members',
          style: TextStyle(
            color: a11y.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: IconThemeData(color: a11y.primaryColor),
      ),
      body: StreamBuilder<List<Alter>>(
        stream: _archivedStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(color: a11y.primaryColor),
            );
          }
          final alters = snapshot.data!;
          if (alters.isEmpty) {
            return Center(
              child: Text(
                'No archived members.',
                style: TextStyle(color: a11y.secondaryText, fontSize: 16),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: alters.length,
            itemBuilder: (context, index) {
              final alter = alters[index];
              final colour = _parseColour(alter.colour);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: a11y.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: Builder(
                    builder: (context) {
                      ImageProvider? img;
                      if (alter.avatarPath != null &&
                          File(alter.avatarPath!).existsSync()) {
                        img = FileImage(File(alter.avatarPath!));
                      } else if (alter.avatarUrl != null &&
                          alter.avatarUrl!.isNotEmpty) {
                        img = NetworkImage(alter.avatarUrl!);
                      }
                      return CircleAvatar(
                        backgroundColor: colour.withValues(alpha: 0.5),
                        backgroundImage: img is FileImage ? img : null,
                        child: img is NetworkImage
                            ? ClipOval(
                                child: Image(
                                  image: img,
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, e) => Text(
                                    alter.name[0].toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              )
                            : img == null
                            ? Text(
                                alter.name[0].toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : null,
                      );
                    },
                  ),
                  title: Text(
                    alter.displayName ?? alter.name,
                    style: TextStyle(
                      color: a11y.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    alter.pronouns ?? 'No pronouns set',
                    style: TextStyle(color: a11y.dividerColor),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Unarchive
                      IconButton(
                        icon: Icon(
                          Icons.unarchive_outlined,
                          color: a11y.primaryColor,
                        ),
                        tooltip: 'Unarchive',
                        onPressed: () async {
                          await (db.update(db.alters)
                                ..where((a) => a.alterId.equals(alter.alterId)))
                              .write(
                                const AltersCompanion(isArchived: Value(false)),
                              );
                        },
                      ),
                      // Delete
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Color(0xFFFF6B6B),
                        ),
                        tooltip: 'Delete permanently',
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              backgroundColor: a11y.cardBackground,
                              title: Text(
                                'Delete Permanently',
                                style: TextStyle(color: a11y.primaryText),
                              ),
                              content: Text(
                                'Permanently delete ${alter.name}? This cannot be undone.',
                                style: TextStyle(color: a11y.secondaryText),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: Text(
                                    'Cancel',
                                    style: TextStyle(color: a11y.secondaryText),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(color: Color(0xFFFF6B6B)),
                                  ),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            await (db.delete(db.alters)..where(
                                  (a) => a.alterId.equals(alter.alterId),
                                ))
                                .go();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
