import 'dart:convert';

import 'package:firebase_crud/component/myAppbar.dart';
import 'package:firebase_crud/component/myDrawer.dart';
import 'package:firebase_crud/component/mynav.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: MyAppbar(),
      drawer: MyDrawer(),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .collection('wishlist')
                .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Your wishlist is empty."));
          }

          final docs = snapshot.data!.docs;
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              return ListTile(
                leading: Image.memory(
                  base64Decode(
                    (data['image'] ?? '').padRight(
                      ((data['image'] ?? '').length + 3) ~/ 4 * 4,
                      '=',
                    ),
                  ),
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (context, error, stackTrace) =>
                          const Icon(Icons.broken_image),
                ),
                title: Text(data['title']),
                subtitle: Text(
                  data['price'].toString().contains('Rs')
                      ? data['price']
                      : "Rs ${data['price']}",
                ),

                // ✅ no conversion needed if stored as string
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    FirebaseFirestore.instance
                        .collection('users')
                        .doc(uid)
                        .collection('wishlist')
                        .doc(data['title'])
                        .delete();
                  },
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
