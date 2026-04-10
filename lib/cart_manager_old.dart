import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CartManager {

  // 🛒 Add item to cart (WITH DUPLICATE CHECK)
  static Future<void> addToCart(Map<String, dynamic> product) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    List<String> cart = prefs.getStringList("cart") ?? [];

    List<Map<String, dynamic>> cartItems =
        cart.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();

    bool alreadyExists = false;

    for (var item in cartItems) {
      if (item["name"] == product["name"]) {
        item["quantity"] = (item["quantity"] ?? 1) + 1;
        alreadyExists = true;
        break;
      }
    }

    if (!alreadyExists) {
      product["quantity"] = 1;
      cartItems.add(product);
    }

    List<String> updatedCart =
        cartItems.map((item) => jsonEncode(item)).toList();

    await prefs.setStringList("cart", updatedCart);
  }

  // 📦 Get all cart items
  static Future<List<Map<String, dynamic>>> getCartItems() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    List<String> cart = prefs.getStringList("cart") ?? [];

    return cart.map((item) => jsonDecode(item) as Map<String, dynamic>).toList();
  }

  // ❌ Remove item
  static Future<void> removeFromCart(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    List<String> cart = prefs.getStringList("cart") ?? [];

    cart.removeAt(index);

    await prefs.setStringList("cart", cart);
  }

  // 🧹 Clear cart
  static Future<void> clearCart() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove("cart");
  }
}