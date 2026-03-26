import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'product_view_page.dart';

class OfferPage extends StatefulWidget {
  const OfferPage({super.key});

  @override
  State<OfferPage> createState() => _OfferPageState();
}

class _OfferPageState extends State<OfferPage> {

  Future<void> addToCart(BuildContext context, Map<String, dynamic> data, String productId) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please login to add to cart")),
    );
    return;
  }

  final cartRef = FirebaseFirestore.instance
      .collection('carts')
      .doc(user.uid)
      .collection('items');

  final existing = await cartRef.where('productId', isEqualTo: productId).get();

  if (existing.docs.isEmpty) {
    await cartRef.add({
      'productId': productId,
      'name': data['title'].toString(), // ✅ Fix here
      'price': data['price'],
      'image': data['image'],
      'quantity': 1,
    });
  } else {
    final docId = existing.docs.first.id;
    final currentQty = existing.docs.first['quantity'];
    await cartRef.doc(docId).update({'quantity': currentQty + 1});
  }

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Added to cart")),
  );
}

  Future<void> addToWishlist(BuildContext context, Map<String, dynamic> data, String productId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login to add to wishlist")),
      );
      return;
    }

    final String uid = user.uid;
    final String title = data['title'].toString(); // Ensure it's a string

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('wishlist')
        .doc(title); // title must be String

    final snapshot = await docRef.get();
    if (snapshot.exists) {
      await docRef.delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Removed from wishlist")),
      );
    } else {
      await docRef.set({
        'title': title,
        'price': data['price'],
        'image': data['image'],
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Added to wishlist")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("🔥 50% OFF Categories"),
        backgroundColor: const Color.fromARGB(240, 92, 93, 94),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('offerCategories').snapshots(),
        builder: (context, categorySnapshot) {
          if (!categorySnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = categorySnapshot.data!.docs;

          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index].data() as Map<String, dynamic>;
              final catName = category['name'] ?? 'Unnamed';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      catName,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 260,
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('products')
                          .where('category', isEqualTo: catName)
                          .where('discount', isEqualTo: true)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        final products = snapshot.data!.docs;

                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: products.length,
                          itemBuilder: (context, i) {
                            final doc = products[i];
                            final data = doc.data() as Map<String, dynamic>;
                            final imageStr = data['image'] ?? '';
                            final imageBytes = (imageStr is String && imageStr.isNotEmpty)
                                ? base64Decode(imageStr.padRight((imageStr.length + 3) ~/ 4 * 4, '='))
                                : null;

                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ProductViewPage(
                                      productId: doc.id,
                                      title: data['title'].toString(),
                                      price: (data['price'] ?? 0).toDouble(),
                                      image: data['image'] ?? '',
                                      description: data['description'] ?? 'No description',
                                    ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                child: SizedBox(
                                  width: 140,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Stack(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: imageBytes != null
                                                ? Image.memory(
                                                    imageBytes,
                                                    height: 100,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (context, error, stackTrace) =>
                                                        const Icon(Icons.broken_image),
                                                  )
                                                : const Icon(Icons.image_not_supported, size: 100),
                                          ),
                                          Positioned(
                                            top: 6,
                                            left: 6,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.red,
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: const Text(
                                                "50% OFF",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        data['title'].toString(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Rs ${data['price']}",
                                        style: const TextStyle(
                                          color: Colors.blue,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.shopping_cart_outlined, size: 20),
                                            onPressed: () => addToCart(context, data, doc.id),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.favorite_border, size: 20),
                                            onPressed: () => addToWishlist(context, data, doc.id),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
