import 'package:flutter/foundation.dart';

class DataMaintenance extends ChangeNotifier {
  static final instance = DataMaintenance();
  bool working = false;
  bool needsRecovery = false;
  int generation = 0;
  String? notice;

  void dismissNotice() {
    notice = null;
    notifyListeners();
  }

  void begin() {
    if (working) throw StateError('A data operation is already running.');
    working = true;
    needsRecovery = false;
    notifyListeners();
  }

  void finish({bool refresh = false, bool recovery = false}) {
    working = false;
    needsRecovery = recovery;
    if (refresh) generation++;
    notifyListeners();
  }
}
