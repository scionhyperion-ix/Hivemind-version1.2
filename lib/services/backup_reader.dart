import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'backup_codec.dart';

class BackupReader {
  static Future<Uint8List> read(
    Stream<List<int>> source, {
    required bool compressed,
    int maxBytes = BackupCodec.maxBytes,
  }) async {
    if (maxBytes < 0) throw ArgumentError.value(maxBytes);
    final output = _BoundedOutput(maxBytes, compressed);
    final header = <int>[];
    var trailer = <int>[];
    final decoder = compressed
        ? gzip.decoder.startChunkedConversion(output)
        : null;
    var received = 0;
    await for (final chunk in source) {
      if (compressed) {
        header.addAll(chunk.take(3 - header.length));
        trailer = [...trailer, ...chunk.skip(max(0, chunk.length - 8))];
        if (trailer.length > 8) trailer = trailer.sublist(trailer.length - 8);
      }
      received += chunk.length;
      if (received > maxBytes) {
        throw const FormatException('Backup exceeds the input size limit.');
      }
      for (var offset = 0; offset < chunk.length; offset += 1024) {
        final end = min(offset + 1024, chunk.length);
        final part = chunk is Uint8List
            ? Uint8List.sublistView(chunk, offset, end)
            : chunk.sublist(offset, end);
        if (decoder == null) {
          output.add(part);
        } else {
          decoder.add(part);
        }
      }
    }
    decoder?.close();
    if (compressed) {
      if (received < 18 ||
          header.length != 3 ||
          header[0] != 31 ||
          header[1] != 139 ||
          header[2] != 8) {
        throw const FormatException('Invalid gzip backup.');
      }
      final footer = ByteData.sublistView(Uint8List.fromList(trailer));
      if (footer.getUint32(0, Endian.little) != output.checksum ||
          footer.getUint32(4, Endian.little) != output.bytes.length) {
        throw const FormatException('Gzip backup is incomplete or damaged.');
      }
    }
    return output.bytes.takeBytes();
  }
}

class _BoundedOutput implements Sink<List<int>> {
  _BoundedOutput(this.limit, this.calculateChecksum);
  final bool calculateChecksum;
  int _crc = 0xffffffff;
  int get checksum => (_crc ^ 0xffffffff) & 0xffffffff;
  static final _crcTable = List<int>.generate(256, (index) {
    var value = index;
    for (var bit = 0; bit < 8; bit++) {
      value = (value & 1) != 0 ? (value >>> 1) ^ 0xedb88320 : value >>> 1;
    }
    return value;
  });
  final int limit;
  final bytes = BytesBuilder(copy: true);

  @override
  void add(List<int> data) {
    if (bytes.length + data.length > limit) {
      throw const FormatException('Expanded backup exceeds the size limit.');
    }
    if (calculateChecksum) {
      for (final byte in data) {
        _crc = _crcTable[(_crc ^ byte) & 0xff] ^ (_crc >>> 8);
      }
    }
    bytes.add(data);
  }

  @override
  void close() {}
}
