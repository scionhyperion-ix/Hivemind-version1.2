import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/accessibility_service.dart';

// ══════════════════════════════════════════════════════════════════════════════
// Accent Colour Picker — theme colour choice.
// Limited to the 10 fixed presets in kAccentPresets. No custom/arbitrary
// colour is offered here on purpose: this picker controls the app-wide
// theme (nav, buttons, highlights everywhere), and an unrestricted colour
// wheel makes it easy to land on a low-contrast combination that hurts
// readability. Per-item colours (alter tags, subsystem colours, relationship
// groups) are a separate feature and still use the free colour picker in
// widgets/colour_picker.dart — that one is unaffected by this change.
// ══════════════════════════════════════════════════════════════════════════════

class AccentColourPicker extends StatelessWidget {
  const AccentColourPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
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
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: a11y.accentColour.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.palette_outlined,
                    color: a11y.accentColour, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Theme Colour',
                        style: TextStyle(
                            color: a11y.primaryText,
                            fontWeight: FontWeight.w700,
                            fontSize: 15)),
                    Text(
                      _colourName(a11y.accentColour),
                      style: TextStyle(
                          color: a11y.secondaryText, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: a11y.primaryColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: a11y.primaryColor),
                ),
                child: Text('Preview',
                    style: TextStyle(
                        color: a11y.primaryColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ...kAccentPresets.map((preset) {
                final (label, colour) = preset;
                final isSelected =
                    a11y.accentColour.toARGB32() == colour.toARGB32();
                return GestureDetector(
                  onTap: () => a11y.setAccentColour(colour),
                  child: Tooltip(
                    message: label,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colour,
                        shape: BoxShape.circle,
                        border: isSelected
                            ? Border.all(color: Colors.white, width: 3)
                            : Border.all(
                                color: Colors.white.withValues(alpha: 0.15),
                                width: 1),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: colour.withValues(alpha: 0.6),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                )
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 20)
                          : null,
                    ),
                  ),
                );
              }),
            ],
          ),
        ],
      ),
    );
  }

  String _colourName(Color c) {
    for (final (label, colour) in kAccentPresets) {
      if (colour.toARGB32() == c.toARGB32()) return label;
    }
    // Shouldn't happen once AccessibilityService sanitizes on load, but
    // fall back gracefully for any pre-existing custom colour on disk.
    return 'Custom';
  }
}
