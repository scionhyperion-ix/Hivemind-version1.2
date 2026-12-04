import 'dart:async';
import 'package:drift/drift.dart' show Expression, OrderingTerm;
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database.dart';
import '../main.dart';

class FrontingNotificationService extends ChangeNotifier {
  static final FrontingNotificationService instance =
      FrontingNotificationService._();
  FrontingNotificationService._();

  static const _keyEnabled = 'fronting_notif_enabled';
  static const int _notificationId = 1001;
  static const Duration _resendInterval = Duration(minutes: 15);

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _enabled = false;
  bool _initialized = false;
  int _revision = 0;
  bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get enabled => _enabled;

  StreamSubscription<List<FrontEntry>>? _sub;
  Timer? _resendTimer;
  String _lastBody = 'Nobody is currently fronting';

  Future<void> suspend() async {
    _enabled = false;
    _stopListening();
    _lastBody = 'Nobody is currently fronting';
    if (_supported) {
      if (!_initialized) {
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          ),
        );
        _initialized = true;
      }
      await _plugin.cancel(id: _notificationId);
    }
  }

  Future<void> init() async {
    await suspend();
    if (!_supported) {
      notifyListeners();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_keyEnabled) ?? false;

    if (_enabled) {
      _startListening();
    }
    notifyListeners();
  }

  Future<bool> _requestPermission() async {
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidImpl == null) return true;
    final granted = await androidImpl.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<bool> setEnabled(bool value) async {
    if (!_supported) return false;
    if (value) {
      final granted = await _requestPermission();
      if (!granted) return false;
    }

    _enabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEnabled, value);

    if (value) {
      _startListening();
    } else {
      _stopListening();
      await _plugin.cancel(id: _notificationId);
    }
    notifyListeners();
    return true;
  }

  void _startListening() {
    _revision++;
    _sub?.cancel();
    _fetchAndShow();
    _sub =
        (db.select(db.frontEntries)
              ..where(
                (f) =>
                    Expression.and([f.systemId.equals(1), f.endTime.isNull()]),
              )
              ..orderBy([(f) => OrderingTerm.desc(f.startTime)]))
            .watch()
            .listen(_onFrontersChanged);

    _startResendTimer();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(_resendInterval, (_) {
      if (!_enabled) return;
      // Re-post the last known body. onlyAlertOnce keeps this silent
      // (no re-buzz/re-alert), it just refreshes visibility if swiped.
      _show(_lastBody);
    });
  }

  Future<void> _fetchAndShow() async {
    final revision = _revision;
    final entries =
        await (db.select(db.frontEntries)
              ..where(
                (f) =>
                    Expression.and([f.systemId.equals(1), f.endTime.isNull()]),
              )
              ..orderBy([(f) => OrderingTerm.desc(f.startTime)]))
            .get();
    if (revision == _revision) await _onFrontersChanged(entries);
  }

  void _stopListening() {
    _revision++;
    _sub?.cancel();
    _sub = null;
    _resendTimer?.cancel();
    _resendTimer = null;
  }

  Future<void> _onFrontersChanged(List<FrontEntry> entries) async {
    final revision = _revision;
    if (!_enabled) return;

    String body;
    if (entries.isEmpty) {
      body = 'Nobody is currently fronting';
    } else {
      final ids = entries.map((e) => e.alterId).toSet().toList();
      final alters = await (db.select(
        db.alters,
      )..where((a) => a.alterId.isIn(ids))).get();
      final namesById = {
        for (final a in alters) a.alterId: a.displayName ?? a.name,
      };
      body = entries.map((e) => namesById[e.alterId] ?? 'Unknown').join(', ');
    }
    if (revision == _revision) await _show(body);
  }

  Future<void> _show(String body) async {
    if (!_enabled || !_supported) return;
    _lastBody = body;
    const androidDetails = AndroidNotificationDetails(
      'fronting_status_v2',
      'Current Fronter',
      channelDescription: 'Shows who is currently fronting',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      showWhen: false,
      onlyAlertOnce: true,
      icon: '@mipmap/ic_launcher',
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(
      id: _notificationId,
      title: 'Currently Fronting',
      body: body,
      notificationDetails: details,
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    _resendTimer?.cancel();
    super.dispose();
  }
}
