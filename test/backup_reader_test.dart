import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:multiplicity/services/backup_reader.dart';

void main() {
  test('plain input accepts exact limit and rejects actual oversize', () async {
    expect(
      await BackupReader.read(
        Stream.value([1, 2, 3]),
        compressed: false,
        maxBytes: 3,
      ),
      [1, 2, 3],
    );
    await expectLater(
      BackupReader.read(
        Stream.value([1, 2, 3, 4]),
        compressed: false,
        maxBytes: 3,
      ),
      throwsFormatException,
    );
  });

  test('gzip accepts fragmented input and rejects truncated input', () async {
    final original = List<int>.generate(5000, (i) => i % 256);
    final encoded = gzip.encode(original);
    expect(
      await BackupReader.read(
        Stream.fromIterable(encoded.map((b) => [b])),
        compressed: true,
        maxBytes: 5000,
      ),
      original,
    );
    await expectLater(
      BackupReader.read(
        Stream.value(encoded.sublist(0, encoded.length - 5)),
        compressed: true,
        maxBytes: 5000,
      ),
      throwsFormatException,
    );
  });

  test(
    'expansion limit stops source consumption before its next event',
    () async {
      var advanced = false;
      var cancelled = false;
      Stream<List<int>> source() async* {
        try {
          yield gzip.encode(List.filled(1000000, 0));
          advanced = true;
          yield [1];
        } finally {
          cancelled = true;
        }
      }

      await expectLater(
        BackupReader.read(source(), compressed: true, maxBytes: 4096),
        throwsFormatException,
      );
      expect(advanced, false);
      expect(cancelled, true);
    },
  );

  test(
    'compressed input itself is bounded and malformed gzip is rejected',
    () async {
      await expectLater(
        BackupReader.read(
          Stream.value(List.filled(4097, 0)),
          compressed: true,
          maxBytes: 4096,
        ),
        throwsFormatException,
      );
      await expectLater(
        BackupReader.read(Stream.value([1, 2, 3]), compressed: true),
        throwsFormatException,
      );
    },
  );
}
