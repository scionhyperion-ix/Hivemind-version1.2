import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum FontSize { small, medium, large }

const kAccentPresets = <(String, Color)>[
  ('Violet', Color(0xFF9B59B6)),
  ('Indigo', Color(0xFF5C6BC0)),
  ('Sky', Color(0xFF0288D1)),
  ('Teal', Color(0xFF00897B)),
  ('Sage', Color(0xFF7CB342)),
  ('Sunset', Color(0xFFF4511E)),
  ('Rose', Color(0xFFE91E63)),
  ('Gold', Color(0xFFF9A825)),
  ('Slate', Color(0xFF546E7A)),
  ('Crimson', Color(0xFFC62828)),
];

class AccessibilityService extends ChangeNotifier {
  static final AccessibilityService instance = AccessibilityService._();
  AccessibilityService._();

  static const _keyFontSize = 'a11y_font_size';
  static const _keyOpenDyslexic = 'a11y_open_dyslexic';
  static const _keyHighContrast = 'a11y_high_contrast';
  static const _keyAccentColour = 'a11y_accent_colour';
  static const _keyDarkMode = 'a11y_dark_mode';
  static const _keyReducedMotion = 'a11y_reduced_motion';
  static const _keyHideSubsystemMembers = 'a11y_hide_subsystem_members';
  static const _keyBackOpensMenu = 'a11y_back_opens_menu';

  FontSize _fontSize = FontSize.medium;
  bool _openDyslexic = false;
  bool _highContrast = false;
  bool _darkMode = true;
  bool _reducedMotion = false;
  bool _hideSubsystemMembers = false;
  bool _backOpensMenu = false;
  Color _accentColour = const Color(0xFF9B59B6);

  FontSize get fontSize => _fontSize;
  bool get openDyslexic => _openDyslexic;
  bool get highContrast => _highContrast;
  bool get darkMode => _darkMode;
  bool get reducedMotion => _reducedMotion;
  bool get hideSubsystemMembers => _hideSubsystemMembers;
  bool get backOpensMenu => _backOpensMenu;
  Color get accentColour => _accentColour;

  Duration anime([Duration d = const Duration(milliseconds: 200)]) =>
      _reducedMotion ? Duration.zero : d;

  double get textScaleFactor {
    final base = switch (_fontSize) {
      FontSize.small => 0.85,
      FontSize.medium => 1.0,
      FontSize.large => _openDyslexic ? 1.05 : 1.2,
    };
    return _openDyslexic ? base * 0.85 : base;
  }

  String get fontFamily => _openDyslexic ? 'OpenDyslexic' : 'Nunito';

  Color get primaryColor {
    if (_highContrast && _darkMode) {
      return _lighten(_accentColour, 0.30);
    }
    if (_highContrast && !_darkMode) {
      return _darken(_accentColour, 0.30);
    }
    if (!_darkMode) {
      return _darken(_accentColour, 0.15);
    }
    return _accentColour;
  }

  Color get onPrimaryColor => onColor(primaryColor);

  Color onColor(Color bg) {
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    final whiteContrast = _contrastRatio(bg, white);
    final blackContrast = _contrastRatio(bg, black);
    return whiteContrast >= blackContrast ? white : black;
  }

  double _contrastRatio(Color a, Color b) {
    final la = a.computeLuminance();
    final lb = b.computeLuminance();
    final lighter = la > lb ? la : lb;
    final darker = la > lb ? lb : la;
    return (lighter + 0.05) / (darker + 0.05);
  }

  Color get accentText {
    if (_highContrast && _darkMode) {
      return _lighten(_accentColour, 0.25);
    }
    if (_highContrast && !_darkMode) {
      return _darken(_accentColour, 0.35);
    }
    if (!_darkMode) {
      return _darken(_accentColour, 0.20);
    }
    return _lighten(_accentColour, 0.05);
  }

  ColorScheme get colorScheme {
    final primary = primaryColor;
    if (_highContrast && _darkMode) {
      return ColorScheme.dark(
        primary: primary,
        surface: const Color(0xFF000000), // pure black surface
        onSurface: const Color(0xFFFFFFFF), // pure white text
        onPrimary: const Color(0xFF000000),
      );
    }
    if (_highContrast && !_darkMode) {
      return ColorScheme.light(
        primary: primary,
        surface: const Color(0xFFFFFFFF), // pure white surface
        onSurface: const Color(0xFF000000), // pure black text
        onPrimary: const Color(0xFFFFFFFF),
      );
    }
    if (!_darkMode) {
      return ColorScheme.light(
        primary: primary,
        surface: const Color(0xFFF5F5FA),
        onSurface: const Color(0xFF1A1A2E),
        onPrimary: const Color(0xFF000000),
      );
    }
    return ColorScheme.dark(primary: primary, surface: const Color(0xFF1E1E2E));
  }

