import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/accessibility_service.dart';

class NavigationSettingsPage extends StatelessWidget {
  const NavigationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(title: const Text('Navigation')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            decoration: BoxDecoration(
              color: a11y.cardBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SwitchListTile(
              title: Text(
                'Open menu on back press',
                style: TextStyle(
                  color: a11y.primaryText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'First back press opens the More menu instead of closing '
                'the app. Press back again to exit.',
                style: TextStyle(color: a11y.secondaryText, fontSize: 12),
              ),
              value: a11y.backOpensMenu,
              onChanged: a11y.setBackOpensMenu,
              activeThumbColor: a11y.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Page name customization will be added here in a future update.',
              style: TextStyle(color: a11y.secondaryText, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
