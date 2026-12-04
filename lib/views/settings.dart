import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database.dart';
import '../main.dart';
import '../services/custom_field_service.dart';
import 'global_field_order_page.dart';
import '../services/pin_service.dart';
import '../services/accessibility_service.dart';
import '../services/fronting_notification_service.dart';
import '../widgets/accent_colour_picker.dart';
import '../widgets/custom_field_modal.dart';
import 'backup_restore_page.dart';
import 'pin_setup_screen.dart';
import 'pin_lock_screen.dart';
import 'navigation_settings.dart';
import 'accessibility_settings.dart';
import 'system_profile.dart';
import 'local_images_settings.dart';
import 'text_templates_page.dart';
import '../services/image_service.dart';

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
          title: Text(
            'Disable App Lock',
            style: TextStyle(color: a11y.primaryText),
          ),
          content: Text(
            'Are you sure you want to remove your PIN?',
            style: TextStyle(color: a11y.secondaryText),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: a11y.secondaryText),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Disable',
                style: TextStyle(color: Color(0xFFFF6B6B)),
              ),
            ),
          ],
        ),
      );
      if (confirm == true) {
        if (!mounted) return;
        final pin = await requestCurrentPin(context);
        if (pin == null || !mounted) return;
        try {
          await PinService.instance.clearPin(pin: pin);
        } catch (error) {
          if (mounted) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error.toString())));
          }
          return;
        }
        await _loadLockSettings();
        widget.onLockStateChanged?.call();
      }
    }
  }

  Future<List<CustomField>> _getGlobalFields() =>
      CustomFieldService(db).globals();

  void _openFieldModal({CustomField? field}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.read<AccessibilityService>().cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => CustomFieldModal(field: field),
    ).then((_) {
      if (mounted) setState(() {});
    });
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
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFFF6B6B)),
            ),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await CustomFieldService(db).deleteField(field);
        if (mounted) setState(() {});
      } catch (error) {
        if (mounted)
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                error is FormatException
                    ? error.message
                    : 'Could not delete this field. Please try again.',
              ),
            ),
          );
      }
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
                    child: Icon(
                      Icons.workspaces_outlined,
                      color: a11y.primaryColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'System Profile',
                          style: TextStyle(
                            color: a11y.primaryText,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'Name, pronouns, description & more',
                          style: TextStyle(
                            color: a11y.secondaryText,
                            fontSize: 12,
                          ),
                        ),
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
          Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: _iconBox(Icons.accessibility_new_outlined, a11y),
              title: Text(
                'Accessibility',
                style: TextStyle(
                  color: a11y.primaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'Font size, dyslexic font, contrast, motion & theme',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
              trailing: Icon(Icons.chevron_right, color: a11y.secondaryText),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AccessibilitySettingsPage(),
                ),
              ),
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
                  title: Text(
                    'PIN Lock',
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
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
                    title: Text(
                      'Lock after',
                      style: TextStyle(
                        color: a11y.primaryText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      'When app is in background',
                      style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                    ),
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
                              color: a11y.accentText,
                              fontSize: 14,
                            ),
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
                    title: Text(
                      'Change PIN',
                      style: TextStyle(
                        color: a11y.primaryText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      'Update your 6-digit PIN',
                      style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: a11y.secondaryText,
                    ),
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
                title: Text(
                  'Persistent Fronter Notification',
                  style: TextStyle(
                    color: a11y.primaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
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
                          'in your device settings to use this feature.',
                        ),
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
              title: Text(
                'Hide subsystem members',
                style: TextStyle(
                  color: a11y.primaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'Members assigned to a subsystem won\'t appear in the main members list - Temporarily disabled to check further',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // ── Storage ───────────────────────────────────────────────────────
          _sectionHeader('Storage', a11y),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: FutureBuilder<int>(
              future: ImageService.instance.markdownImageCount(),
              builder: (context, snapshot) {
                final count = snapshot.data;
                final max = ImageService.maxMarkdownImageCount;
                return ListTile(
                  leading: _iconBox(Icons.image_outlined, a11y),
                  title: Text(
                    'Local Images',
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    count == null
                        ? 'Images used in journal entries & descriptions'
                        : '$count / $max slots used on this device',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: a11y.secondaryText,
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LocalImagesSettingsPage(),
                    ),
                  ),
                );
              },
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
              title: Text(
                'Navigation Settings',
                style: TextStyle(
                  color: a11y.primaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'Back button behaviour & more',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
              trailing: Icon(Icons.chevron_right, color: a11y.secondaryText),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const NavigationSettingsPage(),
                ),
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
                child: Column(
                  children: [
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(
                        () => _customFieldsExpanded = !_customFieldsExpanded,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: a11y.primaryColor.withValues(
                                  alpha: 0.15,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.tune_outlined,
                                color: a11y.primaryColor,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Custom Fields',
                                    style: TextStyle(
                                      color: a11y.primaryText,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${fields.length} global field${fields.length != 1 ? 's' : ''} available to add to profiles',
                                    style: TextStyle(
                                      color: a11y.secondaryText,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              _customFieldsExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              color: a11y.secondaryText,
                            ),
                          ],
                        ),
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
                        child: Column(
                          children: [
                            Divider(color: a11y.dividerColor, height: 1),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const GlobalFieldOrderPage(),
                                  ),
                                );
                                if (mounted) setState(() {});
                              },
                              icon: const Icon(Icons.swap_vert),
                              label: const Text('Reorder fields'),
                            ),
                            ...fields.map(
                              (field) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: a11y.cardBackground2,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  onTap: () => _openFieldModal(field: field),
                                  leading: Icon(
                                    _fieldTypeIcon(field.fieldType),
                                    color: a11y.primaryColor,
                                  ),
                                  title: Text(
                                    field.fieldName,
                                    style: TextStyle(
                                      color: a11y.primaryText,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    field.fieldType,
                                    style: TextStyle(color: a11y.secondaryText),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Color(0xFFFF6B6B),
                                    ),
                                    onPressed: () => _deleteField(field),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => _openFieldModal(),
                                icon: Icon(Icons.add, color: a11y.primaryColor),
                                label: Text(
                                  'Add Custom Field',
                                  style: TextStyle(color: a11y.primaryColor),
                                ),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: a11y.primaryColor),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 32),
          // ── Templates ─────────────────────────────────────────────────────
          _sectionHeader(
            'Templates',
            a11y,
            subtitle: 'Reusable text snippets for descriptions & fields',
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: a11y.primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.auto_awesome_outlined,
                  color: a11y.primaryColor,
                  size: 18,
                ),
              ),
              title: Text(
                'Manage Templates',
                style: TextStyle(
                  color: a11y.primaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'Add, edit, or delete saved templates',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
              trailing: Icon(Icons.chevron_right, color: a11y.secondaryText),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TextTemplatesPage()),
              ),
            ),
          ),

          const SizedBox(height: 32),
          // ── Backup & Restore ───────────────────────────────────────────────
          _sectionHeader(
            'Backup & Restore',
            a11y,
            subtitle: 'Transfer your data between devices',
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              leading: _iconBox(Icons.backup_outlined, a11y),
              title: Text(
                'Backup & Restore',
                style: TextStyle(
                  color: a11y.primaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'Export, import, sync & wipe your data',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
              trailing: Icon(Icons.chevron_right, color: a11y.secondaryText),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BackupRestorePage()),
              ),
            ),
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
                Text(
                  'HiveMind/Multiplicity - Project Nihility',
                  style: TextStyle(
                    color: a11y.primaryColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Version 1.2 - Beta',
                  style: TextStyle(color: a11y.secondaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fully offline plural app, total privacy and no telemetry.',
                  style: TextStyle(color: a11y.secondaryText),
                ),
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

  Widget _sectionHeader(
    String title,
    AccessibilityService a11y, {
    String? subtitle,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: TextStyle(
          color: a11y.primaryColor,
          fontWeight: FontWeight.w800,
          fontSize: 13,
          letterSpacing: 1.2,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(color: a11y.secondaryText, fontSize: 12),
        ),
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
