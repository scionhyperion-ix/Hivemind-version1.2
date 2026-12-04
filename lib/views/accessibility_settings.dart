import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/accessibility_service.dart';

class AccessibilitySettingsPage extends StatelessWidget {
  const AccessibilitySettingsPage({super.key});

  Widget _iconBox(IconData icon, AccessibilityService a11y) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: a11y.primaryColor.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Icon(icon, color: a11y.primaryColor, size: 18),
  );

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(title: const Text('Accessibility')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                          _iconBox(Icons.format_size_outlined, a11y),
                          const SizedBox(width: 12),
                          Text(
                            'Font Size',
                            style: TextStyle(
                              color: a11y.primaryText,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: FontSize.values.map((size) {
                          final isSelected = a11y.fontSize == size;
                          final label =
                              size.name[0].toUpperCase() +
                              size.name.substring(1);
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => a11y.setFontSize(size),
                              child: Container(
                                margin: EdgeInsets.only(
                                  right: size != FontSize.large ? 8 : 0,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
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
                                        ? a11y.onPrimaryColor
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
                  title: Text(
                    'OpenDyslexic Font',
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    'Easier to read for dyslexic users',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
                  trailing: Switch(
                    value: a11y.openDyslexic,
                    onChanged: a11y.setOpenDyslexic,
                    activeThumbColor: a11y.primaryColor,
                  ),
                ),
                Divider(color: a11y.dividerColor, height: 1, indent: 16),
                ListTile(
                  leading: _iconBox(Icons.contrast_outlined, a11y),
                  title: Text(
                    'High Contrast',
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    'Increases colour contrast for readability',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
                  trailing: Switch(
                    value: a11y.highContrast,
                    onChanged: a11y.setHighContrast,
                    activeThumbColor: a11y.primaryColor,
                  ),
                ),
                Divider(color: a11y.dividerColor, height: 1, indent: 16),
                ListTile(
                  leading: _iconBox(Icons.animation_outlined, a11y),
                  title: Text(
                    'Reduce Motion',
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Text(
                    'Minimises animations and transitions',
                    style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                  ),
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
                  title: Text(
                    'Dark Mode',
                    style: TextStyle(
                      color: a11y.primaryText,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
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
        ],
      ),
    );
  }
}
