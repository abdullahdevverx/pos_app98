import 'package:hive_flutter/hive_flutter.dart';

class HiveBoxes {
  static const users = 'users_box'; // Map<email, Map>
  static const session = 'session_box'; // {currentEmail, darkMode}
  // Per-user cart box key pattern: 'cart_<email>' storing Map<productId, qty>

  static Future<void> openAll() async {
    await Hive.openBox<Map>(users);
    await Hive.openBox(session);
  }

  static Box<Map> usersBox() => Hive.box<Map>(users);
  static Box sessionBox() => Hive.box(session);

  static Future<Box> openCartBox(String email) async => Hive.openBox('cart_\$email');
}