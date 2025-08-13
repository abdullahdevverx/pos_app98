import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/storage/hive_boxes.dart';
import '../../../core/models/product.dart';

class CartController extends ChangeNotifier {
  String? _email;
  Box? _cartBox;

  Future<void> attachUser(String email) async {
    _email = email;
    _cartBox = await HiveBoxes.openCartBox(email);
    notifyListeners();
  }

  Map<String, int> get items {
    if (_cartBox == null) return {};
    return Map<String, int>.from(_cartBox!.toMap().map((key, value) => MapEntry(key as String, (value as int))));
  }

  int qtyOf(String productId) => items[productId] ?? 0;

  Future<void> add(Product p, {int by = 1}) async {
    if (_cartBox == null) return;
    final current = (_cartBox!.get(p.id) as int?) ?? 0;
    await _cartBox!.put(p.id, current + by);
    notifyListeners();
  }

  Future<void> setQty(String productId, int qty) async {
    if (_cartBox == null) return;
    if (qty <= 0) {
      await _cartBox!.delete(productId);
    } else {
      await _cartBox!.put(productId, qty);
    }
    notifyListeners();
  }

  Future<void> remove(String productId) async {
    if (_cartBox == null) return;
    await _cartBox!.delete(productId);
    notifyListeners();
  }

  Future<void> clear() async {
    if (_cartBox == null) return;
    await _cartBox!.clear();
    notifyListeners();
  }
}