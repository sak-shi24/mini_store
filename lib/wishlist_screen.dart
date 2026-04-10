import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  List<Map<String, dynamic>> wishlistItems = [];

  final user = FirebaseAuth.instance.currentUser;
  // ✅ Manual Firebase URL set
  final DatabaseReference dbRef = FirebaseDatabase(
          databaseURL:
              "https://mini-store-779ad-default-rtdb.asia-southeast1.firebasedatabase.app/")
      .ref();

  @override
  void initState() {
    super.initState();
    loadWishlist();
  }

  // 🔥 Load Wishlist from Firebase
  void loadWishlist() async {
    if (user == null) return;

    final snapshot = await dbRef.child("wishlist").child(user!.uid).get();

    if (snapshot.exists && snapshot.value != null) {
      List data = [];

      if (snapshot.value is List) {
        data = List.from(snapshot.value as List).where((e) => e != null).toList();
      } else if (snapshot.value is Map) {
        data = (snapshot.value as Map).values.where((e) => e != null).toList();
      }

      setState(() {
        wishlistItems = data
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      });
    } else {
      setState(() {
        wishlistItems = [];
      });
    }
  }

  // ❌ Remove single item
  Future<void> removeItem(int index) async {
    if (user == null) return;

    wishlistItems.removeAt(index);

    await dbRef.child("wishlist").child(user!.uid).set(wishlistItems);

    setState(() {});
  }

  // 🧹 Clear entire wishlist
  Future<void> clearWishlist() async {
    if (user == null) return;

    await dbRef.child("wishlist").child(user!.uid).remove();

    setState(() {
      wishlistItems = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Wishlist ❤️"),
        backgroundColor: Colors.red,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: wishlistItems.isEmpty ? null : clearWishlist,
          )
        ],
      ),
      body: wishlistItems.isEmpty
          ? const Center(
              child: Text(
                "No items in wishlist 😔",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: wishlistItems.length,
              itemBuilder: (context, index) {
                var item = wishlistItems[index];
                String image = item["image"] ?? "";
                String name = item["name"] ?? "Unknown";
                String price = item["price"] ?? "₹0";

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: image.startsWith("http")
                          ? Image.network(
                              image,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                          : Image.asset(
                              image,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                    ),
                    title: Text(name),
                    subtitle: Text(price),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => removeItem(index),
                    ),
                  ),
                );
              },
            ),
    );
  }
}