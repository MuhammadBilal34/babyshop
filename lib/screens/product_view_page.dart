import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class ProductViewPage extends StatefulWidget {
  final String productId;
  final String title;
  final double price;
  final String image;
  final String description;

  const ProductViewPage({
    super.key,
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.description,
  });

  @override
  State<ProductViewPage> createState() => _ProductViewPageState();
}

class _ProductViewPageState extends State<ProductViewPage> {
  final TextEditingController _reviewController = TextEditingController();
  double _rating = 0;
  int quantity = 1;

  Future<void> submitReview() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login required to submit a review")),
      );
      return;
    }

    final reviewText = _reviewController.text.trim();
    if (reviewText.isEmpty || _rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please provide both rating and review")),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection('products')
        .doc(widget.productId)
        .collection('reviews')
        .add({
      'userId': user.uid,
      'username': user.displayName ?? user.email ?? "User",
      'review': reviewText,
      'rating': _rating,
      'timestamp': FieldValue.serverTimestamp(),
    });

    setState(() {
      _rating = 0;
      _reviewController.clear();
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Review submitted!")));
  }

  Future<void> addToCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Please login to add to cart")));
      return;
    }

    final cartRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('carts');

    final existing = await cartRef
        .where('productId', isEqualTo: widget.productId)
        .get();

    if (existing.docs.isEmpty) {
      await cartRef.add({
        'productId': widget.productId,
        'title': widget.title,
        'price': widget.price,
        'image': widget.image,
        'quantity': quantity,
      });
    } else {
      final doc = existing.docs.first;
      await doc.reference.update({
        'quantity': (doc['quantity'] ?? 1) + quantity,
      });
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Added to cart")));
  }

  void increaseQty() {
    setState(() {
      if (quantity < 10) quantity++;
    });
  }

  void decreaseQty() {
    setState(() {
      if (quantity > 1) quantity--;
    });
  }

  Widget buildImage(String image) {
    try {
      final bytes = base64Decode(image.padRight((image.length + 3) ~/ 4 * 4, '='));
      return Image.memory(bytes, height: 200, fit: BoxFit.cover);
    } catch (_) {
      return const Icon(Icons.broken_image, size: 100);
    }
  }

  Widget buildReviewList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .doc(widget.productId)
          .collection('reviews')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();
        if (snapshot.data!.docs.isEmpty) return const Text("No reviews yet.");

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            return ListTile(
              leading: const Icon(Icons.person),
              title: Text(doc['username']),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingBarIndicator(
                    rating: (doc['rating'] ?? 0).toDouble(),
                    itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
                    itemSize: 18.0,
                  ),
                  const SizedBox(height: 4),
                  Text(doc['review']),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color.fromARGB(240, 92, 93, 94),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildImage(widget.image),
            const SizedBox(height: 12),
            Text(widget.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text("Rs ${widget.price}", style: const TextStyle(fontSize: 18, color: Colors.green)),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(icon: const Icon(Icons.remove), onPressed: decreaseQty),
                Text('$quantity', style: const TextStyle(fontSize: 18)),
                IconButton(icon: const Icon(Icons.add), onPressed: increaseQty),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: addToCart,
              icon: const Icon(Icons.shopping_cart),
              label: const Text("Add to Cart"),
              style: ElevatedButton.styleFrom(backgroundColor:const Color.fromARGB(240, 77, 78, 78)),
            ),
            const SizedBox(height: 20),
            const Text("Description:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(widget.description, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 30),
            const Divider(),
            const Text("Write a Review", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            RatingBar.builder(
              initialRating: 0,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
              onRatingUpdate: (rating) {
                setState(() => _rating = rating);
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _reviewController,
              decoration: const InputDecoration(
                hintText: "Write your review here...",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: submitReview,
              child: const Text("Submit Review"),
              style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 78, 78, 78)),
            ),
            const SizedBox(height: 30),
            const Divider(),
            const Text("Customer Reviews", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            buildReviewList(),
          ],
        ),
      ),
    );
  }
}