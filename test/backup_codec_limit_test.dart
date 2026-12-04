import 'package:flutter_test/flutter_test.dart';
import 'package:multiplicity/services/backup_codec.dart';

void main() {
  test(
    'encoded limit includes encryption tag, base64 and envelope overhead',
    () async {
      await expectLater(
        BackupCodec.encode(
          {'value': 'x' * 700},
          'separate backup password',
          byteLimit: 1024,
        ),
        throwsFormatException,
      );
      final payload = {'value': 'x' * 400};
      final bytes = await BackupCodec.encode(
        payload,
        'separate backup password',
        byteLimit: 1024,
      );
      expect(bytes.length, lessThanOrEqualTo(1024));
      expect(
        await BackupCodec.decode(bytes, 'separate backup password'),
        payload,
      );
    },
  );
}
