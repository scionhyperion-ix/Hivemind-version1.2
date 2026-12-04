import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import '../database/database.dart';
import '../main.dart' as app;
import '../services/accessibility_service.dart';
import 'package:provider/provider.dart';
import 'import_ledger.dart';
import 'data_maintenance.dart';

class ImportService {
  static final ImportService instance = ImportService();
  ImportService({AppDatabase? database, http.Client? client})
    : _database = database,
      _client = client ?? http.Client();
  final AppDatabase? _database;
  final http.Client _client;
  AppDatabase get db => _database ?? app.db;
  static const _spBase = 'https://v2.apparyllis.com';

  Future<dynamic> _get(String url, String token) async {
    final response = await _client
        .get(Uri.parse(url), headers: {'Authorization': token})
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw const FormatException(
        'Unable to fetch the complete export. Check your token and its permissions.',
      );
    }
    if (response.bodyBytes.length > 32 * 1024 * 1024) {
      throw const FormatException('Import is too large.');
    }
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  String _name(dynamic value) {
    if (value is! String || value.trim().isEmpty) {
      throw const FormatException('A member or group has no name.');
    }
    return value;
  }

  String? _colour(dynamic value) {
    if (value == null || value == '') return null;
    final text = value as String;
    return text.startsWith('#') ? text : '#$text';
  }

  void _checkGeneration(int generation) {
    final state = DataMaintenance.instance;
    if (state.working ||
        state.needsRecovery ||
        state.notice != null ||
        state.generation != generation) {
      throw const FormatException(
        'App data changed or a data operation is in progress. Reopen import and try again.',
      );
    }
  }

  Future<ImportResult> _guard(Future<ImportResult> Function(int) action) async {
    try {
      final generation = DataMaintenance.instance.generation;
      _checkGeneration(generation);
      return await action(generation);
    } catch (error) {
      return ImportResult(
        success: false,
        message: error is FormatException
            ? error.message
            : 'Import failed. No records were added. Check the file or connection and try again.',
      );
    }
  }

  Future<ImportResult> importFromPluralKit(String token) =>
      _guard((generation) async {
        await _get('https://api.pluralkit.me/v2/systems/@me', token);
        final members = await _get(
          'https://api.pluralkit.me/v2/systems/@me/members',
          token,
        );
        return _importMembers(members as List, 'pluralkit', generation);
      });

  Future<ImportResult> importFromPluralKitJson(String jsonString) =>
      _guard((generation) async {
        final data = jsonDecode(jsonString) as Map<String, dynamic>;
        if (data['members'] is! List) {
          throw const FormatException('No member list found in this export.');
        }
        return _importMembers(data['members'] as List, 'pluralkit', generation);
      });

  Future<ImportResult> importFromTupperbox(String jsonString) =>
      _guard((generation) async {
        final data = jsonDecode(jsonString);
        final members = data is Map ? data['tuppers'] : data;
        if (members is! List) {
          throw const FormatException('Unrecognised Tupperbox export format.');
        }
        return _importMembers(members, 'tupperbox', generation);
      });

  Future<ImportResult> _importMembers(
    List members,
    String source,
    int generation,
  ) async {
    if (members.length > 20000) {
      throw const FormatException('Too many members in one import.');
    }
    final ledger = ImportLedger(db);
    var added = 0;
    await db.transaction(() async {
      _checkGeneration(generation);
      for (final value in members) {
        final member = Map<String, dynamic>.from(value as Map);
        final fields = <String, dynamic>{
          'system_id': 1,
          'name': _name(member['name']),
          if (source == 'pluralkit') ...{
            'display_name': member['display_name'] as String?,
            'pronouns': member['pronouns'] as String?,
            'description': member['description'] as String?,
            'colour': _colour(member['color']),
            'avatar_url': member['avatar_url'] as String?,
            'banner_url': member['banner'] as String?,
          } else
            'avatar_url': member['avatar'] as String?,
        };
        final id = ledger.identity(member['id'], fields);
        final result = await ledger.insert(source, 'alters', id, fields);
        if (result.$2) added++;
      }
    });
    return ImportResult(
      success: true,
      message:
          'Added $added members. ${members.length - added} already present. Existing members were preserved.',
    );
  }

