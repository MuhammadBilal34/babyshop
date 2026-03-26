import 'dart:convert';
import 'package:firebase_crud/component/myAppbar.dart';
import 'package:firebase_crud/component/myDrawer.dart';
import 'package:firebase_crud/component/mynav.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Login first")),
      );
    }

    final cartRef = FirebaseFirestore.instance
        .collection('carts')
        .doc(user.uid)
        .collection('items');

    return Scaffold(
      appBar: MyAppbar(),
      drawer: MyDrawer(),
      body: StreamBuilder<QuerySnapshot>(
        stream: cartRef.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("Cart is empty"));
          }

          double total = 0;
          for (var doc in docs) {
            final price = doc['price'];
            final quantity = doc['quantity'] ?? 1;
            double numericPrice = 0;

            if (price is String) {
              numericPrice = double.tryParse(price) ?? 0;
            } else if (price is num) {
              numericPrice = price.toDouble();
            }

            total += numericPrice * quantity;
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final item = doc.data() as Map<String, dynamic>;

                    final quantity = item['quantity'] ?? 1;
                    final name = item['name'];
                    final imageBase64 = item['image'];
                    final priceValue = item['price'];

                    double numericPrice = 0;
                    if (priceValue is String) {
                      numericPrice = double.tryParse(priceValue) ?? 0;
                    } else if (priceValue is num) {
                      numericPrice = priceValue.toDouble();
                    }

Widget imageWidget;
try {
  if (imageBase64 != null && imageBase64 is String && imageBase64.isNotEmpty) {
    final bytes = base64Decode(imageBase64);
    imageWidget = Image.memory(
      bytes,
      height: 100,
      width: 80,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),
    );
  } else {
    imageWidget = const Icon(Icons.image_not_supported, size: 80);
  }
} catch (e) {
  imageWidget = const Icon(Icons.broken_image, size: 80);
}


                    return ListTile(
                      leading: imageWidget,
                      title: Text(name),
                      subtitle: Text("Rs ${numericPrice.toStringAsFixed(0)}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              if (quantity > 1) {
                                doc.reference.update({
                                  'quantity': FieldValue.increment(-1),
                                });
                              } else {
                                doc.reference.delete();
                              }
                            },
                          ),
                          Text(quantity.toString()),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              doc.reference.update({
                                'quantity': FieldValue.increment(1),
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => doc.reference.delete(),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      "Total: PKR ${total.toStringAsFixed(0)}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/checkout');
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      child: const Text("Checkout",style: TextStyle(color: Colors.white),),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: MyBottomNav(),
    );
  }
}
