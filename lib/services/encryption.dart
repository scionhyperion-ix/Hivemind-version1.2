import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pointycastle/export.dart';
import '../database/database.dart';

class EncryptionService {
  static EncryptionService? _instance;
  static EncryptionService get instance => _instance ??= EncryptionService._();
  EncryptionService._();
  EncryptionService.withKey(Uint8List key) : _key = Uint8List.fromList(key) {
    if (key.length != 32) throw ArgumentError.value(key.length);
  }

  static const _storage = FlutterSecureStorage();
  static const _keyStorageKey = 'journal_encryption_key_v2';
  static const _migrationFlagKey = 'journal_encryption_migrated_v2';

  Uint8List? _key;

  String recoveryKey() {
    if (_key == null) throw StateError('Encryption not initialized');
    return base64Encode(_key!);
  }

  Future<void> init() async {
    final existing = await _storage.read(key: _keyStorageKey);
    if (existing != null) {
      final decoded = base64Decode(existing);
      if (decoded.length != 32) {
        throw const FormatException('Invalid journal key');
      }
      _key = decoded;
      return;
    }
    final generated = _generateRandomKey();
    await _storage.write(key: _keyStorageKey, value: base64Encode(generated));
    _key = generated;
  }

  Uint8List _generateRandomKey() {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(32, (_) => random.nextInt(256)));
  }

  Uint8List _generateIV() {
    final random = Random.secure();
    return Uint8List.fromList(List.generate(12, (_) => random.nextInt(256)));
  }

  // Encrypt returned
  Uint8List encrypt(Uint8List plaintext) {
    if (_key == null) throw Exception('Encryption not initialized');
    final iv = _generateIV();
    final cipher = GCMBlockCipher(AESEngine());
    final params = AEADParameters(KeyParameter(_key!), 128, iv, Uint8List(0));
    cipher.init(true, params);
    final ciphertext = cipher.process(plaintext);

    // Prepend IV to ciphertext
    final result = Uint8List(12 + ciphertext.length);
    result.setRange(0, 12, iv);
    result.setRange(12, result.length, ciphertext);
    return result;
  }

  // Decrypt expected
  Uint8List decrypt(Uint8List data) {
    if (_key == null) throw Exception('Encryption not initialized');
    return _decryptWith(_key!, data);
  }

  Uint8List _decryptWith(Uint8List key, Uint8List data) {
    if (data.length < 28) {
      throw const FormatException('Invalid encrypted journal');
    }
    final iv = data.sublist(0, 12);
    final ciphertext = data.sublist(12);

    final cipher = GCMBlockCipher(AESEngine());
    final params = AEADParameters(KeyParameter(key), 128, iv, Uint8List(0));
    cipher.init(false, params);
    return cipher.process(ciphertext);
  }

  Uint8List _legacyKey() {
    final digest = SHA256Digest();
    final input = Uint8List.fromList('multiplicity-default-key-2026'.codeUnits);
    final output = Uint8List(32);
    digest.update(input, 0, input.length);
    digest.doFinal(output, 0);
    return output;
  }

  Uint8List decryptForBackup(Uint8List data) {
    try {
      return decrypt(data);
    } catch (_) {
      return _decryptWith(_legacyKey(), data);
    }
  }

  Future<void> resetAfterWipe() async {
    final generated = _generateRandomKey();
    await _storage.write(key: _keyStorageKey, value: base64Encode(generated));
    _key?.fillRange(0, _key!.length, 0);
    _key = generated;
    await _storage.delete(key: _migrationFlagKey);
  }

  Future<void> migrateLegacyJournalEntries(AppDatabase db) async {
    if (await _storage.read(key: _migrationFlagKey) == 'true') return;
    if (_key == null) throw StateError('Encryption not initialized');
    var complete = true;
    await db.transaction(() async {
      for (final entry in await db.select(db.journalEntries).get()) {
        final raw = Uint8List.fromList(entry.content);
        try {
          decrypt(raw);
          continue;
        } catch (_) {
          Uint8List plaintext;
          try {
            plaintext = _decryptWith(_legacyKey(), raw);
          } catch (_) {
            complete = false;
            continue;
          }
          await (db.update(
            db.journalEntries,
          )..where((j) => j.journalId.equals(entry.journalId))).write(
            JournalEntriesCompanion(content: Value(encrypt(plaintext))),
          );
        }
      }
    });
    if (complete) await _storage.write(key: _migrationFlagKey, value: 'true');
  }
}
