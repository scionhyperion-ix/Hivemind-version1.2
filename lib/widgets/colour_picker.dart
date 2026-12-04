import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/accessibility_service.dart';

Future<Color?> showCustomColourPicker(
  BuildContext context, {
  required Color currentColour,
  List<Color> presets = const [],
}) async {
  final a11y = context.read<AccessibilityService>();
  return showModalBottomSheet<Color>(
    context: context,
    backgroundColor: a11y.cardBackground,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) =>
        _ColourPickerSheet(currentColour: currentColour, presets: presets),
  );
}

class _ColourPickerSheet extends StatefulWidget {
  final Color currentColour;
  final List<Color> presets;
  const _ColourPickerSheet({
    required this.currentColour,
    required this.presets,
  });

  @override
  State<_ColourPickerSheet> createState() => _ColourPickerSheetState();
}

class _ColourPickerSheetState extends State<_ColourPickerSheet> {
  late Color _selected;
  late TextEditingController _hexController;
  String _hexError = '';

  late double _hue;
  late double _sat;
  late double _val;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentColour;
    final hsv = HSVColor.fromColor(_selected);
    _hue = hsv.hue;
    _sat = hsv.saturation;
    _val = hsv.value;
    _hexController = TextEditingController(text: _toHex(_selected));
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  String _toHex(Color c) =>
      c.value.toRadixString(16).substring(2).toUpperCase();

  void _updateFromHsv() {
    setState(() {
      _selected = HSVColor.fromAHSV(1.0, _hue, _sat, _val).toColor();
      _hexController.text = _toHex(_selected);
      _hexError = '';
    });
  }

  void _updateFromHex(String hex) {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      try {
        final c = Color(int.parse('FF$clean', radix: 16));
        final hsv = HSVColor.fromColor(c);
        setState(() {
          _selected = c;
          _hue = hsv.hue;
          _sat = hsv.saturation;
          _val = hsv.value;
          _hexError = '';
        });
      } catch (_) {
        setState(() => _hexError = 'Invalid hex');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();

    // Propagate correct brightness so Slider chrome, scrollbars, etc. adapt.
    final isLight = a11y.cardBackground.computeLuminance() > 0.5;
    final brightness = isLight ? Brightness.light : Brightness.dark;

    return Theme(
      data: Theme.of(context).copyWith(
        brightness: brightness,
        colorScheme:
            (isLight ? const ColorScheme.light() : const ColorScheme.dark())
                .copyWith(
                  surface: a11y.cardBackground,
                  onSurface: a11y.primaryText,
                  primary: _selected,
                  onPrimary: Colors.white,
                ),
      ),
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Title ─────────────────────────────────────────────
              Text(
                'Pick a colour',
                style: TextStyle(
                  color: a11y.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),

              // ── Colour preview ────────────────────────────────────
              Container(
                height: 60,
                decoration: BoxDecoration(
                  color: _selected,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: _selected.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Hue slider ────────────────────────────────────────
              _sliderLabel('Hue', a11y),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 12,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 10,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 18,
                  ),
                  trackShape: _HueTrackShape(),
                  thumbColor: Colors.white,
                  overlayColor: Colors.white24,
                ),
                child: Slider(
                  value: _hue,
                  min: 0,
                  max: 360,
                  onChanged: (v) {
                    _hue = v;
                    _updateFromHsv();
                  },
                ),
              ),

              // ── Saturation slider ─────────────────────────────────
              _sliderLabel('Saturation', a11y),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 12,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 10,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 18,
                  ),
                  trackShape: _SatTrackShape(hue: _hue, val: _val),
                  thumbColor: Colors.white,
                  overlayColor: Colors.white24,
                ),
                child: Slider(
                  value: _sat,
                  min: 0,
                  max: 1,
                  onChanged: (v) {
                    _sat = v;
                    _updateFromHsv();
                  },
                ),
              ),

