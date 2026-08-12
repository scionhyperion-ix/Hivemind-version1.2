import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/pin_service.dart';
import '../services/accessibility_service.dart';
import '../services/fronting_notification_service.dart';
import '../widgets/accent_colour_picker.dart';
import '../widgets/custom_field_modal.dart';
import '../widgets/backup_restore_tile.dart';
import 'pin_setup_screen.dart';
import 'navigation_settings.dart';
import 'system_profile.dart';

class SettingsPage extends StatefulWidget {
  final VoidCallback? onLockStateChanged;
  const SettingsPage({super.key, this.onLockStateChanged});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _lockEnabled = false;
  bool _customFieldsExpanded = false;
  int _lockTimeout = 5;
  final List<int> _timeoutOptions = [1, 2, 5, 10, 15];

  @override
  void initState() {
    super.initState();
    _loadLockSettings();
  }

  Future<void> _loadLockSettings() async {
    final enabled = await PinService.instance.isLockEnabled();
    final timeout = await PinService.instance.getTimeout();
    if (mounted) {
      setState(() {
        _lockEnabled = enabled;
        _lockTimeout = timeout;
      });
    }
  }

  Future<void> _toggleLock(bool value) async {
    if (value) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PinSetupScreen(
            mode: PinSetupMode.create,
            onComplete: () {
              _loadLockSettings();
              widget.onLockStateChanged?.call();
            },
          ),
        ),
      );
      await _loadLockSettings();
    } else {
      final a11y = context.read<AccessibilityService>();
      final confirm = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: a11y.cardBackground,
          title: Text('Disable App Lock',
              style: TextStyle(color: a11y.primaryText)),
          content: Text(
            'Are you sure you want to remove your PIN?',
            style: TextStyle(color: a11y.secondaryText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text('Cancel', style: TextStyle(color: a11y.secondaryText)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Disable',
                  style: TextStyle(color: Color(0xFFFF6B6B))),
            ),
          ],
        ),
      );
      if (confirm == true) {
        await PinService.instance.clearPin();
        await _loadLockSettings();
        widget.onLockStateChanged?.call();
      }
    }
  }

  Future<List<CustomField>> _getGlobalFields() async {
    return (db.select(db.customFields)
          ..where((cf) => cf.alterId.equals(0)))
        .get();
  }

  void _openFieldModal({CustomField? field}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.read<AccessibilityService>().cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => CustomFieldModal(field: field),
    ).then((_) => setState(() {}));
  }

  Future<void> _deleteField(CustomField field) async {
    final a11y = context.read<AccessibilityService>();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text('Delete Field', style: TextStyle(color: a11y.primaryText)),
        content: Text(
          'Delete "${field.fieldName}"? This will remove it from all members.',
          style: TextStyle(color: a11y.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: a11y.secondaryText)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: Color(0xFFFF6B6B))),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await (db.delete(db.customFields)
            ..where((cf) => cf.fieldName.equals(field.fieldName)))
          .go();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── System Profile ─────────────────────────────────────────────────
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SystemProfilePage()),
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: a11y.cardBackground,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: a11y.primaryColor.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: a11y.primaryColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.workspaces_outlined,
                        color: a11y.primaryColor, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('System Profile',
                            style: TextStyle(
                                color: a11y.primaryText,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                        Text('Name, pronouns, description & more',
                            style: TextStyle(
                                color: a11y.secondaryText, fontSize: 12)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: a11y.secondaryText),
                ],
              ),
            ),
          ),

          // ── Accent Colour ──────────────────────────────────────────────────
          _sectionHeader('Accent Colour', a11y),
          const SizedBox(height: 8),
          const AccentColourPicker(),
          const SizedBox(height: 32),

          // ── Accessibility ──────────────────────────────────────────────────
          _sectionHeader('Accessibility', a11y),
          const SizedBox(height: 8),
          Material(
            color: a11y.cardBackground,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: a11y.primaryColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(Icons.format_size_outlined,
                                color: a11y.primaryColor, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Text('Font Size',
                              style: TextStyle(
                                  color: a11y.primaryText,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: FontSize.values.map((size) {
                          final isSelected = a11y.fontSize == size;
                          final label = size.name[0].toUpperCase() +
                              size.name.substring(1);
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => a11y.setFontSize(size),
                              child: Container(
                                margin: EdgeInsets.only(
                                    right: size != FontSize.large ? 8 : 0),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? a11y.primaryColor
                                      : a11y.cardBackground2,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : a11y.secondaryText,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    fontSize: size == FontSize.small
                                        ? 12
                                        : size == FontSize.large
                                            ? 16
                                            : 14,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                Divider(color: a11y.dividerColor, height: 1, indent: 16),
                ListTile(
                  leading: _iconBox(Icons.font_download_outlined, a11y),
                  title: Text('OpenDyslexic Font',
                      style: TextStyle(
                          color: a11y.primaryText, fontWeight: FontWeight.w500)),
                  subtitle: Text('Easier to read for dyslexic users',
                      style:
                          TextStyle(color: a11y.secondaryText, fontSize: 12)),
                  trailing: Switch(
                    value: a11y.openDyslexic,
                    onChanged: a11y.setOpenDyslexic,
                    activeThumbColor: a11y.primaryColor,
                  ),
                ),
                Divider(color: a11y.dividerColor, height: 1, indent: 16),
                ListTile(
                  leading: _iconBox(Icons.contrast_outlined, a11y),
                  title: Text('High Contrast',
                      style: TextStyle(
                          color: a11y.primaryText, fontWeight: FontWeight.w500)),
                  subtitle: Text('Increases colour contrast for readability',
                      style:
                          TextStyle(color: a11y.secondaryText, fontSize: 12)),
                  trailing: Switch(
                    value: a11y.highContrast,
                    onChanged: a11y.setHighContrast,
                    activeThumbColor: a11y.primaryColor,
                  ),
                ),
                Divider(color: a11y.dividerColor, height: 1, indent: 16),
                ListTile(
                  leading: _iconBox(Icons.animation_outlined, a11y),
                  title: Text('Reduce Motion',
                      style: TextStyle(
                          color: a11y.primaryText, fontWeight: FontWeight.w500)),
                  subtitle: Text('Minimises animations and transitions',
                      style:
                          TextStyle(color: a11y.secondaryText, fontSize: 12)),
                  trailing: Switch(
                    value: a11y.reducedMotion,
                    onChanged: a11y.setReducedMotion,
                    activeThumbColor: a11y.primaryColor,
                  ),
                ),
                Divider(color: a11y.dividerColor, height: 1, indent: 16),
                ListTile(
                  leading: _iconBox(
                    a11y.darkMode
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    a11y,
                  ),
                  title: Text('Dark Mode',
                      style: TextStyle(
                          color: a11y.primaryText, fontWeight: FontWeight.w500)),
                  subtitle: Text(
                    a11y.darkMode ? 'Using dark theme' : 'Using light theme',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
                  trailing: Switch(
                    value: a11y.darkMode,
                    onChanged: a11y.setDarkMode,
                    activeThumbColor: a11y.primaryColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ── App Lock ───────────────────────────────────────────────────────
          _sectionHeader('App Lock', a11y),
          const SizedBox(height: 8),
          Material(
            color: a11y.cardBackground,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: _iconBox(Icons.lock_outline, a11y),
                  title: Text('PIN Lock',
                      style: TextStyle(
                          color: a11y.primaryText, fontWeight: FontWeight.w500)),
                  subtitle: Text(
                    _lockEnabled ? 'Enabled' : 'Disabled',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
                  trailing: Switch(
                    value: _lockEnabled,
                    onChanged: _toggleLock,
                    activeThumbColor: a11y.primaryColor,
                  ),
                ),
                if (_lockEnabled) ...[
                  Divider(color: a11y.dividerColor, height: 1, indent: 16),
                  ListTile(
                    leading: _iconBox(Icons.timer_outlined, a11y),
                    title: Text('Lock after',
                        style: TextStyle(
                            color: a11y.primaryText,
                            fontWeight: FontWeight.w500)),
                    subtitle: Text('When app is in background',
                        style:
                            TextStyle(color: a11y.secondaryText, fontSize: 12)),
                    trailing: DropdownButton<int>(
                      value: _lockTimeout,
                      dropdownColor: a11y.cardBackground,
                      underline: const SizedBox(),
                      items: _timeoutOptions.map((m) {
                        return DropdownMenuItem(
                          value: m,
                          child: Text(
                            m == 1 ? '1 min' : '$m mins',
                            style: TextStyle(
                                color: a11y.accentText, fontSize: 14),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) async {
                        if (val != null) {
                          await PinService.instance.setTimeout(val);
                          setState(() => _lockTimeout = val);
                        }
                      },
                    ),
                  ),
                  Divider(color: a11y.dividerColor, height: 1, indent: 16),
                  ListTile(
                    leading: _iconBox(Icons.edit_outlined, a11y),
                    title: Text('Change PIN',
                        style: TextStyle(
                            color: a11y.primaryText,
                            fontWeight: FontWeight.w500)),
                    subtitle: Text('Update your 6-digit PIN',
                        style:
                            TextStyle(color: a11y.secondaryText, fontSize: 12)),
                    trailing:
                        Icon(Icons.chevron_right, color: a11y.secondaryText),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const PinSetupScreen(mode: PinSetupMode.change),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ── Notifications ──────────────────────────────────────────────────
          _sectionHeader('Notifications', a11y),
          const SizedBox(height: 8),
          Consumer<FrontingNotificationService>(
            builder: (context, frontNotif, _) => Container(
              decoration: BoxDecoration(
                color: a11y.cardBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SwitchListTile(
                secondary: _iconBox(Icons.notifications_active_outlined, a11y),
                title: Text('Persistent Fronter Notification',
                    style: TextStyle(
                        color: a11y.primaryText, fontWeight: FontWeight.w500)),
                subtitle: Text(
                  'Android only. Shows an ongoing notification with who\'s '
                  'currently fronting, as a reminder the app exists.',
                  style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                ),
                value: frontNotif.enabled,
                onChanged: (value) async {
                  final success = await frontNotif.setEnabled(value);
                  if (!success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Notification permission was denied. Enable it '
                            'in your device settings to use this feature.'),
                      ),
                    );
                  }
                },
                activeThumbColor: a11y.primaryColor,
              ),
            ),
          ),

          const SizedBox(height: 32),

          // ── Members ────────────────────────────────────────────────────────
          _sectionHeader('Members', a11y),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: _iconBox(Icons.folder_outlined, a11y),
              title: Text('Hide subsystem members',
                  style: TextStyle(
                      color: a11y.primaryText, fontWeight: FontWeight.w500)),
              subtitle: Text(
                'Members assigned to a subsystem won\'t appear in the main members list - Temporarily disabled to check further',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // ── Navigation ─────────────────────────────────────────────────────
          _sectionHeader('Navigation', a11y),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: _iconBox(Icons.tune_outlined, a11y),
              title: Text('Navigation Settings',
                  style: TextStyle(
                      color: a11y.primaryText, fontWeight: FontWeight.w500)),
              subtitle: Text('Back button behaviour & more',
                  style: TextStyle(color: a11y.secondaryText, fontSize: 12)),
              trailing: Icon(Icons.chevron_right, color: a11y.secondaryText),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const NavigationSettingsPage()),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // ── Custom Fields ──────────────────────────────────────────────────
          _sectionHeader('Custom Fields', a11y),
          const SizedBox(height: 8),
          FutureBuilder<List<CustomField>>(
            future: _getGlobalFields(),
            builder: (context, snapshot) {
              final fields = snapshot.data ?? [];
              return Container(
                decoration: BoxDecoration(
                  color: a11y.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => setState(
                        () => _customFieldsExpanded = !_customFieldsExpanded),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      child: Row(children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: a11y.primaryColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.tune_outlined,
                              color: a11y.primaryColor, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text('Custom Fields',
                                  style: TextStyle(
                                      color: a11y.primaryText,
                                      fontWeight: FontWeight.w700)),
                              Text(
                                  '${fields.length} global field${fields.length != 1 ? 's' : ''} · appear on every member profile',
                                  style: TextStyle(
                                      color: a11y.secondaryText, fontSize: 12)),
                            ])),
                        Icon(
                            _customFieldsExpanded
                                ? Icons.expand_less
                                : Icons.expand_more,
                            color: a11y.secondaryText),
                      ]),
                    ),
                  ),
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 200),
                    crossFadeState: _customFieldsExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    firstChild: const SizedBox(width: double.infinity),
                    secondChild: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      child: Column(children: [
                        Divider(color: a11y.dividerColor, height: 1),
                        const SizedBox(height: 8),
                        ...fields.map((field) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: a11y.cardBackground2,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                onTap: () => _openFieldModal(field: field),
                                leading: Icon(_fieldTypeIcon(field.fieldType),
                                    color: a11y.primaryColor),
                                title: Text(field.fieldName,
                                    style: TextStyle(
                                        color: a11y.primaryText,
                                        fontWeight: FontWeight.w700)),
                                subtitle: Text(field.fieldType,
                                    style:
                                        TextStyle(color: a11y.secondaryText)),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline,
                                      color: Color(0xFFFF6B6B)),
                                  onPressed: () => _deleteField(field),
                                ),
                              ),
                            )),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _openFieldModal(),
                            icon: Icon(Icons.add, color: a11y.primaryColor),
                            label: Text('Add Custom Field',
                                style: TextStyle(color: a11y.primaryColor)),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: a11y.primaryColor),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ]),
              );
            },
          ),

          const SizedBox(height: 32),
          // ── Backup & Restore ───────────────────────────────────────────────
          _sectionHeader('Backup & Restore', a11y,
              subtitle: 'Transfer your data between devices'),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const BackupRestoreTile(),
          ),

          const SizedBox(height: 32),

          // ── About ──────────────────────────────────────────────────────────
          _sectionHeader('About', a11y),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('HiveMind/Multiplicity - Project Nihility',
                    style: TextStyle(
                        color: a11y.primaryColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
                const SizedBox(height: 4),
                Text('Version 1.2 - Beta',
                    style: TextStyle(color: a11y.secondaryText)),
                const SizedBox(height: 4),
                Text(
                    'Fully offline plural app, total privacy and no telemetry.',
                    style: TextStyle(color: a11y.secondaryText)),
              ],
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _iconBox(IconData icon, AccessibilityService a11y) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: a11y.primaryColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: a11y.primaryColor, size: 18),
      );

  Widget _sectionHeader(String title, AccessibilityService a11y,
          {String? subtitle}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(
                  color: a11y.primaryColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  letterSpacing: 1.2)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle,
                style: TextStyle(color: a11y.secondaryText, fontSize: 12)),
          ],
        ],
      );

  IconData _fieldTypeIcon(String type) {
    switch (type) {
      case 'number':
        return Icons.numbers_outlined;
      case 'date':
        return Icons.calendar_today_outlined;
      case 'link':
        return Icons.link_outlined;
      default:
        return Icons.text_fields_outlined;
    }
  }
}

