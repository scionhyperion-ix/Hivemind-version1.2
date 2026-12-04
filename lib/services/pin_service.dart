import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pointycastle/export.dart';

String _derivePin(List<String> input) {
  final derivation = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
    ..init(Pbkdf2Parameters(base64Decode(input[1]), 210000, 32));
  return base64Encode(
    derivation.process(Uint8List.fromList(utf8.encode(input[0]))),
  );
}

class PinService extends ChangeNotifier {
  static final PinService instance = PinService();
  PinService({FlutterSecureStorage? storage, DateTime Function()? now})
    : _storage = storage ?? const FlutterSecureStorage(),
      _now = now ?? DateTime.now;

  final FlutterSecureStorage _storage;
  final DateTime Function() _now;
  bool _verifying = false;
  static const _credential = 'app_pin_credential_v2';
  static const _attempts = 'app_pin_attempts_v2';

  bool _equals(String a, String b) {
    if (a.length != b.length) return false;
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return difference == 0;
  }

  Future<void> setPin(String pin, {String? currentPin}) async {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      throw const PinException('Use exactly six digits.');
    }
    if (await isLockEnabled()) {
      if (currentPin == null || !await verifyPin(currentPin)) {
        throw const PinException('Enter the current PIN to change it.');
      }
    }
    await _save(pin);
    notifyListeners();
  }

  Future<void> _save(String pin) async {
    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    final hash = await compute(_derivePin, [pin, salt]);
    await _storage.write(
      key: _credential,
      value: jsonEncode({'salt': salt, 'hash': hash}),
    );
  }

  Future<bool> verifyPin(String pin) async {
    if (_verifying) {
      throw const PinException('Please wait for the current check.');
    }
    _verifying = true;
    try {
      final savedAttempts = await _storage.read(key: _attempts);
      final attempts = savedAttempts == null
          ? <String, dynamic>{'count': 0, 'until': 0}
          : jsonDecode(savedAttempts) as Map<String, dynamic>;
      final remaining =
          (attempts['until'] as int) - _now().millisecondsSinceEpoch;
      if (remaining > 0) {
        throw PinException(
          'Too many attempts. Try again in ${(remaining / 1000).ceil()} seconds.',
        );
      }
      final record = await _storage.read(key: _credential);
      bool valid = false;
      if (record != null) {
        final data = jsonDecode(record) as Map<String, dynamic>;
        final salt = data['salt'] as String;
        if (base64Decode(salt).length != 16) throw const FormatException();
        valid = _equals(
          await compute(_derivePin, [pin, salt]),
          data['hash'] as String,
        );
      } else {
        final salt = await _storage.read(key: 'app_pin_salt');
        final hash = await _storage.read(key: 'app_pin_hash');
        if (salt != null && hash != null) {
          valid = _equals(
            base64Encode(
              SHA256Digest().process(
                Uint8List.fromList(utf8.encode(salt + pin)),
              ),
            ),
            hash,
          );
        }
      }
      if (valid) {
        if (record == null) await _save(pin);
        await _storage.delete(key: _attempts);
      } else {
        final count = (attempts['count'] as int) + 1;
        final delay = count < 5
            ? 0
            : min(900, 30 * pow(2, min(count - 5, 5)).toInt());
        await _storage.write(
          key: _attempts,
          value: jsonEncode({
            'count': count,
            'until': _now().millisecondsSinceEpoch + delay * 1000,
          }),
        );
      }
      return valid;
    } on PinException {
      rethrow;
    } catch (_) {
      throw const PinException(
        'Unable to read the app lock. Please try again.',
      );
    } finally {
      _verifying = false;
    }
  }

  Future<void> clearPin({required String pin}) async {
    if (!await verifyPin(pin)) throw const PinException('Incorrect PIN.');
    await resetAfterWipe();
  }

  Future<void> resetAfterWipe() async {
    for (final key in [
      'app_pin_hash',
      'app_pin_salt',
      'app_lock_enabled',
      'app_lock_timeout_minutes',
      _attempts,
      _credential,
    ]) {
      await _storage.delete(key: key);
    }
    notifyListeners();
  }

  Future<bool> isLockEnabled() async =>
      await _storage.read(key: _credential) != null ||
      await _storage.read(key: 'app_pin_hash') != null ||
      await _storage.read(key: 'app_lock_enabled') == 'true';

  Future<int> getTimeout() async {
    final value = int.tryParse(
      await _storage.read(key: 'app_lock_timeout_minutes') ?? '',
    );
    return (value ?? 5).clamp(0, 15);
  }

  Future<void> setTimeout(int minutes) async {
    if (minutes < 0 || minutes > 15) throw ArgumentError.value(minutes);
    await _storage.write(key: 'app_lock_timeout_minutes', value: '$minutes');
  }
}

class PinException implements Exception {
  final String message;
  const PinException(this.message);
  @override
  String toString() => message;
}
