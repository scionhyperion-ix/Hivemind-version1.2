import 'dart:async';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class DataOperationLock {
  static const _zone = #hivemindDataOperation;
  static Future<T> run<T>(Future<T> Function() operation) async {
    if (Zone.current[_zone] == true) return operation();
    final directory = await getApplicationDocumentsDirectory();
    await directory.create(recursive: true);
    final file = await File(
      p.join(directory.path, '.hivemind_data.lock'),
    ).open(mode: FileMode.append);
    try {
      await file.lock(FileLock.blockingExclusive);
      return await runZoned(operation, zoneValues: {_zone: true});
    } finally {
      await file.close();
    }
  }
}
