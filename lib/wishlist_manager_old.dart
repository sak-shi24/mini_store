import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class WishlistManager {

  static const String key = "wishlist_items";

  // ➕ Add to wishlist
  static Future<void> addToWishlist(Map<String, dynamic> item) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> items = prefs.getStringList(key) ?? [];

    items.add(jsonEncode(item));

    await prefs.setStringList(key, items);
  }

  // 📦 Get wishlist items
  static Future<List<Map<String, dynamic>>> getWishlistItems() async {
    final prefs = await SharedPreferences.getInstance();

    List<String> items = prefs.getStringList(key) ?? [];

    return items.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  }

  // ❌ Remove item
  static Future<void> removeFromWishlist(int index) async {
    final prefs = await SharedPreferences.getInstance();

    List<String> items = prefs.getStringList(key) ?? [];

    items.removeAt(index);

    await prefs.setStringList(key, items);
  }

  // 🧹 Clear wishlist
  static Future<void> clearWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}