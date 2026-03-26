import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class ProductDetailPage extends StatefulWidget {
  final String productId;
  final String title;
  final String price;
  final String image;
  final String description;

  const ProductDetailPage({
    Key? key,
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.description,
  }) : super(key: key);

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final TextEditingController _reviewController = TextEditingController();
  double _rating = 0;
  final String? uid = FirebaseAuth.instance.currentUser?.uid;

  Future<void> submitReview() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Login Required"),
          content: const Text("Please login to submit a review."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/login');
              },
              child: const Text("Login"),
            ),
          ],
        ),
      );
      return;
    }

    final reviewText = _reviewController.text.trim();
    if (reviewText.isEmpty || _rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter review and rating.")),
      );
      return;
    }

    await FirebaseFirestore.instance
        .collection('product')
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
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Login Required"),
          content: const Text("Please login to add to cart."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/login');
              },
              child: const Text("Login"),
            ),
          ],
        ),
      );
      return;
    }

    final priceDouble = double.tryParse(widget.price.replaceAll("PKR", "").trim()) ?? 0;

    final cartRef = FirebaseFirestore.instance
        .collection('carts')
        .doc(user.uid)
        .collection('items')
        .doc(widget.title);

    final cartItem = await cartRef.get();

    if (cartItem.exists) {
      await cartRef.update({'quantity': FieldValue.increment(1)});
    } else {
      await cartRef.set({
        'name': widget.title,
        'price': priceDouble,
        'image': widget.image,
        'quantity': 1,
      });
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Added to cart")));
  }

  Future<void> toggleWishlist() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Login Required"),
          content: const Text("Please login to add to wishlist."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/login');
              },
              child: const Text("Login"),
            ),
          ],
        ),
      );
      return;
    }

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('wishlist')
        .doc(widget.title);

    final snapshot = await docRef.get();
    if (snapshot.exists) {
      await docRef.delete();
    } else {
      await docRef.set({
        'title': widget.title,
        'price': widget.price,
        'image': widget.image,
      });
    }

    setState(() {}); // to refresh wishlist icon
  }

  Future<bool> isInWishlist() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('wishlist')
        .doc(widget.title)
        .get();

    return doc.exists;
  }

  Widget buildReviewList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('product')
          .doc(widget.productId)
          .collection('reviews')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const CircularProgressIndicator();
        if (snapshot.data!.docs.isEmpty) {
          return const Text("No reviews yet.");
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            return ListTile(
              leading: Icon(Icons.person, color: Colors.pink[300]),
              title: Text(doc['username'] ?? 'User'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingBarIndicator(
                    rating: (doc['rating'] ?? 0).toDouble(),
                    itemBuilder: (context, _) =>
                        const Icon(Icons.star, color: Colors.amber),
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
    final imageBytes = base64Decode(widget.image.padRight((widget.image.length + 3) ~/ 4 * 4, '='));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color.fromARGB(240, 73, 73, 73),
        actions: [
          FutureBuilder<bool>(
            future: isInWishlist(),
            builder: (context, snapshot) {
              final isWishlisted = snapshot.data ?? false;
              return IconButton(
                icon: Icon(
                  isWishlisted ? Icons.favorite : Icons.favorite_border,
                  color: isWishlisted ? Colors.red : Colors.white,
                ),
                onPressed: toggleWishlist,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.memory(imageBytes, height: 200, fit: BoxFit.cover),
            const SizedBox(height: 12),
            Text(widget.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text("Rs ${widget.price}", style: const TextStyle(fontSize: 18, color: Colors.green)),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: addToCart,
              child: const Text("Add to Cart"),
              style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(240, 84, 85, 85)),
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
              style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(240, 64, 64, 65)),
            ),
            const Divider(height: 40),
            const Text("Customer Reviews", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            buildReviewList(),
          ],
        ),
      ),
    );
  }
}