import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:pointycastle/export.dart';

class BackupCodec {
  static const maxBytes = 128 * 1024 * 1024;
  static const iterations = 210000;
  static final _aad = Uint8List.fromList(utf8.encode('multiplicity-backup-v2'));

  static Uint8List _random(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List.generate(length, (_) => random.nextInt(256)),
    );
  }

  static Uint8List _key(String password, Uint8List salt) {
    final derivation = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
      ..init(Pbkdf2Parameters(salt, iterations, 32));
    return derivation.process(Uint8List.fromList(utf8.encode(password)));
  }

  static Future<Uint8List> encode(
    Map<String, dynamic> payload,
    String password, {
    int byteLimit = maxBytes,
  }) => compute(_encode, (payload, password, byteLimit));

  static Uint8List _encode((Map<String, dynamic>, String, int) input) {
    if (input.$3 <= 0 || input.$3 > maxBytes) {
      throw ArgumentError.value(input.$3, 'byteLimit');
    }
    if (input.$2.length < 12 || input.$2.length > 1024) {
      throw const FormatException(
        'Use a backup password with 12 to 1024 characters.',
      );
    }
    final plaintext = Uint8List.fromList(utf8.encode(jsonEncode(input.$1)));
    if (plaintext.length > input.$3 * 3 ~/ 4) {
      throw const FormatException('Backup exceeds the 128 MB limit.');
    }
    final salt = _random(16);
    final nonce = _random(12);
    final envelope = <String, dynamic>{
      'app': 'multiplicity',
      'backup_version': 2,
      'cipher': 'AES-256-GCM',
      'kdf': 'PBKDF2-HMAC-SHA256',
      'iterations': iterations,
      'salt': base64Encode(salt),
      'nonce': base64Encode(nonce),
      'payload': '',
    };
    final envelopeBytes = utf8.encode(jsonEncode(envelope)).length;
    final encodedCipherBytes = ((plaintext.length + 16 + 2) ~/ 3) * 4;
    if (envelopeBytes + encodedCipherBytes > input.$3) {
      plaintext.fillRange(0, plaintext.length, 0);
      throw const FormatException('Backup exceeds the encoded size limit.');
    }
    final key = _key(input.$2, salt);
    try {
      final cipher = GCMBlockCipher(AESEngine())
        ..init(true, AEADParameters(KeyParameter(key), 128, nonce, _aad));
      envelope['payload'] = base64Encode(cipher.process(plaintext));
      return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
    } finally {
      key.fillRange(0, key.length, 0);
      plaintext.fillRange(0, plaintext.length, 0);
    }
  }

  static Future<Map<String, dynamic>> decode(
    Uint8List bytes,
    String password,
  ) => compute(_decode, (bytes, password));

  static Map<String, dynamic> _decode((Uint8List, String) input) {
    if (input.$1.length > maxBytes) {
      throw const FormatException('Backup exceeds the 128 MB limit.');
    }
    final envelope = jsonDecode(utf8.decode(input.$1)) as Map<String, dynamic>;
    if (envelope['app'] != 'multiplicity' ||
        envelope['backup_version'] != 2 ||
        envelope['cipher'] != 'AES-256-GCM' ||
        envelope['kdf'] != 'PBKDF2-HMAC-SHA256' ||
        envelope['iterations'] != iterations ||
        input.$2.length > 1024) {
      throw const FormatException('Unsupported backup format.');
    }
    final salt = base64Decode(envelope['salt'] as String);
    final nonce = base64Decode(envelope['nonce'] as String);
    final ciphertext = base64Decode(envelope['payload'] as String);
    if (salt.length != 16 || nonce.length != 12 || ciphertext.length < 16) {
      throw const FormatException('Invalid backup file.');
    }
    final key = _key(input.$2, salt);
    try {
      final cipher = GCMBlockCipher(AESEngine())
        ..init(false, AEADParameters(KeyParameter(key), 128, nonce, _aad));
      final plaintext = cipher.process(ciphertext);
      try {
        return jsonDecode(utf8.decode(plaintext)) as Map<String, dynamic>;
      } finally {
        plaintext.fillRange(0, plaintext.length, 0);
      }
    } on InvalidCipherTextException {
      throw const FormatException(
        'Incorrect password or damaged backup. No data was changed.',
      );
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }
}
