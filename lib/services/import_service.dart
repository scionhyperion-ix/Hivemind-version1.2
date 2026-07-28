import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:drift/drift.dart' show Value, Expression;
import 'package:file_picker/file_picker.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/accessibility_service.dart';
import 'package:provider/provider.dart';

class ImportService {
  static ImportService? _instance;
  static ImportService get instance =>
      _instance ??= ImportService._();
  ImportService._();

  static const _spBase = 'https://v2.apparyllis.com';

  Future<ImportResult> importFromPluralKit(String token) async {
    try {
      final sysRes = await http.get(
        Uri.parse('https://api.pluralkit.me/v2/systems/@me'),
        headers: {'Authorization': token},
      );
      if (sysRes.statusCode != 200) {
        return ImportResult(
            success: false, message: 'Invalid token or API error.');
      }

      final membersRes = await http.get(
        Uri.parse('https://api.pluralkit.me/v2/systems/@me/members'),
        headers: {'Authorization': token},
      );
      if (membersRes.statusCode != 200) {
        return ImportResult(
            success: false, message: 'Failed to fetch members.');
      }

      final members = jsonDecode(membersRes.body) as List<dynamic>;
      int imported = 0;

      for (final member in members) {
        final name = member['name'] as String? ?? 'Unknown';
        final displayName = member['display_name'] as String?;
        final pronouns = member['pronouns'] as String?;
        final description = member['description'] as String?;
        final color = member['color'] as String?;
        final avatarUrl = member['avatar_url'] as String?;
        final pkBanner = member['banner'] as String?;

        await db.into(db.alters).insertOnConflictUpdate(
              AltersCompanion(
                systemId: const Value(1),
                name: Value(name),
                displayName: Value(displayName),
                pronouns: Value(pronouns),
                description: Value(description),
                colour: Value(color != null ? (color.startsWith('#') ? color : '#$color') : null),
                avatarUrl: Value(avatarUrl),
                bannerUrl: Value(pkBanner),
              ),
            );
        imported++;
      }

      return ImportResult(
          success: true,
          message: 'Imported $imported members from PluralKit!');
    } catch (e) {
      return ImportResult(
          success: false, message: 'Error: ${e.toString()}');
    }
  }