  Future<ImportResult> importFromSimplyPlural(String token) => _guard((
    generation,
  ) async {
    final me = await _get('$_spBase/v1/me', token) as Map<String, dynamic>;
    final uid = (me['uid'] ?? me['id']) as String?;
    if (uid == null) {
      throw const FormatException('Could not determine your account ID.');
    }
    final groups = await _get('$_spBase/v1/groups/$uid', token) as List;
    final fields = await _get('$_spBase/v1/customFields/$uid', token) as List;
    final members = await _get('$_spBase/v1/members/$uid', token) as List;
    return _importSimplyPluralData(uid, groups, fields, members, generation);
  });

  Future<ImportResult> importSimplyPluralData(
    String uid,
    List groups,
    List fields,
    List members,
  ) => _guard(
    (generation) =>
        _importSimplyPluralData(uid, groups, fields, members, generation),
  );

  Future<ImportResult> _importSimplyPluralData(
    String uid,
    List groups,
    List fields,
    List members,
    int generation,
  ) async {
    if (members.length > 20000 ||
        groups.length > 20000 ||
        fields.length > 20000) {
      throw const FormatException('Too many records in one import.');
    }
    var added = 0;
    final ledger = ImportLedger(db);
    final source = 'simplyplural:$uid';
    await db.transaction(() async {
      _checkGeneration(generation);
      final memberGroups = <String, List<int>>{};
      for (final group in groups) {
        final content = Map<String, dynamic>.from(group['content'] as Map);
        final values = <String, dynamic>{
          'system_id': 1,
          'name': _name(content['name']),
          'colour': _colour(content['color']),
        };
        final result = await ledger.insert(
          source,
          'subsystems',
          ledger.identity(group['id'], values),
          values,
        );
        for (final member in (content['members'] as List? ?? [])) {
          memberGroups.putIfAbsent(member as String, () => []).add(result.$1);
        }
      }
      final fieldNames = <String>[];
      for (final field in fields) {
        final content = Map<String, dynamic>.from(field['content'] as Map);
        final name = _name(content['name']);
        fieldNames.add(name);
        final values = <String, dynamic>{
          'alter_id': 0,
          'field_name': name,
          'field_type': 'text',
          'is_private': 0,
        };
        await ledger.insert(
          source,
          'custom_fields',
          ledger.identity(field['id'], values),
          values,
        );
      }
      for (final member in members) {
        final content = Map<String, dynamic>.from(member['content'] as Map);
        String? avatar = content['avatarUrl'] as String?;
        if (avatar == null || avatar.isEmpty) {
          final uuid = content['avatarUuid'] as String?;
          if (uuid != null && uuid.isNotEmpty) {
            avatar =
                'https://spaces.apparyllis.com/avatars/${content['uid'] ?? uid}/$uuid';
          }
        }
        final subs = memberGroups[member['id']] ?? [];
        final values = <String, dynamic>{
          'system_id': 1,
          'name': _name(content['name']),
          'pronouns': content['pronouns'] as String?,
          'description': (content['desc'] ?? content['description']) as String?,
          'colour': _colour(content['color']),
          'avatar_url': avatar,
          'subsystem_id': subs.firstOrNull,
        };
        final result = await ledger.insert(
          source,
          'alters',
          ledger.identity(member['id'], values),
          values,
        );
        if (!result.$2) continue;
        for (final sub in subs) {
          await db
              .into(db.alterSubsystems)
              .insertOnConflictUpdate(
                AlterSubsystemsCompanion.insert(
                  alterId: result.$1,
                  subsystemId: sub,
                ),
              );
        }
        for (final name in fieldNames.toSet()) {
          await db
              .into(db.customFields)
              .insert(
                CustomFieldsCompanion.insert(
                  alterId: result.$1,
                  fieldName: name,
                  fieldType: const Value('text'),
                ),
              );
        }
        added++;
      }
    });
    return ImportResult(
      success: true,
      message:
          'Added $added members. ${members.length - added} already present. Existing members were preserved.',
    );
  }
}

class ImportResult {
  final bool success;
  final String message;
  ImportResult({required this.success, required this.message});
}

