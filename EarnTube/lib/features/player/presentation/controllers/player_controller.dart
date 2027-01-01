import 'package:flutter/foundation.dart';

class PlayerControllerController extends ChangeNotifier {
  bool _loading = false;
  bool get isLoading => _loading;

  void setLoading(bool value) {
    _loading = value;
    notifyListeners();
  }
}
