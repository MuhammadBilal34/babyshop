
// 💡 Same imports as before
import 'dart:convert';
import 'dart:io';
import 'package:firebase_crud/pages/clothing_view_page.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:firebase_crud/component/myAppbar.dart';
import 'package:firebase_crud/component/mydrawer.dart';
import 'package:firebase_crud/component/mynav.dart';
import 'package:firebase_crud/component/admindrawer.dart';
import 'package:firebase_crud/component/admin_appbar.dart';

class ClothingPage extends StatefulWidget {
  const ClothingPage({super.key});

  @override
  State<ClothingPage> createState() => _ClothingPageState();
}

class _ClothingPageState extends State<ClothingPage> {
  Map<String, List<Map<String, dynamic>>> clothingData = {};
  bool isAdmin = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadRole();
    fetchClothingData();
  }

  Future<void> loadRole() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isAdmin = prefs.getBool('isAdmin') ?? false;
    });
  }

  Future<void> fetchClothingData() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('categories')
          .doc('clothing')
          .collection('products')
          .get();

      Map<String, List<Map<String, dynamic>>> data = {};
      for (var doc in snapshot.docs) {
        var item = doc.data() as Map<String, dynamic>;
        String brand = item['brand'] ?? 'Unknown';

        data.putIfAbsent(brand, () => []);
        data[brand]!.add({
          'id': doc.id,
          'name': item['name'] ?? '',
          'price': double.tryParse(item['price'].toString()) ?? 0.0,
          'image': item['image'] ?? '',
          'description': item['description'] ?? '',
          'brand': brand,
        });
      }

      setState(() {
        clothingData = data;
      });
    } catch (e) {
      print('Error: $e');
    }
  }

  // 🔍 FILTERED RESULTS for search
  Map<String, List<Map<String, dynamic>>> get filteredClothingData {
    if (_searchQuery.isEmpty) return clothingData;

    final Map<String, List<Map<String, dynamic>>> filtered = {};
    clothingData.forEach((brand, items) {
      final matching = items.where((product) {
        final name = product['name'].toString().toLowerCase();
        final brandName = product['brand'].toString().toLowerCase();
        return name.contains(_searchQuery.toLowerCase()) ||
               brandName.contains(_searchQuery.toLowerCase());
      }).toList();

      if (matching.isNotEmpty) {
        filtered[brand] = matching;
      }
    });
    return filtered;
  }

  Future<void> deleteProduct(String id) async {
    await FirebaseFirestore.instance
        .collection('categories')
        .doc('clothing')
        .collection('products')
        .doc(id)
        .delete();
    fetchClothingData();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Deleted")));
  }

  void _showEditDialog(String id, String oldName, dynamic oldPrice, String oldImage) {
    final nameCtrl = TextEditingController(text: oldName);
    final priceCtrl = TextEditingController(text: oldPrice.toString());
    String base64Image = oldImage;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            Future<void> pickImage() async {
              final picker = ImagePicker();
              final pickedFile = await picker.pickImage(source: ImageSource.gallery);
              if (pickedFile != null) {
                final bytes = await pickedFile.readAsBytes();
                setModalState(() {
                  base64Image = base64Encode(bytes);
                });
                setState(() {
                  base64Image = base64Encode(bytes);
                });
              }
            }

            return AlertDialog(
              title: Text("Edit Product"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: pickImage,
                      child: base64Image.isNotEmpty
                          ? Image.memory(base64Decode(base64Image), height: 100, width: 100)
                          : Icon(Icons.image, size: 100),
                    ),
                    TextField(controller: nameCtrl, decoration: InputDecoration(labelText: "Name")),
                    TextField(
                      controller: priceCtrl,
                      decoration: InputDecoration(labelText: "Price"),
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                ElevatedButton(
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection('categories')
                        .doc('clothing')
                        .collection('products')
                        .doc(id)
                        .update({
                      'name': nameCtrl.text,
                      'price': double.tryParse(priceCtrl.text) ?? 0.0,
                      'image': base64Image,
                    });
                    fetchClothingData();
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text("Product Updated")));
                  },
                  child: Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void showProductDetails(Map<String, dynamic> product) async {
    final user = FirebaseAuth.instance.currentUser;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(product['name']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.memory(base64Decode(product['image']), height: 100),
            Text('Rs. ${product['price']}'),
            Text(product['description'] ?? 'No description'),
          ],
        ),
        actions: [
          // TextButton(onPressed: () => Navigator.pop(context), child: Text("Close")),
        ElevatedButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ClothingViewPage(
          productId: product['id'].toString(),
          title: product['name'].toString(),
          price: double.tryParse(product['price'].toString()) ?? 0.0,
          image: product['image'].toString(),
          description: product['description'].toString(),
        ),
      ),
    );
  },
  // icon: const Icon(Icons.lightbulb_outline),
  label: const Text("Read More"),
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.white,
    foregroundColor: const Color(0xFF78C1F3),
  ),
),


          if (!isAdmin)
            ElevatedButton(
              onPressed: () async {
                if (user == null) return;
                final cartRef = FirebaseFirestore.instance
                    .collection('carts')
                    .doc(user.uid)
                    .collection('items')
                    .doc(product['id']);
                final cartItem = await cartRef.get();

                if (cartItem.exists) {
                  await cartRef.update({'quantity': FieldValue.increment(1)});
                } else {
                  await cartRef.set({
                    'name': product['name'],
                    'image': product['image'],
                    'price': product['price'],
                    'quantity': 1,
                  });
                }
                Navigator.pop(context);
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text("Added to cart")));
              },
              child: Text("Add to Cart"),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: isAdmin ? Admindrawer() : MyDrawer(),
      appBar: isAdmin
          ? AdminAppbar()
          : MyAppbar(
              onSearch: (query) {
                setState(() {
                  _searchQuery = query;
                });
              },
            ),
      bottomNavigationBar: isAdmin ? null : MyBottomNav(),
      body: Container(
        color: const Color(0xFFFDFDFD),
        padding: const EdgeInsets.all(16),
        child: clothingData.isEmpty
            ? Center(child: CircularProgressIndicator())
            : ListView(
                children: filteredClothingData.entries.map((entry) {
                  String brand = entry.key;
                  List<Map<String, dynamic>> products = entry.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(brand,
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                      const SizedBox(height: 8),
                      isAdmin
                          ? Column(
                              children: products.map((product) {
                                return Card(
                                  child: ListTile(
                                    leading: Image.memory(
                                      base64Decode(product['image']),
                                      width: 60,
                                      fit: BoxFit.cover,
                                    ),
                                    title: Text(product['name']),
                                    subtitle: Text("Rs ${product['price']}"),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: Icon(Icons.info),
                                          onPressed: () => showProductDetails(product),
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.edit,color:Colors.blue),
                                          onPressed: () => _showEditDialog(
                                              product['id'],
                                              product['name'],
                                              product['price'],
                                              product['image']),
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.delete,color: Colors.red,),
                                          onPressed: () => deleteProduct(product['id']),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            )
                          : SizedBox(
                              height: 240,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: products.length,
                                itemBuilder: (context, index) {
                                  final product = products[index];
                                  return Container(
                                    width: 160,
                                    margin: EdgeInsets.only(right: 10),
                                    child: Card(
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12)),
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: Image.memory(
                                              base64Decode(product['image']),
                                              fit: BoxFit.cover,
                                              height: 100,
                                            ),
                                          ),
                                          Text(product['name'],
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                          Text("Rs. ${product['price']}",style: TextStyle(
                                                          color: Colors.blue,
                                                          fontWeight: FontWeight.w500)),
                                          IconButton(
                                            icon: Icon(Icons.info_outline),
                                            onPressed: () =>
                                                showProductDetails(product),
                                          )
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                      SizedBox(height: 16),
                    ],
                  );
                }).toList(),
              ),
      ),
    );
  }
}
