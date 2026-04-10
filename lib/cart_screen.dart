import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Map<String, dynamic>> cartItems = [];

  final user = FirebaseAuth.instance.currentUser;

  final DatabaseReference dbRef = FirebaseDatabase(
    databaseURL:
        "https://mini-store-779ad-default-rtdb.asia-southeast1.firebasedatabase.app/",
  ).ref();

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  void loadCart() async {
    if (user == null) return;

    final snapshot = await dbRef.child("cart").child(user!.uid).get();

    List<Map<String, dynamic>> items = [];
    if (snapshot.exists && snapshot.value != null) {
      if (snapshot.value is List) {
        items = List<Map<String, dynamic>>.from(
          (snapshot.value as List).where((e) => e != null).map(
                (e) => Map<String, dynamic>.from(e),
              ),
        );
      } else if (snapshot.value is Map) {
        items = (snapshot.value as Map).entries
            .map((e) => Map<String, dynamic>.from(e.value))
            .toList();
      }
    }

    setState(() {
      cartItems = items;
    });
  }

  void removeItem(int index) async {
    if (user == null) return;

    cartItems.removeAt(index);
    await dbRef.child("cart").child(user!.uid).set(cartItems);
    setState(() {});
  }

  Future<void> clearCart() async {
    if (user == null) return;
    await dbRef.child("cart").child(user!.uid).remove();
    setState(() {
      cartItems = [];
    });
  }

  int getTotalPrice() {
    int total = 0;
    for (var item in cartItems) {
      String priceStr = item["price"].toString().replaceAll("₹", "");
      int price = int.tryParse(priceStr) ?? 0;
      int quantity = item["quantity"] ?? 1;
      total += price * quantity;
    }
    return total;
  }

  Future<void> placeOrder() async {
    if (user == null || cartItems.isEmpty) return;

    final orderRef = dbRef.child("orders").child(user!.uid);
    final snapshot = await orderRef.get();

    List orders = [];
    if (snapshot.exists && snapshot.value != null) {
      if (snapshot.value is List) {
        orders = List.from(snapshot.value as List);
      } else if (snapshot.value is Map) {
        orders = (snapshot.value as Map).entries.map((e) => e.value).toList();
      }
    }

    orders.add({
      "items": cartItems,
      "date": DateTime.now().toString(),
    });

    await orderRef.set(orders);

    await clearCart();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Order Placed Successfully 🎉")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Cart"),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: cartItems.isEmpty ? null : clearCart,
          )
        ],
      ),
      body: SafeArea(
        child: cartItems.isEmpty
            ? const Center(
                child: Text(
                  "Your cart is empty 😔",
                  style: TextStyle(fontSize: 18),
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        var item = cartItems[index];
                        int quantity = item["quantity"] ?? 1;

                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: (item["image"].toString().startsWith("http"))
                                  ? Image.network(
                                      item["image"],
                                      width: 55,
                                      height: 55,
                                      fit: BoxFit.cover,
                                    )
                                  : Image.asset(
                                      item["image"],
                                      width: 55,
                                      height: 55,
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            title: Text(item["name"]),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item["price"]),
                                Text("Qty: $quantity"),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => removeItem(index),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 5),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total:",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "₹${getTotalPrice()}",
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: placeOrder,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: const EdgeInsets.all(15),
                            ),
                            child: const Text("Place Order"),
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
      ),
    );
  }
}