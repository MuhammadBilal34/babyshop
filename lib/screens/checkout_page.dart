import 'dart:convert';
import 'package:firebase_crud/component/myAppbar.dart';
import 'package:firebase_crud/component/myDrawer.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  Future<void> placeOrder(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login required")),
      );
      return;
    }

    final cartRef = FirebaseFirestore.instance
        .collection('carts')
        .doc(user.uid)
        .collection('items');

    final cartSnapshot = await cartRef.get();

    if (cartSnapshot.docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cart is empty!")),
      );
      return;
    }

    List<Map<String, dynamic>> items = [];
    double total = 0;
    const double shippingFee = 200; // Fixed delivery fee

    for (var doc in cartSnapshot.docs) {
      final data = doc.data();
      final itemTitle = data['title'] ?? data['name'] ?? 'Unnamed Product';
      final itemPrice = double.tryParse(data['price'].toString()) ?? 0;
      final itemQty = data['quantity'] ?? 1;

      items.add({
        'title': itemTitle,
        'price': itemPrice,
        'quantity': itemQty,
      });

      total += itemPrice * itemQty;
    }

    final grandTotal = total + shippingFee;

    await FirebaseFirestore.instance.collection('orders').add({
      'userId': user.uid,
      'items': items,
      'subtotal': total,
      'shippingFee': shippingFee,
      'total': grandTotal,
      'paymentMethod': 'Cash on Delivery',
      'cardType': null,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'pending',
    });

    for (var doc in cartSnapshot.docs) {
      await doc.reference.delete();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Order placed successfully!")),
    );

    Navigator.pushReplacementNamed(context, '/orders');
  }

  void showPaymentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Select Payment Method",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.money),
              title: const Text("Cash on Delivery"),
              onTap: () {
                Navigator.pop(context);
                placeOrder(context); // your COD method
              },
            ),
            ListTile(
              leading: const Icon(Icons.credit_card),
              title: const Text("Card Payment"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/card-payment'); // ✅ Go to Card Page
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please log in first")),
      );
    }

    final cartStream = FirebaseFirestore.instance
        .collection('carts')
        .doc(user.uid)
        .collection('items')
        .snapshots();

    return Scaffold(
      appBar: MyAppbar(),
      drawer: MyDrawer(),
      body: StreamBuilder<QuerySnapshot>(
        stream: cartStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("No items to checkout"));
          }

          double total = 0;
          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            final price = double.tryParse(data['price'].toString()) ?? 0;
            final qty = data['quantity'] ?? 1;
            total += price * qty;
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final item = docs[index].data() as Map<String, dynamic>;
                    final imageString = item['image'] ?? '';

                    Widget imageWidget;

                    if (imageString.startsWith('http')) {
                      imageWidget = Image.network(
                        imageString,
                        height: 80,
                        width: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.broken_image),
                      );
                    } else {
                      try {
                        final bytes = base64Decode(
                          imageString.padRight((imageString.length + 3) ~/ 4 * 4, '='),
                        );
                        imageWidget = Image.memory(
                          bytes,
                          height: 80,
                          width: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.broken_image),
                        );
                      } catch (e) {
                        imageWidget = const Icon(Icons.broken_image);
                      }
                    }

                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: imageWidget,
                      ),
                      title: Text(item['title'] ?? item['name'] ?? 'Unnamed'),
                      subtitle: Text("PKR ${item['price']} x ${item['quantity']}"),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.pink[50],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Total: PKR ${(total + 200).toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => showPaymentOptions(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text("Place Order", style: TextStyle(fontSize: 16 ,color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
