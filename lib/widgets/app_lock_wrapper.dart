import 'package:flutter/material.dart';
import '../services/pin_service.dart';
import '../views/pin_lock_screen.dart';

class AppLockWrapper extends StatefulWidget {
  final Widget child;
  final PinService? pinService;
  const AppLockWrapper({super.key, required this.child, this.pinService});

  @override
  State<AppLockWrapper> createState() => _AppLockWrapperState();
}

class _AppLockWrapperState extends State<AppLockWrapper>
    with WidgetsBindingObserver {
  PinService get _pin => widget.pinService ?? PinService.instance;
  bool _checking = true;
  bool _locked = true;
  bool _enabled = true;
  bool _obscured = false;
  bool _failed = false;
  int _revision = 0;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pin.addListener(_refresh);
    _load(initial: true);
  }

  @override
  void dispose() {
    _revision++;
    _pin.removeListener(_refresh);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _refresh() => _load();

  Future<void> _load({bool initial = false}) async {
    final revision = ++_revision;
    if (mounted) {
      setState(() {
        _checking = true;
        _failed = false;
      });
    }
    try {
      final enabled = await _pin.isLockEnabled();
      if (!mounted || revision != _revision) return;
      setState(() {
        _enabled = enabled;
        if (initial || !enabled) _locked = enabled;
        _checking = false;
      });
    } catch (_) {
      if (!mounted || revision != _revision) return;
      setState(() {
        _checking = false;
        _failed = true;
        _locked = true;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _backgroundedAt ??= DateTime.now();
      _revision++;
      setState(() => _obscured = true);
      return;
    }
    _resume();
  }

  Future<void> _resume() async {
    final revision = ++_revision;
    final backgrounded = _backgroundedAt;
    try {
      final enabled = await _pin.isLockEnabled();
      final timeout = await _pin.getTimeout();
      if (!mounted || revision != _revision) return;
      setState(() {
        _enabled = enabled;
        _locked =
            enabled &&
            (_locked ||
                (backgrounded != null &&
                    (DateTime.now().difference(backgrounded).isNegative ||
                        DateTime.now().difference(backgrounded) >=
                            Duration(minutes: timeout))));
        _backgroundedAt = null;
        _obscured = false;
        _checking = false;
        _failed = false;
      });
    } catch (_) {
      if (!mounted || revision != _revision) return;
      setState(() {
        _obscured = false;
        _checking = false;
        _failed = true;
        _locked = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final blocked = _checking || _obscured || _failed || (_enabled && _locked);
    return Stack(
      children: [
        Offstage(
          offstage: blocked,
          child: ExcludeFocus(
            excluding: blocked,
            child: TickerMode(enabled: !blocked, child: widget.child),
          ),
        ),
        if (blocked)
          Positioned.fill(
            child: HeroControllerScope.none(
              child: Navigator(
                key: ValueKey((_checking, _obscured, _failed)),
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => _checking || _obscured
                      ? const Scaffold(
                          body: Center(child: CircularProgressIndicator()),
                        )
                      : _failed
                      ? Scaffold(
                          body: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('Unable to read the app lock.'),
                                TextButton(
                                  onPressed: () => _load(initial: true),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : PinLockScreen(
                          pinService: _pin,
                          onUnlocked: () {
                            if (mounted &&
                                !_obscured &&
                                !_checking &&
                                !_failed) {
                              setState(() => _locked = false);
                            }
                          },
                        ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
