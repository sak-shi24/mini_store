import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class ProductGridScreen extends StatefulWidget {
  final String title;
  final String prefix;

  const ProductGridScreen({
    super.key,
    required this.title,
    required this.prefix,
  });

  @override
  State<ProductGridScreen> createState() => _ProductGridScreenState();
}

class _ProductGridScreenState extends State<ProductGridScreen> {
  List<bool> isFavorite = [];

  // ✅ Manual Firebase URL set
  final dbRef = FirebaseDatabase(
    databaseURL:
        "https://mini-store-779ad-default-rtdb.asia-southeast1.firebasedatabase.app/",
  ).ref();

  @override
  void initState() {
    super.initState();
    isFavorite = List.generate(5, (index) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: GridView.builder(
          itemCount: 5,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.65,
          ),
          itemBuilder: (context, index) {
            String imagePath = "assets/${widget.prefix}${index + 1}.jpg";
            String productName = "${widget.title} ${index + 1}";
            String price = "₹${(index + 1) * 9999}";

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 4,
              child: Column(
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(15),
                        ),
                        child: Image.asset(
                          imagePath,
                          height: 110,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        right: 5,
                        top: 5,
                        child: IconButton(
                          icon: Icon(
                            isFavorite[index]
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.red,
                          ),
                          onPressed: () async {
                            final user = FirebaseAuth.instance.currentUser;
                            if (user == null) return;

                            setState(() {
                              isFavorite[index] = !isFavorite[index];
                            });

                            final snapshot = await dbRef
                                .child("wishlist")
                                .child(user.uid)
                                .get();

                            List wishlist = [];
                            if (snapshot.exists && snapshot.value != null) {
                              if (snapshot.value is List) {
                                wishlist =
                                    List.from(snapshot.value as List)
                                        .where((e) => e != null)
                                        .toList();
                              } else if (snapshot.value is Map) {
                                wishlist =
                                    (snapshot.value as Map).values
                                        .where((e) => e != null)
                                        .toList();
                              }
                            }

                            if (isFavorite[index]) {
                              wishlist.add({
                                "name": productName,
                                "image": imagePath,
                                "price": price,
                              });
                            } else {
                              wishlist.removeWhere(
                                  (item) => item["name"] == productName);
                            }

                            await dbRef
                                .child("wishlist")
                                .child(user.uid)
                                .set(wishlist);

                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(isFavorite[index]
                                    ? "$productName added to wishlist ❤️"
                                    : "$productName removed from wishlist 💔"),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                productName,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                price,
                                style: const TextStyle(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 5),
                              const Row(
                                children: [
                                  Icon(Icons.star,
                                      color: Colors.orange, size: 16),
                                  SizedBox(width: 4),
                                  Text("4.5"),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                final user = FirebaseAuth.instance.currentUser;
                                if (user == null) return;

                                final snapshot =
                                    await dbRef.child("cart").child(user.uid).get();

                                List cart = [];
                                if (snapshot.exists && snapshot.value != null) {
                                  if (snapshot.value is List) {
                                    cart = List.from(snapshot.value as List)
                                        .where((e) => e != null)
                                        .toList();
                                  } else if (snapshot.value is Map) {
                                    cart = (snapshot.value as Map).values
                                        .where((e) => e != null)
                                        .toList();
                                  }
                                }

                                bool found = false;
                                for (var item in cart) {
                                  if (item["name"] == productName) {
                                    item["quantity"] =
                                        (item["quantity"] ?? 1) + 1;
                                    found = true;
                                    break;
                                  }
                                }

                                if (!found) {
                                  cart.add({
                                    "name": productName,
                                    "image": imagePath,
                                    "price": price,
                                    "quantity": 1,
                                  });
                                }

                                await dbRef.child("cart").child(user.uid).set(cart);

                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("$productName added to cart 🛒"),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                              ),
                              child: const Text("Add to Cart"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}