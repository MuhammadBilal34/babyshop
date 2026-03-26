import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_crud/component/admin_appbar.dart';
import 'package:firebase_crud/component/myAppbar.dart';
import 'package:firebase_crud/component/mydrawer.dart';
import 'package:firebase_crud/component/admindrawer.dart';
import 'package:firebase_crud/component/mynav.dart';
import 'package:firebase_crud/pages/feeding_view_page.dart';

class FeedingPage extends StatefulWidget {
  const FeedingPage({super.key});

  @override
  State<FeedingPage> createState() => _FeedingPageState();
}

class _FeedingPageState extends State<FeedingPage> {
  Map<String, List<Map<String, dynamic>>> bathData = {};
  bool isAdmin = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    loadRole();
    fetchBathData();
  }

  Future<void> loadRole() async {
    final prefs = await SharedPreferences.getInstance();
    final bool? role = prefs.getBool('isAdmin');
    setState(() {
      isAdmin = role ?? false;
    });
  }

  Future<void> fetchBathData() async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('categories')
          .doc('Feeding')
          .collection('products')
          .get();

      Map<String, List<Map<String, dynamic>>> data = {};
      for (var doc in snapshot.docs) {
        var item = doc.data() as Map<String, dynamic>;
        String brand = item['brand'] ?? 'Unknown';

        if (!data.containsKey(brand)) data[brand] = [];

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
        bathData = data;
      });
    } catch (e) {
      print('Error: $e');
    }
  }

  Map<String, List<Map<String, dynamic>>> get filteredBathData {
    if (_searchQuery.isEmpty) return bathData;
    final Map<String, List<Map<String, dynamic>>> filtered = {};
    bathData.forEach((brand, items) {
      final matching = items.where((product) {
        final name = product['name'].toString().toLowerCase();
        final brandName = product['brand'].toString().toLowerCase();
        return name.contains(_searchQuery.toLowerCase()) ||
            brandName.contains(_searchQuery.toLowerCase());
      }).toList();
      if (matching.isNotEmpty) filtered[brand] = matching;
    });
    return filtered;
  }

  Future<void> updateProduct(String id, String name, String price) async {
    await FirebaseFirestore.instance
        .collection('categories')
        .doc('Feeding')
        .collection('products')
        .doc(id)
        .update({'name': name, 'price': double.tryParse(price) ?? 0.0});
    fetchBathData();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Updated")));
  }

  Future<void> deleteProduct(String id) async {
    await FirebaseFirestore.instance
        .collection('categories')
        .doc('Feeding')
        .collection('products')
        .doc(id)
        .delete();
    fetchBathData();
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
              final bytes = await pickedFile!.readAsBytes();
              setModalState(() {
                base64Image = base64Encode(bytes); // 🔥 Update UI in dialog
              });
               setState(() {
                base64Image = base64Encode(bytes); // 🔥 Update UI in dialog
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
                        ? Image.memory(
                            base64Decode(base64Image),
                            height: 100,
                            width: 100,
                            fit: BoxFit.cover,
                          )
                        : Icon(Icons.image, size: 100, color: Colors.grey),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(labelText: "Name"),
                  ),
                  TextField(
                    controller: priceCtrl,
                    decoration: InputDecoration(labelText: "Price"),
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () async {
                  await FirebaseFirestore.instance
                      .collection('categories')
                      .doc('Travel')
                      .collection('products')
                      .doc(id)
                      .update({
                    'name': nameCtrl.text,
                    'price': double.tryParse(priceCtrl.text) ?? 0.0,
                    'image': base64Image,
                  });

                  fetchBathData(); // update data on page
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
        builder: (_) => FeedingViewPage(
          productId: product['id'].toString(),
          title: product['name'].toString(),
          price: double.tryParse(product['price'].toString()) ?? 0.0,
          image: product['image'].toString(),
          description: product['description'].toString(),
        ),
      ),
    );
  },
  // icon: const Icon(Icons.),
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
        child: bathData.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                children: filteredBathData.entries.map((entry) {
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
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(8),
                                              child: Image.memory(
              base64Decode(product['image']),
              height: 100,
              errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image),
            ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(product['name'],
                                                      style: TextStyle(
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 16)),
                                                  Text(
                                                    product['description'] ??
                                                        "No description",
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  Text("Price: Rs ${product['price']}",
                                                      style: TextStyle(
                                                          color: Colors.black87,
                                                          fontWeight: FontWeight.w500)),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              icon: Icon(Icons.info_outline,
                                                  color: Colors.grey),
                                              onPressed: () =>
                                                  showProductDetails(product),
                                            ),
                                            IconButton(
                                              icon:
                                                  Icon(Icons.edit, color: Colors.blue),
                                              onPressed: () => _showEditDialog(
                                                  product['id'],
                                                  product['name'],
                                                  product['price'],
                                                  product['image'],
                                                  ),
                                            ),
                                            IconButton(
                                              icon:
                                                  Icon(Icons.delete, color: Colors.red),
                                              onPressed: () =>
                                                  deleteProduct(product['id']),
                                            ),
                                          ],
                                        )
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
                                    width: 150,
                                    margin: EdgeInsets.only(right: 6),
                                    child: Card(
                                      color: Colors.white,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(15)),
                                      elevation: 3,
                                      child: Column(
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding: const EdgeInsets.all(8.0),
                                              child: Image.memory(
              base64Decode(product['image']),
              height: 100,
              errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image),
            ),
                                            ),
                                          ),
                                          Text(product['name'],
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                          Text("Rs. ${product['price']}",
                                              style: TextStyle(
                                                  color: Colors.blue,
                                                  fontWeight: FontWeight.bold)),
                                          IconButton(
                                            icon: Icon(Icons.info_outline,
                                                color: Colors.grey),
                                            onPressed: () =>
                                                showProductDetails(product),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                      const SizedBox(height: 16),
                    ],
                  );
                }).toList(),
              ),
      ),
    );
  }
}

