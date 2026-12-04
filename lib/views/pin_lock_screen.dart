import 'package:flutter/material.dart';
import '../services/pin_service.dart';
import '../services/accessibility_service.dart';
import 'package:provider/provider.dart';

class PinLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;
  final ValueChanged<String>? onVerified;
  final PinService? pinService;
  const PinLockScreen({
    super.key,
    required this.onUnlocked,
    this.onVerified,
    this.pinService,
  });

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _entered = '';
  bool _hasError = false;
  bool _isShaking = false;
  bool _busy = false;
  String _error = '';

  void _onDigit(String d) {
    if (_busy || _entered.length >= 6) return;
    setState(() {
      _entered += d;
      _hasError = false;
    });
    if (_entered.length == 6) _submit();
  }

  void _onDelete() {
    if (_busy || _entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  Future<void> _submit() async {
    if (_busy) return;
    final pin = _entered;
    setState(() => _busy = true);
    try {
      final ok = await (widget.pinService ?? PinService.instance).verifyPin(
        pin,
      );
      if (!mounted) return;
      if (ok) {
        widget.onVerified?.call(pin);
        widget.onUnlocked();
        return;
      }
      _error = 'Incorrect PIN. Try again.';
    } catch (error) {
      _error = error is PinException
          ? error.message
          : 'Unable to check the PIN. Please try again.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    setState(() {
      _hasError = true;
      _isShaking = true;
      _entered = '';
    });
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (mounted) setState(() => _isShaking = false);
  }

  void _showResetDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Forgot PIN?'),
        content: const Text(
          'Your PIN cannot be removed from the lock screen. '
          'If you still know it, unlock the app and change it in Settings. '
          'Keep an encrypted backup and its password somewhere safe for recovery on a fresh installation. '
          'Removing app data without a usable backup loses your local data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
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
      appBar: widget.onVerified == null
          ? null
          : AppBar(title: const Text('Confirm your PIN')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const Spacer(flex: 2),

                    Icon(
                      Icons.lock_outline,
                      color: a11y.primaryColor,
                      size: 48,
                    ),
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
                      Text(
                        _error,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 13,
                        ),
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
                        style: TextStyle(
                          color: a11y.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
                      child: Icon(
                        Icons.backspace_outlined,
                        color: a11y.secondaryText,
                        size: 22,
                      ),
                    );
                  }
                  return _PadButton(
                    onTap: () => onDigit(k),
                    a11y: a11y,
                    child: Text(
                      k,
                      style: TextStyle(
                        color: a11y.primaryText,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

Future<String?> requestCurrentPin(BuildContext context) =>
    Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (routeContext) => PinLockScreen(
          onUnlocked: () {},
          onVerified: (pin) => Navigator.pop(routeContext, pin),
        ),
      ),
    );
