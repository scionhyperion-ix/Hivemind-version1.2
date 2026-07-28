import 'package:flutter/material.dart';
import '../services/pin_service.dart';
import '../services/accessibility_service.dart';
import 'package:provider/provider.dart';

class PinLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;
  const PinLockScreen({super.key, required this.onUnlocked});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _entered = '';
  bool _hasError = false;
  bool _isShaking = false;

  void _onDigit(String d) {
    if (_entered.length >= 6) return;
    setState(() {
      _entered += d;
      _hasError = false;
    });
    if (_entered.length == 6) _submit();
  }

  void _onDelete() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  Future<void> _submit() async {
    final ok = await PinService.instance.verifyPin(_entered);
    if (ok) {
      widget.onUnlocked();
    } else {
      setState(() {
        _hasError = true;
        _isShaking = true;
        _entered = '';
      });
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) setState(() => _isShaking = false);
    }
  }

  void _showResetDialog() {
    final a11y = context.watch<AccessibilityService>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: a11y.cardBackground,
        title: Text('Reset App Lock',
            style: TextStyle(color: a11y.primaryText)),
        content: Text(
          'This will disable your PIN lock. You can set a new one in Settings.',
          style: TextStyle(color: a11y.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(color: a11y.secondaryText)),
          ),
          TextButton(
            onPressed: () async {
              await PinService.instance.clearPin();
              if (mounted) {
                Navigator.pop(context);
                widget.onUnlocked();
              }
            },
            child: Text('Reset PIN',
                style: TextStyle(color: a11y.primaryColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 2),

            Icon(Icons.lock_outline,
                color: a11y.primaryColor, size: 48),
            const SizedBox(height: 16),
            Text(
              'HiveMind/Multiplicity',
              style: TextStyle(
                color: a11y.primaryColor,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Enter your PIN',
              style: TextStyle(color: a11y.secondaryText, fontSize: 15),
            ),

            const SizedBox(height: 40),

            // PIN dots
            AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              transform: _isShaking
                  ? (Matrix4.translationValues(8, 0, 0))
                  : Matrix4.identity(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (i) {
                  final filled = i < _entered.length;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled
                          ? (_hasError
                              ? Colors.redAccent
                              : a11y.primaryColor)
                          : a11y.cardBackground2,
                      border: Border.all(
                        color: filled
                            ? Colors.transparent
                            : a11y.dividerColor,
                        width: 1.5,
                      ),
                    ),
                  );
                }),
              ),
            ),

            if (_hasError) ...[
              const SizedBox(height: 12),
              const Text(
                'Incorrect PIN. Try again.',
                style: TextStyle(color: Colors.redAccent, fontSize: 13),
              ),
            ],

            const Spacer(flex: 2),

            // Numpad
            _Numpad(onDigit: _onDigit, onDelete: _onDelete),

            const SizedBox(height: 24),

            // Forgot PIN
            TextButton(
              onPressed: _showResetDialog,
              child: Text(
                'Forgot PIN?',
                style: TextStyle(color: a11y.secondaryText, fontSize: 13),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Numpad ─────────────────────────────────────────────────────────────────

class _Numpad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onDelete;

  const _Numpad({required this.onDigit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'del'],
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: keys.map((row) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: row.map((k) {
                  if (k.isEmpty) return const SizedBox(width: 72, height: 72);
                  if (k == 'del') {
                    return _PadButton(
                      onTap: onDelete,
                      a11y: a11y,
                      child: Icon(Icons.backspace_outlined,
                          color: a11y.secondaryText, size: 22),
                    );
                  }
                  return _PadButton(
                    onTap: () => onDigit(k),
                    a11y: a11y,
                    child: Text(k,
                        style: TextStyle(
                            color: a11y.primaryText,
                            fontSize: 24,
                            fontWeight: FontWeight.w600)),
                  );
                }).toList(),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _PadButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final AccessibilityService a11y;

  const _PadButton({
    required this.child,
    required this.onTap,
    required this.a11y,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        margin: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: a11y.cardBackground,
          border: Border.all(color: a11y.cardBackground2, width: 1.5),
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}