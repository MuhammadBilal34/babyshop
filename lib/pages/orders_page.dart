import 'package:firebase_crud/component/myAppbar.dart';
import 'package:firebase_crud/component/myDrawer.dart';
import 'package:firebase_crud/component/mynav.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Please log in to view your orders")),
      );
    }

    final ordersStream = FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .orderBy('timestamp', descending: true)
        .snapshots();

    return Scaffold(
      appBar: MyAppbar( onSearch: (query) {
    // yahan filter logic laga lena local list pe
  },),
      drawer: MyDrawer(),
      body: StreamBuilder<QuerySnapshot>(
        stream: ordersStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text("❌ Error: ${snapshot.error}"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data?.docs ?? [];

          if (orders.isEmpty) {
            return const Center(child: Text("📭 No orders placed yet."));
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final data = orders[index].data() as Map<String, dynamic>?;

              if (data == null) {
                return const ListTile(title: Text("⚠️ Order data missing"));
              }

              final items = (data['items'] as List<dynamic>?) ?? [];
              final total = data['total'] ?? 0;
              final status = data['status'] ?? 'pending';

              return Card(
                margin: const EdgeInsets.all(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Order #${orders[index].id}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...items.map((item) {
                        final name = item['title'] ?? 'Unknown';
                        final price = item['price'] ?? 0;
                        final quantity = item['quantity'] ?? 1;
                        return Text("$name x$quantity - PKR $price");
                      }).toList(),
                      const SizedBox(height: 8),
                      Text("Total: Rs $total"),
                      Text("Status: $status", style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      bottomNavigationBar: MyBottomNav(),
    );
  }
}