import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  List<Map<String, dynamic>> orders = [];

  final user = FirebaseAuth.instance.currentUser;
  final dbRef = FirebaseDatabase(
    databaseURL:
        "https://mini-store-779ad-default-rtdb.asia-southeast1.firebasedatabase.app/",
  ).ref();

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  void loadOrders() async {
    if (user == null) return;

    final snapshot = await dbRef.child("orders").child(user!.uid).get();

    if (snapshot.exists && snapshot.value != null) {
      List data = [];

      if (snapshot.value is List) {
        data = List.from(snapshot.value as List).where((e) => e != null).toList();
      } else if (snapshot.value is Map) {
        data = (snapshot.value as Map).values.where((e) => e != null).toList();
      }

      setState(() {
        orders = data
            .map((e) => Map<String, dynamic>.from(e))
            .toList()
            .reversed
            .toList();
      });
    } else {
      setState(() {
        orders = [];
      });
    }
  }

  Future<void> clearOrders() async {
    if (user == null) return;

    await dbRef.child("orders").child(user!.uid).remove();

    setState(() {
      orders = [];
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("All orders cleared ✅")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Order History 📦"),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: orders.isEmpty ? null : clearOrders,
          )
        ],
      ),
      body: SafeArea(
        child: orders.isEmpty
            ? const Center(
                child: Text(
                  "No orders yet 😔",
                  style: TextStyle(fontSize: 18),
                ),
              )
            : ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  var order = orders[index];
                  List items = order["items"] ?? [];

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    child: ExpansionTile(
                      title: Text("Order ${orders.length - index}"),
                      subtitle: Text(order["date"] ?? ""),
                      children: items.map<Widget>((item) {
                        final Map<String, dynamic> itemData = Map<String, dynamic>.from(item);
                        final String name = itemData["name"] ?? "Unknown";
                        final String price = itemData["price"] ?? "₹0";
                        final String image = itemData["image"] ?? "";

                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: image.startsWith("http")
                                ? Image.network(
                                    image,
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                  )
                                : Image.asset(
                                    image,
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                          title: Text(name),
                          trailing: Text(price),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
      ),
    );
  }
}