//   Map<String, List<Map<String, dynamic>>> feedingData = {};
//   bool isAdmin = false;
//   String _searchQuery = '';

//   @override
//   void initState() {
//     super.initState();
//     loadRole();
//     fetchFeedingData();
//   }

//   Future<void> loadRole() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       isAdmin = prefs.getBool('isAdmin') ?? false;
//     });
//   }

//   Future<void> fetchFeedingData() async {
//     final snapshot = await FirebaseFirestore.instance
//         .collection('categories')
//         .doc('Feeding')
//         .collection('products')
//         .get();

//     Map<String, List<Map<String, dynamic>>> data = {};
//     for (var doc in snapshot.docs) {
//       final item = doc.data() as Map<String, dynamic>;
//       final brand = item['brand'] ?? 'Unknown';

//       data.putIfAbsent(brand, () => []).add({
//         'id': doc.id,
//         'name': item['name'] ?? '',
//         'price': double.tryParse(item['price'].toString()) ?? 0.0,
//         'image': item['image'] ?? '',
//         'description': item['description'] ?? '',
//         'brand': brand,
//       });
//     }

//     setState(() {
//       feedingData = data;
//     });
//   }

//   Future<void> addToCart(Map<String, dynamic> product) async {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Please login to add to cart")),
//       );
//       return;
//     }

//     final cartRef = FirebaseFirestore.instance
//         .collection('carts')
//         .doc(user.uid)
//         .collection('items')
//         .doc(product['id']);

//     final existing = await cartRef.get();
//     if (existing.exists) {
//       await cartRef.update({'quantity': FieldValue.increment(1)});
//     } else {
//       await cartRef.set({
//         'name': product['name'],
//         'image': product['image'],
//         'price': product['price'],
//         'quantity': 1,
//       });
//     }

//     ScaffoldMessenger.of(context)
//         .showSnackBar(SnackBar(content: Text("Added to cart")));
//   }

