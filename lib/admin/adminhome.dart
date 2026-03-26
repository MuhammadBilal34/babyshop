
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_crud/component/admin_appbar.dart';
import 'package:firebase_crud/component/admindrawer.dart';

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  // All categories to count products from
  final List<String> categories = const [
    'clothing', 'Toys', 'Diapers', 'Bath', 'Feeding', 'Travel'
  ];

  // Helper: Stream for total product count from all categories
  Stream<int> getTotalProductCount() async* {
    while (true) {
      int total = 0;
      for (String cat in categories) {
        var snap = await FirebaseFirestore.instance
            .collection('categories')
            .doc(cat)
            .collection('products')
            .get();
        total += snap.docs.length;
      }
      yield total;
      await Future.delayed(Duration(seconds: 5)); // update every 5 seconds
    }
  }

  Stream<int> getTotalOrdersCount() {
    return FirebaseFirestore.instance.collection('orders').snapshots().map(
        (snapshot) => snapshot.docs.length);
  }

  Stream<int> getTotalUsersCount() {
    return FirebaseFirestore.instance.collection('users').snapshots().map(
        (snapshot) => snapshot.docs.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AdminAppbar(),
      drawer: Admindrawer(),
      body: Row(
        children: [
          Expanded(
            child: Container(
              color: Color(0xFFFFF1F3),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome Admin',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color:  const Color.fromARGB(238, 240, 86, 175),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Dashboard Overview:',
                    style: TextStyle(fontSize: 18,color: Colors.black),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      // LIVE TOTAL PRODUCTS
                      StreamBuilder<int>(
                        stream: getTotalProductCount(),
                        builder: (context, snapshot) {
                          final count = snapshot.data ?? 0;
                          return _buildDashboardCard('Total Products', Icons.shopping_bag, count);
                        },
                      ),

                      // LIVE TOTAL ORDERS
                      StreamBuilder<int>(
                        stream: getTotalOrdersCount(),
                        builder: (context, snapshot) {
                          final count = snapshot.data ?? 0;
                          return _buildDashboardCard('Total Orders', Icons.receipt, count);
                        },
                      ),

                      // LIVE TOTAL USERS
                      StreamBuilder<int>(
                        stream: getTotalUsersCount(),
                        builder: (context, snapshot) {
                          final count = snapshot.data ?? 0;
                          return _buildDashboardCard('Users', Icons.people, count);
                        },
                      ),
                    ],
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDashboardCard(String title, IconData icon, int count) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        width: 250,
        height: 125,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Icon(icon, size: 36, color: const Color.fromARGB(238, 240, 86, 175)),
            Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(count.toString(), style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