              // ── Brightness slider ─────────────────────────────────
              _sliderLabel('Brightness', a11y),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 12,
                  thumbShape: const RoundSliderThumbShape(
                    enabledThumbRadius: 10,
                  ),
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 18,
                  ),
                  trackShape: _ValTrackShape(hue: _hue, sat: _sat),
                  thumbColor: Colors.white,
                  overlayColor: Colors.white24,
                ),
                child: Slider(
                  value: _val,
                  min: 0,
                  max: 1,
                  onChanged: (v) {
                    _val = v;
                    _updateFromHsv();
                  },
                ),
              ),

              const SizedBox(height: 12),

              // ── Hex input ─────────────────────────────────────────
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _selected,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: a11y.dividerColor),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _hexController,
                      style: TextStyle(
                        color: a11y.primaryText,
                        fontFamily: 'monospace',
                        fontSize: 14,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9a-fA-F#]'),
                        ),
                        LengthLimitingTextInputFormatter(7),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Hex',
                        labelStyle: TextStyle(color: a11y.secondaryText),
                        prefixText: '#',
                        prefixStyle: TextStyle(color: a11y.secondaryText),
                        errorText: _hexError.isEmpty ? null : _hexError,
                        filled: true,
                        fillColor: a11y.cardBackground2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: _selected),
                        ),
                      ),
                      onChanged: _updateFromHex,
                    ),
                  ),
                ],
              ),

              // ── Presets ───────────────────────────────────────────
              if (widget.presets.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Presets',
                  style: TextStyle(color: a11y.secondaryText, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: widget.presets.map((c) {
                    final isSelected = c.value == _selected.value;
                    return GestureDetector(
                      onTap: () {
                        final hsv = HSVColor.fromColor(c);
                        setState(() {
                          _selected = c;
                          _hue = hsv.hue;
                          _sat = hsv.saturation;
                          _val = hsv.value;
                          _hexController.text = _toHex(c);
                          _hexError = '';
                        });
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: a11y.primaryText, width: 3)
                              : Border.all(color: a11y.dividerColor, width: 1),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: c.withValues(alpha: 0.5),
                                    blurRadius: 6,
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: a11y.primaryText.computeLuminance() > 0.5
                                    ? Colors.black
                                    : Colors.white,
                                size: 16,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 24),

              // ── Confirm button ────────────────────────────────────
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, _selected),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selected,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Select Colour',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sliderLabel(String label, AccessibilityService a11y) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: Text(
      label,
      style: TextStyle(color: a11y.secondaryText, fontSize: 11),
    ),
  );
}

// ── Custom gradient track shapes ───────────────────────────────────────────

class _HueTrackShape extends SliderTrackShape {
  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = true,
    bool isDiscrete = false,
  }) {
    final trackHeight = sliderTheme.trackHeight ?? 4;
    final trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    return Rect.fromLTWH(
      offset.dx + 10,
      trackTop,
      parentBox.size.width - 20,
      trackHeight,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = true,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          for (int i = 0; i <= 360; i += 30)
            HSVColor.fromAHSV(1, i.toDouble(), 1, 1).toColor(),
        ],
      ).createShader(rect);
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      paint,
    );
  }
}

class _SatTrackShape extends SliderTrackShape {
  final double hue;
  final double val;
  const _SatTrackShape({required this.hue, required this.val});

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = true,
    bool isDiscrete = false,
  }) {
    final trackHeight = sliderTheme.trackHeight ?? 4;
    final trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    return Rect.fromLTWH(
      offset.dx + 10,
      trackTop,
      parentBox.size.width - 20,
      trackHeight,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = true,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          HSVColor.fromAHSV(1, hue, 0, val).toColor(),
          HSVColor.fromAHSV(1, hue, 1, val).toColor(),
        ],
      ).createShader(rect);
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      paint,
    );
  }
}

class _ValTrackShape extends SliderTrackShape {
  final double hue;
  final double sat;
  const _ValTrackShape({required this.hue, required this.sat});

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = true,
    bool isDiscrete = false,
  }) {
    final trackHeight = sliderTheme.trackHeight ?? 4;
    final trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    return Rect.fromLTWH(
      offset.dx + 10,
      trackTop,
      parentBox.size.width - 20,
      trackHeight,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = true,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [Colors.black, HSVColor.fromAHSV(1, hue, sat, 1).toColor()],
      ).createShader(rect);
    context.canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      paint,
    );
  }
}
