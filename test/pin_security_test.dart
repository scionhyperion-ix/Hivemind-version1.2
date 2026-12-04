import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/digests/sha256.dart';
import 'package:provider/provider.dart';
import 'package:multiplicity/services/accessibility_service.dart';
import 'package:multiplicity/services/pin_service.dart';
import 'package:multiplicity/widgets/app_lock_wrapper.dart';

class ControlledPin extends PinService {
  Completer<bool>? loading;
  bool enabled = true;
  bool fail = false;
  @override
  Future<bool> isLockEnabled() async {
    if (fail) throw StateError('Storage unavailable');
    return loading == null ? enabled : loading!.future;
  }

  @override
  Future<int> getTimeout() async => 0;
  @override
  Future<bool> verifyPin(String pin) async => pin == '123456';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('current PIN is required to change or disable the lock', () async {
    final service = PinService();
    await service.setPin('123456');
    expect(await service.isLockEnabled(), true);
    await expectLater(service.setPin('654321'), throwsA(isA<PinException>()));
    await expectLater(
      service.clearPin(pin: '000000'),
      throwsA(isA<PinException>()),
    );
    expect(await service.verifyPin('123456'), true);
    await service.setPin('654321', currentPin: '123456');
    expect(await service.verifyPin('123456'), false);
    await service.clearPin(pin: '654321');
    expect(await service.isLockEnabled(), false);
  });

  test('old PIN hashes migrate only after successful verification', () async {
    const salt = 'legacy-salt';
    final hash = base64Encode(
      SHA256Digest().process(Uint8List.fromList(utf8.encode('${salt}123456'))),
    );
    FlutterSecureStorage.setMockInitialValues({
      'app_pin_salt': salt,
      'app_pin_hash': hash,
      'app_lock_enabled': 'true',
    });
    final service = PinService();
    expect(await service.verifyPin('000000'), false);
    expect(
      await const FlutterSecureStorage().read(key: 'app_pin_credential_v2'),
      null,
    );
    expect(await service.verifyPin('123456'), true);
    expect(
      await const FlutterSecureStorage().read(key: 'app_pin_credential_v2'),
      isNotNull,
    );
  });

  test('failed attempt delay survives a new service instance', () async {
    var now = DateTime.utc(2026);
    final service = PinService(now: () => now);
    await service.setPin('123456');
    for (var i = 0; i < 5; i++) {
      expect(await service.verifyPin('000000'), false);
    }
    final restarted = PinService(now: () => now);
    await expectLater(
      restarted.verifyPin('123456'),
      throwsA(isA<PinException>()),
    );
    now = now.add(const Duration(seconds: 31));
    expect(await restarted.verifyPin('123456'), true);
  });

  Future<void> app(WidgetTester tester, ControlledPin pin) async {
    tester.view.resetPhysicalSize();
    await tester.binding.setSurfaceSize(const Size(420, 950));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: AccessibilityService.instance,
        child: MaterialApp(
          builder: (context, child) =>
              AppLockWrapper(pinService: pin, child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const Scaffold(body: Text('Private nested screen')),
                  ),
                ),
                child: const Text('Private home'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'startup stays hidden until secure storage resolves and fails closed',
    (tester) async {
      final pin = ControlledPin()..loading = Completer<bool>();
      await app(tester, pin);
      expect(find.text('Private home'), findsNothing);
      pin.loading!.completeError(StateError('Storage unavailable'));
      await tester.pumpAndSettle();
      expect(find.text('Private home'), findsNothing);
      expect(find.text('Unable to read the app lock.'), findsOneWidget);
      pin.loading = null;
      pin.enabled = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Private home'), findsOneWidget);
    },
  );

  testWidgets(
    'forgot PIN cannot bypass lock and resume protects nested routes',
    (tester) async {
      final pin = ControlledPin();
      await app(tester, pin);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forgot PIN?'));
      await tester.pumpAndSettle();
      expect(find.text('Reset PIN'), findsNothing);
      expect(find.text('Private home'), findsNothing);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      for (final digit in ['1', '2', '3', '4', '5', '6']) {
        await tester.tap(find.text(digit));
      }
      await tester.pumpAndSettle();
      await tester.tap(find.text('Private home'));
      await tester.pumpAndSettle();
      expect(find.text('Private nested screen'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.text('Private nested screen'), findsNothing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Private nested screen'), findsNothing);
      expect(find.text('Enter your PIN'), findsOneWidget);
      for (final digit in ['1', '2', '3', '4', '5', '6']) {
        await tester.tap(find.text(digit));
      }
      await tester.pumpAndSettle();
      expect(find.text('Private nested screen'), findsOneWidget);
    },
  );
  testWidgets(
    'PIN controls remain reachable on a small screen with large text',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final pin = ControlledPin();
      await app(tester, pin);
      await tester.binding.setSurfaceSize(const Size(320, 480));
      await tester.pumpAndSettle();
      expect(tester.takeException(), null);
      await tester.ensureVisible(find.text('Forgot PIN?'));
      await tester.tap(find.text('Forgot PIN?'));
      await tester.pumpAndSettle();
      expect(find.text('Close'), findsOneWidget);
      expect(tester.takeException(), null);
    },
  );
}
