import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pointycastle/export.dart';

class PinService {
  static final PinService instance = PinService._();
  PinService._();

  final _storage = const FlutterSecureStorage();

  static const _keyPinHash = 'app_pin_hash';
  static const _keySalt = 'app_pin_salt';
  static const _keyEnabled = 'app_lock_enabled';
  static const _keyTimeout = 'app_lock_timeout_minutes';

  Future<void> _write(String key, String value) =>
      _storage.write(key: key, value: value);

  Future<String?> _read(String key) => _storage.read(key: key);

  Future<void> _delete(String key) => _storage.delete(key: key);

  String _randomSalt() {
    final random = Random.secure();
    final bytes = Uint8List.fromList(List.generate(16, (_) => random.nextInt(256)));
    return base64Encode(bytes);
  }

  String _hash(String pin, String salt) {
    final digest = SHA256Digest();
    final input = Uint8List.fromList(utf8.encode(salt + pin));
    final output = Uint8List(32);
    digest.update(input, 0, input.length);
    digest.doFinal(output, 0);
    return base64Encode(output);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var result = 0;
    for (var i = 0; i < a.length; i++) {
      result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return result == 0;
  }

  // ── PIN setup ──────────────────────────────────────────────

  Future<void> setPin(String pin) async {
    final salt = _randomSalt();
    final hash = _hash(pin, salt);
    await _write(_keySalt, salt);
    await _write(_keyPinHash, hash);
    await _write(_keyEnabled, 'true');
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _read(_keySalt);
    final storedHash = await _read(_keyPinHash);
    if (salt == null || storedHash == null) return false;
    final candidateHash = _hash(pin, salt);
    return _constantTimeEquals(candidateHash, storedHash);
  }

  Future<void> clearPin() async {
    await _delete(_keyPinHash);
    await _delete(_keySalt);
    await _write(_keyEnabled, 'false');
  }

  // ── Lock enabled state ─────────────────────────────────────

  Future<bool> isLockEnabled() async {
    final val = await _read(_keyEnabled);
    return val == 'true';
  }

  // ── Background timeout ─────────────────────────────────────

  Future<int> getTimeout() async {
    final val = await _read(_keyTimeout);
    return int.tryParse(val ?? '') ?? 5;
  }

  Future<void> setTimeout(int minutes) async {
    await _write(_keyTimeout, minutes.toString());
  }
}
