import 'package:flutter/material.dart';
import 'product_grid.dart';

class ProductScreen extends StatelessWidget {
  final List<Map<String, dynamic>> products = const [
    {"name": "Smart Phone", "prefix": "p", "icon": Icons.phone_android},
    {"name": "Laptop", "prefix": "l", "icon": Icons.laptop},
    {"name": "Headphones", "prefix": "h", "icon": Icons.headphones},
    {"name": "Shoes", "prefix": "s", "icon": Icons.directions_run},
  ];

  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Products"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: products.length,
        itemBuilder: (context, index) {

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductGridScreen(
                    title: products[index]["name"],
                    prefix: products[index]["prefix"],
                  ),
                ),
              );
            },

            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 4,
              margin: const EdgeInsets.symmetric(vertical: 10),

              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [

                    // 🔵 Icon Circle
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        products[index]["icon"],
                        color: Colors.blue,
                        size: 30,
                      ),
                    ),

                    const SizedBox(width: 15),

                    // 🏷️ Name + subtitle
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          Text(
                            products[index]["name"],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text(
                            "Explore best deals & offers",
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ➡️ Arrow
                    const Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}