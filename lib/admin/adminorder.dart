import 'package:firebase_crud/component/admin_appbar.dart';
import 'package:firebase_crud/component/admindrawer.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Adminorder extends StatefulWidget {
  const Adminorder({Key? key}) : super(key: key);

  @override
  _AdminorderState createState() => _AdminorderState();
}

class _AdminorderState extends State<Adminorder> {
  final List<String> validStatuses = [
    'pending',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
  ];

  void deleteOrder(String orderId) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(orderId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🗑️ Order deleted successfully")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed to delete order: $e")),
      );
    }
  }

  Future<String> getUserInfo(String userId) async {
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          return data['name'] ?? data['email'] ?? 'Unknown User';
        }
      }
      return 'Unknown User';
    } catch (e) {
      return 'Unknown User';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersStream = FirebaseFirestore.instance
        .collection('orders')
        .orderBy('timestamp', descending: true)
        .snapshots();

    return Scaffold(
      appBar: AdminAppbar(),
      drawer: Admindrawer(),
      body: Row(
        children: [
          // Container(
          //   width: 220,
          //   color: const Color.fromARGB(255, 255, 240, 245),
          //   child: Column(
          //     children: [
          //       const DrawerHeader(
          //         decoration: BoxDecoration(color: Colors.pink),
          //         child: Center(
          //           child: Text(
          //             'BabyShopHub Admin',
          //             style: TextStyle(fontSize: 20, color: Colors.white),
          //           ),
          //         ),
          //       ),
          //       Expanded(
          //         child: SingleChildScrollView(
          //           child: Column(
          //             children: [
          //               ListTile(
          //                 leading: const Icon(Icons.dashboard, color: Colors.pink),
          //                 title: const Text('Dashboard'),
          //                 onTap: () => Navigator.pushReplacementNamed(context, '/adminhome'),
          //               ),
          //               ListTile(
          //                 leading: const Icon(Icons.shopping_bag, color: Colors.pink),
          //                 title: const Text('Add Categories Products'),
          //                 onTap: () => Navigator.pushNamed(context, '/addproduct'),
          //               ),
          //               ListTile(
          //                 leading: const Icon(Icons.receipt, color: Colors.pink),
          //                 title: const Text('Orders'),
          //                 onTap: () => Navigator.pushNamed(context, '/adminorders'),
          //               ),
          //               ExpansionTile(
          //                 leading: const Icon(Icons.category, color: Colors.pink),
          //                 title: const Text('Categories'),
          //                 children: [
          //                   ListTile(title: const Text('Clothing'), onTap: () => Navigator.pushNamed(context, '/clothing')),
          //                   ListTile(title: const Text('Toys'), onTap: () => Navigator.pushNamed(context, '/toys')),
          //                   ListTile(title: const Text('Diapers'), onTap: () => Navigator.pushNamed(context, '/diapers')),
          //                   ListTile(title: const Text('Bath and Safety'), onTap: () => Navigator.pushNamed(context, '/bath')),
          //                   ListTile(title: const Text('Feeding'), onTap: () => Navigator.pushNamed(context, '/feeding')),
          //                   ListTile(title: const Text('Travel'), onTap: () => Navigator.pushNamed(context, '/travel')),
          //                 ],
          //               ),
          //               ListTile(
          //                 leading: const Icon(Icons.logout, color: Colors.pink),
          //                 title: const Text('Logout'),
          //                 onTap: () => Navigator.pushReplacementNamed(context, '/login'),
          //               ),
          //             ],
          //           ),
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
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
                  return const Center(child: Text("📬 No orders found."));
                }

                return ListView.builder(
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final orderDoc = orders[index];
                    final data = orderDoc.data() as Map<String, dynamic>?;

                    if (data == null) {
                      return const ListTile(title: Text("⚠️ Order data missing"));
                    }

                    final items = (data['items'] as List<dynamic>?) ?? [];
                    final total = data['total'] ?? 0;
                    final rawStatus = data['status'] ?? 'pending';
                    final userId = data['userId'] ?? 'Unknown';
                    final trimmedStatus = rawStatus.toString().trim();
                    final currentStatus = validStatuses.contains(trimmedStatus)
                        ? trimmedStatus
                        : 'pending';

                    return FutureBuilder<String>(
                      future: getUserInfo(userId),
                      builder: (context, userSnapshot) {
                        final userInfo = userSnapshot.data ?? 'Loading...';

                        return Card(
                          margin: const EdgeInsets.all(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Order #${orderDoc.id}",
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text("Delete Order"),
                                            content: const Text("Are you sure you want to delete this order?"),
                                            actions: [
                                              TextButton(
                                                child: const Text("Cancel"),
                                                onPressed: () => Navigator.of(ctx).pop(),
                                              ),
                                              TextButton(
                                                child: const Text("Delete"),
                                                onPressed: () {
                                                  deleteOrder(orderDoc.id);
                                                  Navigator.of(ctx).pop();
                                                },
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                                Text("👤 User: $userInfo", style: const TextStyle(color: Colors.blueGrey)),
                                const SizedBox(height: 8),
                                ...items.map((item) {
                                  final name = item['title'] ?? 'Unknown';
                                  final price = item['price'] ?? 0;
                                  final quantity = item['quantity'] ?? 1;
                                  return Text("$name x$quantity - PKR $price");
                                }).toList(),
                                const SizedBox(height: 8),
                                Text("Total: PKR $total",
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text("Status: $currentStatus",
                                        style: const TextStyle(color: Colors.grey)),
                                    DropdownButton<String>(
                                      value: currentStatus,
                                      items: validStatuses
                                          .map((s) => DropdownMenuItem(
                                                value: s,
                                                child: Text(s),
                                              ))
                                          .toList(),
                                      onChanged: (newStatus) {
                                        if (newStatus != null) {
                                          FirebaseFirestore.instance
                                              .collection('orders')
                                              .doc(orderDoc.id)
                                              .update({'status': newStatus.trim()});
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
