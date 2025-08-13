import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'hive_boxes.dart';

class SessionManager extends ChangeNotifier {
  String? _email;
  bool _darkMode = false;

  SessionManager() {
    final box = HiveBoxes.sessionBox();
    _email = box.get('currentEmail') as String?;
    _darkMode = (box.get('darkMode') as bool?) ?? false;
  }

  bool get isLoggedIn => _email != null;
  String? get email => _email;
  bool get darkMode => _darkMode;

  Future<void> login(String email) async {
    _email = email;
    final box = HiveBoxes.sessionBox();
    await box.put('currentEmail', email);
    notifyListeners();
  }

  Future<void> logout() async {
    final emailNow = _email;
    _email = null;
    final box = HiveBoxes.sessionBox();
    await box.delete('currentEmail');
    notifyListeners();
    if (emailNow != null) {
      await HiveBoxes.openCartBox(emailNow); // ensure exists for cleanup if needed
    }
  }

  Future<void> toggleDarkMode() async {
    _darkMode = !_darkMode;
    final box = HiveBoxes.sessionBox();
    await box.put('darkMode', _darkMode);
    notifyListeners();
  }
}