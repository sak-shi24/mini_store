import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class OrderManager {
  static const String key = "order_history";

  // 🧾 Save Order
  static Future<void> placeOrder(List<Map<String, dynamic>> cartItems) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> orders = prefs.getStringList(key) ?? [];

    Map<String, dynamic> orderData = {
      "items": cartItems,
      "date": DateTime.now().toString(),
    };

    orders.add(jsonEncode(orderData));

    await prefs.setStringList(key, orders);
  }

  // 📦 Get Orders
  static Future<List<Map<String, dynamic>>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> orders = prefs.getStringList(key) ?? [];

    return orders.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  }

  // 🧹 Clear Orders
  static Future<void> clearOrders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}