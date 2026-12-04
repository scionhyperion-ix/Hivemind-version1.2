import 'package:flutter/material.dart';
import '../services/pin_service.dart';
import '../services/accessibility_service.dart';
import 'package:provider/provider.dart';

enum PinSetupMode { create, change }

class PinSetupScreen extends StatefulWidget {
  final PinSetupMode mode;
  final VoidCallback? onComplete;

  const PinSetupScreen({
    super.key,
    this.mode = PinSetupMode.create,
    this.onComplete,
  });

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  _SetupStep _step = _SetupStep.enterCurrent;
  String _entered = '';
  String _firstPin = '';
  String? _currentPin;
  bool _busy = false;
  bool _hasError = false;
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    if (widget.mode == PinSetupMode.create) {
      _step = _SetupStep.enterNew;
    }
  }

  String get _title {
    switch (_step) {
      case _SetupStep.enterCurrent:
        return 'Enter current PIN';
      case _SetupStep.enterNew:
        return 'Enter new PIN';
      case _SetupStep.confirmNew:
        return 'Confirm new PIN';
    }
  }

  void _onDigit(String d) {
    if (_busy || _entered.length >= 6) return;
    setState(() {
      _entered += d;
      _hasError = false;
    });
    if (_entered.length == 6) _advance();
  }

  void _onDelete() {
    if (_busy || _entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  Future<void> _advance() async {
    if (_busy) return;
    setState(() => _busy = true);
    final a11y = context.read<AccessibilityService>();
    try {
      switch (_step) {
        case _SetupStep.enterCurrent:
          final ok = await PinService.instance.verifyPin(_entered);
          if (!mounted) return;
          if (ok) {
            _currentPin = _entered;
            setState(() {
              _step = _SetupStep.enterNew;
              _entered = '';
            });
          } else {
            setState(() {
              _hasError = true;
              _errorMsg = 'Incorrect PIN. Try again.';
              _entered = '';
            });
          }
          break;

        case _SetupStep.enterNew:
          setState(() {
            _firstPin = _entered;
            _step = _SetupStep.confirmNew;
            _entered = '';
          });
          break;

        case _SetupStep.confirmNew:
          if (_entered == _firstPin) {
            await PinService.instance.setPin(_entered, currentPin: _currentPin);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('PIN saved successfully!'),
                  backgroundColor: a11y.primaryColor,
                ),
              );
              widget.onComplete?.call();
              if (Navigator.canPop(context)) Navigator.pop(context);
            }
          } else {
            setState(() {
              _hasError = true;
              _errorMsg = 'PINs don\'t match. Try again.';
              _firstPin = '';
              _step = _SetupStep.enterNew;
              _entered = '';
            });
          }
          break;
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMsg = error is PinException
              ? error.message
              : 'Unable to save the PIN. Please try again.';
          _entered = '';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = context.watch<AccessibilityService>();
    return Scaffold(
      backgroundColor: a11y.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: a11y.cardBackground,
        title: Text(
          widget.mode == PinSetupMode.create ? 'Set Up PIN' : 'Change PIN',
          style: TextStyle(
            color: a11y.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
        iconTheme: IconThemeData(color: a11y.primaryColor),
      ),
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
                      size: 44,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _title,
                      style: TextStyle(color: a11y.secondaryText, fontSize: 16),
                    ),

                    const SizedBox(height: 40),

                    // PIN dots
                    Row(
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

                    if (_hasError) ...[
                      const SizedBox(height: 12),
                      Text(
                        _errorMsg,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 13,
                        ),
                      ),
                    ],

                    const Spacer(flex: 2),

                    // Numpad
                    _Numpad(onDigit: _onDigit, onDelete: _onDelete),

                    const SizedBox(height: 48),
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

enum _SetupStep { enterCurrent, enterNew, confirmNew }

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