  Future<ImportResult> importFromPluralKitJson(String jsonString) async {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      final members = data['members'] as List<dynamic>? ?? [];
      int imported = 0;

      for (final member in members) {
        final name = member['name'] as String? ?? 'Unknown';
        final displayName = member['display_name'] as String?;
        final pronouns = member['pronouns'] as String?;
        final description = member['description'] as String?;
        final color = member['color'] as String?;
        final avatarUrl = member['avatar_url'] as String?;
        final pkBanner = member['banner'] as String?;

        await db.into(db.alters).insertOnConflictUpdate(
              AltersCompanion(
                systemId: const Value(1),
                name: Value(name),
                displayName: Value(displayName),
                pronouns: Value(pronouns),
                description: Value(description),
                colour: Value(color != null ? (color.startsWith('#') ? color : '#$color') : null),
                avatarUrl: Value(avatarUrl),
                bannerUrl: Value(pkBanner),
              ),
            );
        imported++;
      }

      return ImportResult(
          success: true,
          message: 'Imported $imported members from PluralKit export!');
    } catch (e) {
      return ImportResult(
          success: false, message: 'Error parsing JSON: ${e.toString()}');
    }
  }


  Future<ImportResult> importFromTupperbox(String jsonString) async {
    try {
      final data = jsonDecode(jsonString);
      final List<dynamic> tuppers;
      if (data is Map<String, dynamic> && data.containsKey('tuppers')) {
        tuppers = data['tuppers'] as List<dynamic>;
      } else if (data is List<dynamic>) {
        tuppers = data;
      } else {
        return ImportResult(
            success: false,
            message: 'Unrecognised Tupperbox export format.');
      }

      int imported = 0;

      for (final tupper in tuppers) {
        final name = tupper['name'] as String? ?? 'Unknown';
        final avatarUrl = tupper['avatar'] as String?;

        await db.into(db.alters).insertOnConflictUpdate(
              AltersCompanion(
                systemId: const Value(1),
                name: Value(name),
                avatarUrl: Value(avatarUrl),
              ),
            );
        imported++;
      }

      return ImportResult(
          success: true,
          message: 'Imported $imported members from Tupperbox!');
    } catch (e) {
      return ImportResult(
          success: false, message: 'Error parsing JSON: ${e.toString()}');
    }
  }


  Future<ImportResult> importFromSimplyPlural(String token) async {
    try {
      // 1. Get own user ID
      final meRes = await http.get(
        Uri.parse('$_spBase/v1/me'),
        headers: {'Authorization': token},
      );
      if (meRes.statusCode == 401 || meRes.statusCode == 403) {
        return ImportResult(success: false, message: 'Invalid token.');
      }
      if (meRes.statusCode != 200) {
        return ImportResult(
            success: false,
            message: 'API error (${meRes.statusCode}). Check your token.');
      }
      final meData = jsonDecode(meRes.body) as Map<String, dynamic>;
      final uid = meData['uid'] as String? ?? meData['id'] as String?;
      if (uid == null) {
        return ImportResult(
            success: false, message: 'Could not determine user ID.');
      }

      // 2. Fetch groups → map to subsystems
      final groupsRes = await http.get(
        Uri.parse('$_spBase/v1/groups/$uid'),
        headers: {'Authorization': token},
      );
      final Map<String, int> spGroupIdToLocalSubsystemId = {};
      if (groupsRes.statusCode == 200) {
        final groups = jsonDecode(groupsRes.body) as List<dynamic>;
        for (final g in groups) {
          final gId = g['id'] as String?;
          final content = g['content'] as Map<String, dynamic>? ?? {};
          final name = content['name'] as String? ?? 'Unnamed Group';
          final color = content['color'] as String?;
          final colour =
              color != null && color.isNotEmpty ? (color.startsWith('#') ? color : '#$color') : null;

          final existing = await (db.select(db.subsystems)
                ..where((s) => s.name.equals(name)))
              .getSingleOrNull();
          if (existing != null) {
            if (gId != null) {
              spGroupIdToLocalSubsystemId[gId] = existing.subsystemId;
            }
          } else {
            final newId = await db.into(db.subsystems).insert(
                  SubsystemsCompanion(
                    systemId: const Value(1),
                    name: Value(name),
                    colour: Value(colour),
                  ),
                );
            if (gId != null) {
              spGroupIdToLocalSubsystemId[gId] = newId;
            }
          }
        }
      }

      // 3. Build SP member ID → subsystem ID map from group membership
      final Map<String, int> spMemberIdToSubsystemId = {};
      if (groupsRes.statusCode == 200) {
        final groups = jsonDecode(groupsRes.body) as List<dynamic>;
        for (final g in groups) {
          final gId = g['id'] as String?;
          if (gId == null) continue;
          final localSubId = spGroupIdToLocalSubsystemId[gId];
          if (localSubId == null) continue;
          final content = g['content'] as Map<String, dynamic>? ?? {};
          final memberIds = (content['members'] as List<dynamic>?)
                  ?.cast<String>() ??
              [];
          for (final mid in memberIds) {
            spMemberIdToSubsystemId[mid] = localSubId;
          }
        }
      }

      // 4. Fetch custom field definitions
      final Map<String, String> spFieldIdToName = {};
      final cfDefsRes = await http.get(
        Uri.parse('$_spBase/v1/customFields/$uid'),
        headers: {'Authorization': token},
      );
      if (cfDefsRes.statusCode == 200) {
        final cfDefs = jsonDecode(cfDefsRes.body) as List<dynamic>;
        for (final cf in cfDefs) {
          final cfId = cf['id'] as String?;
          final cfContent = cf['content'] as Map<String, dynamic>? ?? {};
          final fieldName = cfContent['name'] as String?;
          if (cfId != null && fieldName != null) {
            spFieldIdToName[cfId] = fieldName;
            final existingTemplate = await (db.select(db.customFields)
                  ..where((f) => Expression.and([
                        f.alterId.equals(0),
                        f.fieldName.equals(fieldName),
                      ])))
                .getSingleOrNull();
            if (existingTemplate == null) {
              await db.into(db.customFields).insert(
                    CustomFieldsCompanion(
                      alterId: const Value(0),
                      fieldName: Value(fieldName),
                      fieldType: const Value('text'),
                      isPrivate: const Value(false),
                    ),
                  );
            }
          }
        }
      }

      // 5. Fetch members
      final membersRes = await http.get(
        Uri.parse('$_spBase/v1/members/$uid'),
        headers: {'Authorization': token},
      );
      if (membersRes.statusCode != 200) {
        return ImportResult(
            success: false, message: 'Failed to fetch members.');
      }

      final members = jsonDecode(membersRes.body) as List<dynamic>;
      int imported = 0;
      int skipped = 0;

      for (final m in members) {
        final spId = m['id'] as String?;
        final content = m['content'] as Map<String, dynamic>? ?? {};

        final name = content['name'] as String? ?? 'Unknown';
        final pronouns = content['pronouns'] as String?;
        final description = content['desc'] as String? ??
            content['description'] as String?;
        final color = content['color'] as String?;
        final colour =
            color != null && color.isNotEmpty ? (color.startsWith('#') ? color : '#$color') : null;

        final memberUid = content['uid'] as String? ?? uid;
        String? avatarUrl = content['avatarUrl'] as String?;
        if (avatarUrl == null || avatarUrl.isEmpty) {
          final uuid = content['avatarUuid'] as String?;
          if (uuid != null && uuid.isNotEmpty) {
            avatarUrl = 'https://spaces.apparyllis.com/avatars/$memberUid/$uuid';
          }
        }

        final subsystemId =
            spId != null ? spMemberIdToSubsystemId[spId] : null;

        final existing = await (db.select(db.alters)
              ..where((a) => a.name.equals(name)))
            .getSingleOrNull();
        if (existing != null) {
          skipped++;
          continue;
        }

        final newAlterId = await db.into(db.alters).insert(
              AltersCompanion(
                systemId: const Value(1),
                name: Value(name),
                pronouns: Value(pronouns),
                description: Value(description),
                colour: Value(colour),
                avatarUrl: Value(
                    avatarUrl != null && avatarUrl.isNotEmpty
                        ? avatarUrl
                        : null),
                subsystemId: Value(subsystemId),
              ),
            );

        for (final fieldName in spFieldIdToName.values) {
          final existing = await (db.select(db.customFields)
                ..where((f) => Expression.and([
                      f.alterId.equals(newAlterId),
                      f.fieldName.equals(fieldName),
                    ])))
              .getSingleOrNull();
          if (existing == null) {
            await db.into(db.customFields).insert(
                  CustomFieldsCompanion(
                    alterId: Value(newAlterId),
                    fieldName: Value(fieldName),
                    fieldType: const Value('text'),
                    isPrivate: const Value(false),
                  ),
                );
          }
        }

        imported++;
      }

      final skippedNote =
          skipped > 0 ? ' ($skipped skipped! Already exist)' : '';
      return ImportResult(
          success: true,
          message:
              'Imported $imported members from Simply Plural!$skippedNote');
    } catch (e) {
      return ImportResult(
          success: false, message: 'Error: ${e.toString()}');
    }
  }
}