class ImportPage extends StatefulWidget {
  const ImportPage({super.key, this.service});
  final ImportService? service;

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  ImportService get _service => widget.service ?? ImportService.instance;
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
    final result = await _service.importFromPluralKit(
      _tokenController.text.trim(),
    );
    if (!mounted) return;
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
      if (!mounted) return;
      if (picked == null || picked.files.single.bytes == null) {
        setState(() {
          _isLoading = false;
          _resultMessage = 'No file selected.';
          _resultSuccess = false;
        });
        return;
      }
      final jsonString = utf8.decode(picked.files.single.bytes!);
      final result = await _service.importFromTupperbox(jsonString);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _resultMessage = result.message;
        _resultSuccess = result.success;
      });
    } catch (e) {
      if (!mounted) return;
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
    final result = await _service.importFromSimplyPlural(
      _spTokenController.text.trim(),
    );
    if (!mounted) return;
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
        title: Text(
          'Import Members',
          style: TextStyle(
            color: a11y.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Import from', style: TextStyle(color: a11y.secondaryText)),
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
              _infoCard(
                a11y,
                title: 'How to get your token',
                body:
                    '1. Open Discord and find the PluralKit bot\n2. Send the message: pk;token\n3. Copy the token it sends you privately',
              ),
              const SizedBox(height: 24),
              Text(
                'PluralKit Token',
                style: TextStyle(color: a11y.secondaryText, fontSize: 13),
              ),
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
              _infoCard(
                a11y,
                title: 'How to export from Tupperbox',
                body:
                    '1. Open Discord and find the Tupperbox bot\n2. Send the command: tul!export\n3. Save the JSON file it sends you\n4. Tap the button below and pick that file',
              ),
              const SizedBox(height: 12),
              _warningCard(
                a11y,
                'Tupperbox exports name and avatar only, there are no pronouns or descriptions to bring over.',
              ),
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
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.upload_file, size: 18),
                  label: Text(
                    _isLoading ? 'Importing…' : 'Pick Tupperbox JSON file',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: a11y.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],

            if (_selectedSource == 2) ...[
              _infoCard(
                a11y,
                title: 'How to get your Simply Plural token',
                body:
                    '1. Open Simply Plural\n2. Go to Settings → Security → Tokens\n3. Tap "Add Token" and enable Read access\n4. Copy the token and paste it below',
              ),
              const SizedBox(height: 12),
              _infoCard(
                a11y,
                title: 'What gets imported',
                body:
                    'Members: name, pronouns, description, colour, and avatar.\nGroups become subsystems. Custom-field definitions are included; filled-in values and front history are not.\nRecognised imported members are preserved using their source IDs. Distinct IDs can share a name.',
              ),
              const SizedBox(height: 24),
              Text(
                'Simply Plural Token',
                style: TextStyle(color: a11y.secondaryText, fontSize: 13),
              ),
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
                  color:
                      (_resultSuccess == true
                              ? const Color(0xFF2ECC71)
                              : const Color(0xFFFF6B6B))
                          .withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _resultSuccess == true
                        ? const Color(0xFF2ECC71)
                        : const Color(0xFFFF6B6B),
                  ),
                ),
                child: Row(
                  children: [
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
                      child: Text(
                        _resultMessage!,
                        style: TextStyle(
                          color: _resultSuccess == true
                              ? const Color(0xFF2ECC71)
                              : const Color(0xFFFF6B6B),
                        ),
                      ),
                    ),
                  ],
                ),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? a11y.primaryColor : a11y.cardBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : a11y.secondaryText,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _infoCard(
    AccessibilityService a11y, {
    required String title,
    required String body,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: a11y.primaryColor, size: 16),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: a11y.primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(body, style: TextStyle(color: a11y.secondaryText, height: 1.6)),
        ],
      ),
    );
  }

  Widget _warningCard(AccessibilityService a11y, String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: a11y.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFAA26).withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFFFAA26),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: a11y.secondaryText, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tokenField(
    TextEditingController controller,
    AccessibilityService a11y,
  ) {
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
          borderSide: BorderSide.none,
        ),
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
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}
