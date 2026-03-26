

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CardPaymentPage extends StatefulWidget {
  const CardPaymentPage({super.key});

  @override
  State<CardPaymentPage> createState() => _CardPaymentPageState();
}

class _CardPaymentPageState extends State<CardPaymentPage> {
  final _formKey = GlobalKey<FormState>();

  final cardNumberController = TextEditingController();
  final expiryMonthController = TextEditingController();
  final expiryYearController = TextEditingController();
  final nameOnCardController = TextEditingController();
  final cvvController = TextEditingController();

  bool isLoading = false;

  Future<void> simulatePayment() async {
    if (_formKey.currentState!.validate()) {
      final currentYear = DateTime.now().year % 100; // yy format
      final currentMonth = DateTime.now().month;

      final int enteredMonth = int.tryParse(expiryMonthController.text) ?? 0;
      final int enteredYear = int.tryParse(expiryYearController.text) ?? 0;

      if (enteredYear < currentYear ||
          (enteredYear == currentYear && enteredMonth < currentMonth)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Card is expired")),
        );
        return;
      }

      setState(() => isLoading = true);

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login required")),
        );
        setState(() => isLoading = false);
        return;
      }

      try {
        final cartRef = FirebaseFirestore.instance
            .collection('carts')
            .doc(user.uid)
            .collection('items');

        final cartSnapshot = await cartRef.get();

        if (cartSnapshot.docs.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Cart is empty!")),
          );
          setState(() => isLoading = false);
          return;
        }

        List<Map<String, dynamic>> items = [];
        double total = 0;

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

        // Save order to Firestore
        await FirebaseFirestore.instance.collection('orders').add({
          'userId': user.uid,
          'items': items,
          'total': total,
          'paymentMethod': 'Card',
          'cardLast4': cardNumberController.text.trim().substring(cardNumberController.text.length - 4),
          'timestamp': FieldValue.serverTimestamp(),
          'status': 'Paid',
        });

        // Clear cart
        for (var doc in cartSnapshot.docs) {
          await doc.reference.delete();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment successful. Order placed!")),
        );

        Navigator.pushNamedAndRemoveUntil(context, '/orders', (route) => false);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Enter Card Details"),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Text("Card number"),
              TextFormField(
                controller: cardNumberController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: "0000 0000 0000 0000",
                ),
                validator: (val) => val!.length < 16 ? 'Enter valid card number' : null,
              ),
              const SizedBox(height: 16),
              const Text("Expiry date"),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: expiryMonthController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: "MM"),
                      validator: (val) {
                        final month = int.tryParse(val ?? '');
                        if (month == null || month < 1 || month > 12) {
                          return 'Invalid month';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: expiryYearController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: "YY"),
                      validator: (val) {
                        final year = int.tryParse(val ?? '');
                        if (year == null || year < 0 || year > 99) {
                          return 'Invalid year';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text("Name on card"),
              TextFormField(
                controller: nameOnCardController,
                decoration: const InputDecoration(hintText: "John Doe"),
                validator: (val) => val!.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 16),
              const Text("Card security code (CVV)"),
              TextFormField(
                controller: cvvController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: "123"),
                validator: (val) => val!.length != 3 ? 'Enter 3-digit CVV' : null,
              ),
              const SizedBox(height: 24),
              isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: simulatePayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text("Simulate Payment", style: TextStyle(color: Colors.black)),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
