import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crud/component/myAppbar.dart';
import 'package:firebase_crud/component/mydrawer.dart';
import 'package:firebase_crud/component/mynav.dart';
import 'package:firebase_crud/component/flash_sale_timer.dart';
import 'package:firebase_crud/component/why_best_section.dart';
import 'package:firebase_crud/screens/product_detail_page.dart';
import 'package:firebase_crud/screens/offer_page.dart';

class BabyShopHomePage extends StatefulWidget {
  const BabyShopHomePage({super.key});

  @override
  State<BabyShopHomePage> createState() => _BabyShopHomePageState();
}

class _BabyShopHomePageState extends State<BabyShopHomePage> {
  final String? uid = FirebaseAuth.instance.currentUser?.uid;
  String _searchQuery = '';
  late Future<List<Map<String, dynamic>>> _allProductsFuture;

  @override
  void initState() {
    super.initState();
    _allProductsFuture = getAllProducts();
  }

  Future<List<Map<String, dynamic>>> getAllProducts() async {
    final categories = [
      'clothing',
      'Toys',
      'Diapers',
      'Feeding',
      'Bath',
      'Travel',
      'Shoes'
    ];
    List<Map<String, dynamic>> allProducts = [];

    for (String category in categories) {
      try {
        final snapshot = await FirebaseFirestore.instance
            .collection('categories')
            .doc(category)
            .collection('products')
            .get();

        final products = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'category': category,
            'name': data['name'] ?? '',
            'price': 'PKR ${data['price'] ?? 0}',
            'numericprice': (data['price'] ?? 0).toDouble(),
            'image': data['image'] ?? '',
            'description': data['description'] ?? '',
          };
        }).toList();

        allProducts.addAll(products);
      } catch (e) {
        debugPrint("Error fetching category $category: $e");
      }
    }

    // Limit products to the first 10
    return allProducts.take(10).toList();
  }

  Future<void> addToCart(String name, String price, String image) async {
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please log in to add items to cart.")),
      );
      return;
    }

    final cartRef = FirebaseFirestore.instance
        .collection('carts')
        .doc(uid)
        .collection('items')
        .doc(name);

    final snapshot = await cartRef.get();
    final cleanedPrice = price.replaceAll(RegExp(r'[^\d.]'), '');
    final numericPrice = double.tryParse(cleanedPrice) ?? 0;

    if (snapshot.exists) {
      await cartRef.update({'quantity': FieldValue.increment(1)});
    } else {
      await cartRef.set({
        'name': name,
        'price': numericPrice,
        'image': image,
        'quantity': 1,
      });
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Added to cart successfully!")),
    );
  }

  Future<bool> isInWishlist(String title) async {
    if (uid == null) return false;
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('wishlist')
        .doc(title)
        .get();
    return doc.exists;
  }

  Future<void> toggleWishlist(String title, String price, String image) async {
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please log in to use wishlist.")),
      );
      return;
    }

    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('wishlist')
        .doc(title);

    final snapshot = await docRef.get();
    if (snapshot.exists) {
      await docRef.delete();
    } else {
      await docRef.set({'title': title, 'price': price, 'image': image});
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(snapshot.exists
            ? "Removed from wishlist!"
            : "Added to wishlist!"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MyAppbar(
        onSearch: (query) {
          if (mounted) {
            setState(() {
              _searchQuery = query;
            });
          }
        },
      ),
      drawer: MyDrawer(),
      backgroundColor: const Color.fromARGB(255, 245, 245, 245), // Cinematic Blue
      body: SafeArea(
        child: FutureBuilder<List<Map<String, dynamic>>>( 
          future: _allProductsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("No products found."));
            }

            final filteredProducts = _searchQuery.isEmpty
                ? snapshot.data!
                : snapshot.data!
                    .where((product) => product['name']
                        .toLowerCase()
                        .contains(_searchQuery.toLowerCase()))
                    .toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Banner
                  Container(
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 240, 132, 195).withOpacity(0.8), // Red Light Dark
                      borderRadius: BorderRadius.circular(18),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Welcome Back! ",
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                              const SizedBox(height: 8),
                              const Text("Enjoy up to 30% OFF",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const OfferPage())),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text("Shop Now",
                                    style: TextStyle(fontSize: 16)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset('assets/image/animatedbaby1.png',
                              height: 140),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Flash Sale Timer
                  FutureBuilder<DocumentSnapshot>(
                    future: FirebaseFirestore.instance
                        .collection('settings')
                        .doc('flashSale')
                        .get(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData || !snapshot.data!.exists) {
                        return const Text("No flash sale.");
                      }

                      final data =
                          snapshot.data!.data() as Map<String, dynamic>? ?? {};
                      final Timestamp? endTimeStamp = data['endTime'];
                      if (endTimeStamp == null) return const SizedBox();

                      final endTime = endTimeStamp.toDate();
                      return FlashSaleCountdown(endTime: endTime);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Product Section
                  const Text("Products",
                      style: TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w600, color: Colors.white)),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.7,
                    ),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = filteredProducts[index];
                      return _buildProduct(
                        product['id'],
                        product['name'],
                        product['price'],
                        product['image'],
                        product['description'],
                      );
                    },
                  ),
                  const SizedBox(height: 24),

                  // Categories
                  const Text("Categories",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.white)),
                  const SizedBox(height: 16),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildCategoryItem(
                            context, "Clothing", Icons.child_care, Colors.orange[300]!),
                        _buildCategoryItem(
                            context, "Toys", Icons.toys, const Color.fromARGB(255, 168, 171, 172)!),
                        _buildCategoryItem(context, "Diapers",
                            Icons.baby_changing_station, Colors.brown[300]!),
                        _buildCategoryItem(context, "Feeding",
                            Icons.local_drink, Colors.teal[300]!),
                        _buildCategoryItem(context, "Bath & Safety",
                            Icons.shower, const Color.fromARGB(255, 128, 128, 128)!),
                        _buildCategoryItem(context, "Travel",
                            Icons.stroller, Colors.green[300]!),
                        _buildCategoryItem(context, "Shoes",
                            Icons.directions_run, Colors.purple[300]!),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: MyBottomNav(),
    );
  }

  Widget _buildProduct(
      String productId, String title, String price, String image, String description) {
    return FutureBuilder<bool>( 
      future: isInWishlist(title),
      builder: (context, snapshot) {
        final isWishlisted = snapshot.data ?? false;

        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: const Color.fromARGB(255, 229, 145, 197).withOpacity(0.3)),
          ),
          elevation: 6,
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailPage(
                    productId: productId, title: title, price: price, image: image, description: description,
                  ),
                ),
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                 child: image.isNotEmpty
    ? Image.memory(
        base64Decode(image),
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
      )
    : Image.network(
        'https://via.placeholder.com/150',
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
      ),

                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                      const SizedBox(height: 4),
                      Text(price,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => toggleWishlist(title, price, image),
                            icon: Icon(
                                isWishlisted
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.red),
                          ),
                          IconButton(
                            onPressed: () => addToCart(title, price, image),
                            icon: const Icon(Icons.add_shopping_cart,
                                color: Colors.green),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryItem(
      BuildContext context, String categoryName, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: GestureDetector(
        onTap: () {
          // TODO: Add category navigation page
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Opening $categoryName category soon!")),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: Colors.white),
              const SizedBox(height: 8),
              Text(categoryName,
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