  Color get scaffoldBackground {
    if (_highContrast && _darkMode) {
      return const Color(0xFF000000);
    } // pure black
    if (_highContrast && !_darkMode) {
      return const Color(0xFFFFFFFF);
    } // pure white
    if (!_darkMode) {
      return const Color(0xFFF0F0F8);
    }
    return const Color(0xFF121212);
  }

  Color get cardBackground {
    if (_highContrast && _darkMode) {
      return const Color(0xFF0A0A0A);
    } // near-pure black
    if (_highContrast && !_darkMode) {
      return const Color(0xFFFFFFFF);
    } // pure white
    if (!_darkMode) {
      return const Color(0xFFFFFFFF);
    }
    return const Color(0xFF1E1E2E);
  }

  Color get cardBackground2 {
    if (_highContrast && _darkMode) {
      return const Color(0xFF050508);
    } // deeper black
    if (_highContrast && !_darkMode) {
      return const Color(0xFFF2F2F2);
    } // near-white
    if (!_darkMode) {
      return const Color(0xFFEAEAF4);
    }
    return const Color(0xFF1A1A2E);
  }

  Color get cardBackground3 {
    if (_highContrast && _darkMode) {
      return const Color(0xFF0F0F18);
    }
    if (_highContrast && !_darkMode) {
      return const Color(0xFFE8E8F0);
    }
    if (!_darkMode) {
      return const Color(0xFFF5F5FF);
    }
    return const Color(0xFF2A2A3E);
  }

  Color get primaryText {
    if (_highContrast && _darkMode) {
      return const Color(0xFFFFFFFF);
    } // pure white
    if (_highContrast && !_darkMode) {
      return const Color(0xFF000000);
    } // pure black
    if (!_darkMode) {
      return const Color(0xFF1A1A2E);
    }
    return const Color(0xFFF0E6FF);
  }

  Color get secondaryText {
    if (_highContrast && _darkMode) {
      return const Color(0xFFEEEEEE);
    } // very light grey
    if (_highContrast && !_darkMode) {
      return const Color(0xFF111111);
    } // very dark grey
    if (!_darkMode) {
      return const Color(0xFF666680);
    }
    return const Color(0xFF888888);
  }

  Color get dividerColor {
    if (_highContrast && _darkMode) {
      return const Color(0xFF666666);
    } // visible mid-grey on black
    if (_highContrast && !_darkMode) {
      return const Color(0xFF333333);
    } // dark line on white
    if (!_darkMode) {
      return const Color(0xFFDDDDEE);
    }
    return const Color(0xFF2A2A3E);
  }

  Color get inputFill {
    if (_highContrast && _darkMode) {
      return const Color(0xFF111111);
    } // very dark
    if (_highContrast && !_darkMode) {
      return const Color(0xFFFFFFFF);
    } // pure white
    if (!_darkMode) {
      return const Color(0xFFEEEEF8);
    }
    return const Color(0xFF2A2A3E);
  }

  Color _lighten(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  Color _darken(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _fontSize = FontSize.values[(prefs.getInt(_keyFontSize) ?? 1).clamp(0, 2)];
    _openDyslexic = prefs.getBool(_keyOpenDyslexic) ?? false;
    _highContrast = prefs.getBool(_keyHighContrast) ?? false;
    _darkMode = prefs.getBool(_keyDarkMode) ?? true;
    _reducedMotion = prefs.getBool(_keyReducedMotion) ?? false;
    _hideSubsystemMembers = prefs.getBool(_keyHideSubsystemMembers) ?? false;
    _backOpensMenu = prefs.getBool(_keyBackOpensMenu) ?? false;
    final saved = prefs.getInt(_keyAccentColour);
    _accentColour = kAccentPresets.first.$2;
    if (saved != null) {
      final savedColour = Color(saved);
      final isPreset = kAccentPresets.any(
        (p) => p.$2.toARGB32() == savedColour.toARGB32(),
      );
      _accentColour = isPreset ? savedColour : kAccentPresets.first.$2;
    }
    notifyListeners();
  }

  Future<void> setFontSize(FontSize size) async {
    _fontSize = size;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyFontSize, size.index);
    notifyListeners();
  }

  Future<void> setOpenDyslexic(bool value) async {
    _openDyslexic = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOpenDyslexic, value);
    notifyListeners();
  }

  Future<void> setHighContrast(bool value) async {
    _highContrast = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHighContrast, value);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, value);
    notifyListeners();
  }

  Future<void> setReducedMotion(bool value) async {
    _reducedMotion = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyReducedMotion, value);
    notifyListeners();
  }

  Future<void> setHideSubsystemMembers(bool value) async {
    _hideSubsystemMembers = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyHideSubsystemMembers, value);
    notifyListeners();
  }

  Future<void> setBackOpensMenu(bool value) async {
    _backOpensMenu = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBackOpensMenu, value);
    notifyListeners();
  }

  Future<void> setAccentColour(Color colour) async {
    final isPreset = kAccentPresets.any(
      (p) => p.$2.toARGB32() == colour.toARGB32(),
    );
    if (!isPreset) return;
    _accentColour = colour;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyAccentColour, colour.value);
    notifyListeners();
  }
}
