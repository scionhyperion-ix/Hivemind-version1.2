import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PageName {
  final String key;
  final String defaultLabel;
  const PageName({required this.key, required this.defaultLabel});
}

class PageNamesService extends ChangeNotifier {
  PageNamesService._();
  static final instance = PageNamesService._();

  static const _prefix = 'page_name_';

  static const List<PageName> pages = [
    PageName(key: 'dashboard',  defaultLabel: 'Dashboard'),
    PageName(key: 'members',    defaultLabel: 'Members'),
    PageName(key: 'fronting',   defaultLabel: 'Fronting'),
    PageName(key: 'journal',    defaultLabel: 'Journal'),
    PageName(key: 'analytics',  defaultLabel: 'Analytics'),
    PageName(key: 'stats',      defaultLabel: 'Stats'),
    PageName(key: 'inner_chat', defaultLabel: 'Inner Chat'),
    PageName(key: 'settings',   defaultLabel: 'Settings'),
  ];

  final Map<int, String> _labels = {};

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    for (int i = 0; i < pages.length; i++) {
      _labels[i] =
          prefs.getString('$_prefix${pages[i].key}') ?? pages[i].defaultLabel;
    }
    notifyListeners();
  }

  String labelAt(int index) =>
      _labels[index] ?? pages[index].defaultLabel;

  /// Persist a new label for page at [index].
  Future<void> setLabel(int index, String newLabel) async {
    final trimmed = newLabel.trim();
    if (trimmed.isEmpty) return;
    _labels[index] = trimmed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix${pages[index].key}', trimmed);
    notifyListeners();
  }

  Future<void> resetLabel(int index) async {
    _labels[index] = pages[index].defaultLabel;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix${pages[index].key}');
    notifyListeners();
  }

  Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    for (int i = 0; i < pages.length; i++) {
      _labels[i] = pages[i].defaultLabel;
      await prefs.remove('$_prefix${pages[i].key}');
    }
    notifyListeners();
  }
}
