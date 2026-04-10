import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartManager {

  static List<Map<String, dynamic>> _cartItems = [];

  // 🔥 STREAM CONTROLLER FOR BADGE
  static final StreamController<int> _cartCountController =
  StreamController<int>.broadcast();

  static Stream<int> get cartCountStream =>
      _cartCountController.stream;

  static String? get _userId =>
      FirebaseAuth.instance.currentUser?.uid;

  static List<Map<String, dynamic>> getCartItems() {
    return _cartItems;
  }

  // 🔄 Load Cart From Firestore
  static Future<void> loadCart() async {
    if (_userId == null) return;

    var doc = await FirebaseFirestore.instance
        .collection('userCart')
        .doc(_userId)
        .get();

    if (doc.exists) {
      List items = doc.data()?['items'] ?? [];
      _cartItems =
      List<Map<String, dynamic>>.from(items);
    } else {
      _cartItems = [];
    }

    // 🔥 UPDATE BADGE COUNT
    _cartCountController.add(_cartItems.length);
  }

  // 💾 Save Cart To Firestore
  static Future<void> _saveCart() async {
    if (_userId == null) return;

    await FirebaseFirestore.instance
        .collection('userCart')
        .doc(_userId)
        .set({
      'items': _cartItems,
    });

    // 🔥 UPDATE BADGE COUNT
    _cartCountController.add(_cartItems.length);
  }

  // ➕ Add To Cart
  static Future<void> addToCart(
      Map<String, dynamic> product) async {

    int index = _cartItems.indexWhere(
          (item) => item['name'] == product['name'],
    );

    if (index != -1) {
      _cartItems[index]['quantity'] += 1;
    } else {
      Map<String, dynamic> newItem = {
        'productId': product['docId'],
        'name': product['name'],
        'price': product['price'],
        'image': product['image'],
        'unit': product['unit'],
        'quantity': 1,
      };

      _cartItems.add(newItem);
    }

    await _saveCart();
  }

  // ➕ Increase Quantity
  static Future<void> increaseQuantity(int index) async {
    _cartItems[index]['quantity'] += 1;
    await _saveCart();
  }

  // ➖ Decrease Quantity
  static Future<void> decreaseQuantity(int index) async {
    if (_cartItems[index]['quantity'] > 1) {
      _cartItems[index]['quantity'] -= 1;
    } else {
      _cartItems.removeAt(index);
    }

    await _saveCart();
  }

  // 🗑 Remove Item Completely
  static Future<void> removeItem(int index) async {
    _cartItems.removeAt(index);
    await _saveCart();
  }

  // 🧹 Clear Entire Cart (After Order)
  static Future<void> clearCart() async {
    if (_userId == null) return;

    _cartItems.clear();

    await FirebaseFirestore.instance
        .collection('userCart')
        .doc(_userId)
        .delete();

    // 🔥 UPDATE BADGE COUNT
    _cartCountController.add(0);
  }
}