class ImportResult {
  final bool success;
  final String message;
  ImportResult({required this.success, required this.message});
}


class ImportPage extends StatefulWidget {
  const ImportPage({super.key});

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  final _tokenController = TextEditingController();
  final _spTokenController = TextEditingController();
  bool _isLoading = false;
  String? _resultMessage;
  bool? _resultSuccess;

  // 0 = PluralKit, 1 = Tupperbox, 2 = Simply Plural
  int _selectedSource = 0;

  @override
  void dispose() {
    _tokenController.dispose();
    _spTokenController.dispose();
    super.dispose();
  }

  Future<void> _importPK() async {
    if (_tokenController.text.trim().isEmpty) return;
    setState(() {
      _isLoading = true;
      _resultMessage = null;
    });
    final result = await ImportService.instance
        .importFromPluralKit(_tokenController.text.trim());
    setState(() {
      _isLoading = false;
      _resultMessage = result.message;
      _resultSuccess = result.success;
    });
  }

  Future<void> _importTupperbox() async {
    setState(() {
      _isLoading = true;
      _resultMessage = null;
    });
    try {
      final picked = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );
      if (picked == null || picked.files.single.bytes == null) {
        setState(() {
          _isLoading = false;
          _resultMessage = 'No file selected.';
          _resultSuccess = false;
        });
        return;
      }
      final jsonString = utf8.decode(picked.files.single.bytes!);
      final result =
          await ImportService.instance.importFromTupperbox(jsonString);
      setState(() {
        _isLoading = false;
        _resultMessage = result.message;
        _resultSuccess = result.success;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _resultMessage = 'Error reading file: ${e.toString()}';
        _resultSuccess = false;
      });
    }
  }

  Future<void> _importSP() async {
    if (_spTokenController.text.trim().isEmpty) return;
    setState(() {
      _isLoading = true;
      _resultMessage = null;
    });
    final result = await ImportService.instance
        .importFromSimplyPlural(_spTokenController.text.trim());
    setState(() {
      _isLoading = false;
      _resultMessage = result.message;
      _resultSuccess = result.success;
    });
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: a11y.cardBackground2,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: a11y.primaryColor),
        title: Text('Import Members',
            style: TextStyle(
                color: a11y.primaryText, fontWeight: FontWeight.w800)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Import from',
                style: TextStyle(color: a11y.secondaryText)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _sourceChip('PluralKit', 0, a11y),
                _sourceChip('Tupperbox', 1, a11y),
                _sourceChip('Simply Plural', 2, a11y),
              ],
            ),
            const SizedBox(height: 24),

            if (_selectedSource == 0) ...[
              _infoCard(a11y,
                  title: 'How to get your token',
                  body:
                      '1. Open Discord and find the PluralKit bot\n2. Send the message: pk;token\n3. Copy the token it sends you privately'),
              const SizedBox(height: 24),
              Text('PluralKit Token',
                  style: TextStyle(color: a11y.secondaryText, fontSize: 13)),
              const SizedBox(height: 8),
              _tokenField(_tokenController, a11y),
              const SizedBox(height: 24),
              _importButton(
                label: 'Import from PluralKit',
                onPressed: _importPK,
                a11y: a11y,
              ),
            ],

            if (_selectedSource == 1) ...[
              _infoCard(a11y,
                  title: 'How to export from Tupperbox',
                  body:
                      '1. Open Discord and find the Tupperbox bot\n2. Send the command: tul!export\n3. Save the JSON file it sends you\n4. Tap the button below and pick that file'),
              const SizedBox(height: 12),
              _warningCard(a11y,
                  'Tupperbox exports name and avatar only, there are no pronouns or descriptions to bring over.'),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _importTupperbox,
                  icon: _isLoading
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.upload_file, size: 18),
                  label: Text(
                      _isLoading
                          ? 'Importing…'
                          : 'Pick Tupperbox JSON file',
                      style:
                          const TextStyle(fontWeight: FontWeight.w700)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: a11y.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],

            if (_selectedSource == 2) ...[
              _infoCard(a11y,
                  title: 'How to get your Simply Plural token',
                  body:
                      '1. Open Simply Plural\n2. Go to Settings → Security → Tokens\n3. Tap "Add Token" and enable Read access\n4. Copy the token and paste it below'),
              const SizedBox(height: 12),
              _infoCard(a11y,
                  title: 'What gets imported',
                  body:
                      '• Members: name, pronouns, description, colour, avatar, banner\n• Groups → imported as Subsystems\n• Members are skipped if a member with the same name already exists'),
              const SizedBox(height: 24),
              Text('Simply Plural Token',
                  style: TextStyle(color: a11y.secondaryText, fontSize: 13)),
              const SizedBox(height: 8),
              _tokenField(_spTokenController, a11y),
              const SizedBox(height: 24),
              _importButton(
                label: 'Import from Simply Plural',
                onPressed: _importSP,
                a11y: a11y,
              ),
            ],

            if (_resultMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (_resultSuccess == true
                          ? const Color(0xFF2ECC71)
                          : const Color(0xFFFF6B6B))
                      .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _resultSuccess == true
                          ? const Color(0xFF2ECC71)
                          : const Color(0xFFFF6B6B)),
                ),
                child: Row(children: [
                  Icon(
                    _resultSuccess == true
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    color: _resultSuccess == true
                        ? const Color(0xFF2ECC71)
                        : const Color(0xFFFF6B6B),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text(_resultMessage!,
                          style: TextStyle(
                              color: _resultSuccess == true
                                  ? const Color(0xFF2ECC71)
                                  : const Color(0xFFFF6B6B)))),
                ]),
              ),
            ],
          ],
        ),
      ),
    );
  }


  Widget _sourceChip(String label, int index, AccessibilityService a11y) {
    final isSelected = _selectedSource == index;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedSource = index;
        _resultMessage = null;
      }),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? a11y.primaryColor : a11y.cardBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
              color: isSelected ? Colors.white : a11y.secondaryText,
              fontWeight:
                  isSelected ? FontWeight.w700 : FontWeight.w400,
            )),
      ),
    );
  }

  Widget _infoCard(AccessibilityService a11y,
      {required String title, required String body}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: a11y.cardBackground,
          borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.info_outline, color: a11y.primaryColor, size: 16),
          const SizedBox(width: 8),
          Text(title,
              style: TextStyle(
                  color: a11y.primaryColor,
                  fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 10),
        Text(body,
            style: TextStyle(color: a11y.secondaryText, height: 1.6)),
      ]),
    );
  }

  Widget _warningCard(AccessibilityService a11y, String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: const Color(0xFFFFAA26).withValues(alpha: 0.4)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.warning_amber_rounded,
            color: Color(0xFFFFAA26), size: 16),
        const SizedBox(width: 8),
        Expanded(
            child: Text(message,
                style: TextStyle(
                    color: a11y.secondaryText, height: 1.5))),
      ]),
    );
  }

  Widget _tokenField(
      TextEditingController controller, AccessibilityService a11y) {
    return TextField(
      controller: controller,
      style: TextStyle(color: a11y.primaryText),
      obscureText: true,
      decoration: InputDecoration(
        hintText: 'Paste your token here',
        hintStyle: TextStyle(color: a11y.secondaryText.withValues(alpha: 0.6)),
        filled: true,
        fillColor: a11y.cardBackground2,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: a11y.primaryColor),
        ),
      ),
    );
  }

  Widget _importButton({
    required String label,
    required VoidCallback onPressed,
    required AccessibilityService a11y,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: a11y.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2))
            : Text(label,
                style:
                    const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}