//   Map<String, List<Map<String, dynamic>>> get filteredFeedingData {
//     if (_searchQuery.isEmpty) return feedingData;
//     final Map<String, List<Map<String, dynamic>>> filtered = {};
//     feedingData.forEach((brand, items) {
//       final matching = items.where((p) =>
//           p['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
//           p['brand'].toString().toLowerCase().contains(_searchQuery.toLowerCase()))
//           .toList();
//       if (matching.isNotEmpty) filtered[brand] = matching;
//     });
//     return filtered;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       drawer: isAdmin ? Admindrawer() : MyDrawer(),
//       appBar: isAdmin
//           ? AdminAppbar()
//           : MyAppbar(
//               onSearch: (query) {
//                 setState(() {
//                   _searchQuery = query;
//                 });
//               },
//             ),
//       bottomNavigationBar: isAdmin ? null : MyBottomNav(),
//       body: Container(
//         color: const Color(0xFFFDFDFD),
//         padding: const EdgeInsets.all(16),
//         child: feedingData.isEmpty
//             ? const Center(child: CircularProgressIndicator())
//             : ListView(
//                 children: filteredFeedingData.entries.map((entry) {
//                   final brand = entry.key;
//                   final products = entry.value;

//                   return Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         brand,
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       SizedBox(
//                         height: 290,
//                         child: ListView.builder(
//                           scrollDirection: Axis.horizontal,
//                           itemCount: products.length,
//                           itemBuilder: (context, index) {
//                             final product = products[index];
//                             return Container(
//                               width: 170,
//                               margin: EdgeInsets.only(right: 10),
//                               child: Card(
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(15),
//                                 ),
//                                 elevation: 4,
//                                 child: Padding(
//                                   padding: const EdgeInsets.all(8),
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                                     children: [
//                                       Container(
//                                         height: 100,
//                                         decoration: BoxDecoration(
//                                           borderRadius: BorderRadius.circular(10),
//                                           color: Colors.grey.shade200,
//                                         ),
//                                         child: ClipRRect(
//                                           borderRadius: BorderRadius.circular(10),
//                                           child: Image.memory(
//                                             base64Decode(product['image']),
//                                             fit: BoxFit.cover,
//                                             errorBuilder: (_, __, ___) =>
//                                                 Icon(Icons.broken_image),
//                                           ),
//                                         ),
//                                       ),
//                                       const SizedBox(height: 8),
//                                       Text(
//                                         product['name'],
//                                         maxLines: 1,
//                                         overflow: TextOverflow.ellipsis,
//                                         style: TextStyle(
//                                             fontWeight: FontWeight.bold,
//                                             fontSize: 14),
//                                       ),
//                                       Text(
//                                         "Rs. ${product['price']}",
//                                         style: TextStyle(
//                                             color: Colors.blue,
//                                             fontWeight: FontWeight.w600,
//                                             fontSize: 13),
//                                       ),
//                                       const Spacer(),
//                                       Row(
//                                         children: [
//                                           Expanded(
//                                             child: ElevatedButton(
//                                               onPressed: () => addToCart(product),
//                                               style: ElevatedButton.styleFrom(
//                                                 backgroundColor:
//                                                     Colors.lightBlue.shade100,
//                                                 padding: EdgeInsets.symmetric(
//                                                     horizontal: 0),
//                                                 shape: RoundedRectangleBorder(
//                                                   borderRadius:
//                                                       BorderRadius.circular(8),
//                                                 ),
//                                               ),
//                                               child: Text("Add",
//                                                   style: TextStyle(fontSize: 11)),
//                                             ),
//                                           ),
//                                           const SizedBox(width: 4),
//                                           Expanded(
//                                             child: OutlinedButton(
//                                               onPressed: () {
//                                                 Navigator.push(
//                                                   context,
//                                                   MaterialPageRoute(
//                                                     builder: (_) => FeedingViewPage(
//                                                       productId: product['id'],
//                                                       title: product['name'],
//                                                       price: product['price'].toString(),
//                                                       image: product['image'],
//                                                       description: product['description'],
//                                                     ),
//                                                   ),
//                                                 );
//                                               },
//                                               style: OutlinedButton.styleFrom(
//                                                 padding:
//                                                     EdgeInsets.symmetric(horizontal: 0),
//                                                 side: BorderSide(
//                                                     color: Colors.lightBlue),
//                                                 shape: RoundedRectangleBorder(
//                                                   borderRadius:
//                                                       BorderRadius.circular(8),
//                                                 ),
//                                               ),
//                                               child: Text("More",
//                                                   style: TextStyle(fontSize: 11)),
//                                             ),
//                                           ),
//                                         ],
//                                       )
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                     ],
//                   );
//                 }).toList(),
//               ),
//       ),
//     );
//   }
// }
