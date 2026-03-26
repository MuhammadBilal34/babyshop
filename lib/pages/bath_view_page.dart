import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BathViewPage extends StatefulWidget {
  // final Map<String, dynamic> product;

  
  final String productId;
  final String title;
  final double price;
  final String image;
  final String description;

  const BathViewPage({
    Key? key,
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.description,
  }) : super(key: key);


  @override
  State<BathViewPage> createState() => _BathViewPageState();
}

class _BathViewPageState extends State<BathViewPage> {
  final TextEditingController _reviewController = TextEditingController();
  double _rating = 0;

  Future<void> submitReview() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _requireLogin("Please login to submit a review.");
      return;
    }

    final reviewText = _reviewController.text.trim();
    if (reviewText.isEmpty || _rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please enter review and rating.")),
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
      _reviewController.clear();
      _rating = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Review submitted!")),
    );
  }

  Future<void> addToCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _requireLogin("Please login to add to cart.");
      return;
    }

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
        'price': widget.price,
        'image': widget.image,
        'quantity': 1,
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Added to cart")),
    );
  }

  Future<void> toggleWishlist() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _requireLogin("Please login to add to wishlist.");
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

    setState(() {});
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

  void _requireLogin(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Login Required"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/login');
            },
            child: Text("Login"),
          ),
        ],
      ),
    );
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
        if (!snapshot.hasData) return CircularProgressIndicator();
        if (snapshot.data!.docs.isEmpty) {
          return Text("No reviews yet.");
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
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
                    itemBuilder: (_, __) => Icon(Icons.star, color: Colors.amber),
                    itemSize: 18,
                  ),
                  SizedBox(height: 4),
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
    final imageBytes = base64Decode(
        widget.image.padRight((widget.image.length + 3) ~/ 4 * 4, '='));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color.fromARGB(240, 68, 69, 70),
        actions: [
          FutureBuilder<bool>(
            future: isInWishlist(),
            builder: (_, snapshot) {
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
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.memory(imageBytes, height: 200, fit: BoxFit.cover),
            SizedBox(height: 12),
            Text(widget.title,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text("Rs ${widget.price}",
                style: TextStyle(fontSize: 18, color: const Color.fromARGB(255, 255, 87, 179))),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: addToCart,
              child: Text("Add to Cart"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(241, 63, 187, 224)),
            ),
            SizedBox(height: 20),
            Text("Description:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text(widget.description, style: TextStyle(fontSize: 16)),
            Divider(height: 40),
            Text("Write a Review",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            RatingBar.builder(
              initialRating: 0,
              minRating: 1,
              allowHalfRating: true,
              itemCount: 5,
              itemBuilder: (_, __) => Icon(Icons.star, color: Colors.amber),
              onRatingUpdate: (rating) {
                setState(() => _rating = rating);
              },
            ),
            SizedBox(height: 10),
            TextField(
              controller: _reviewController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: "Write your review here...",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: submitReview,
              child: Text("Submit Review"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(241, 63, 187, 224)),
            ),
            Divider(height: 40),
            Text("Customer Reviews",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            buildReviewList(),
          ],
        ),
      ),
    );
  }
}
