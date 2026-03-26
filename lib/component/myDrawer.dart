import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crud/admin/addproduct.dart';
import 'package:firebase_crud/admin/adminorder.dart';
import 'package:firebase_crud/admin/login_screen.dart';
import 'package:firebase_crud/screens/ProfilePage.dart';
import 'package:firebase_crud/screens/cart_page.dart';
import 'package:firebase_crud/screens/place_order_page.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Import your pages
import 'package:firebase_crud/pages/orders_page.dart';
import 'package:firebase_crud/pages/categories_page.dart';
import 'package:firebase_crud/pages/wishlist_page.dart';
import 'package:firebase_crud/pages/settings_page.dart';


class MyDrawer extends StatefulWidget {
  const MyDrawer({Key? key}) : super(key: key);

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  bool isAdmin = false;

  @override
  void initState() {
    super.initState();
    loadAdminStatus();
  }

  void loadAdminStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isAdmin = prefs.getBool('isAdmin') ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color.fromARGB(237, 241, 127, 194),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: const Color.fromARGB(237, 241, 127, 194),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: ClipOval(
                    child: Image.network(
                      "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRa98Jthx04te157lhDftBYXwy29fATxIZXpQ&s",
                      width: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "BabyShopHub",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          if (!isAdmin) ...[
            ListTile(
              leading: Icon(Icons.shopping_bag, color: Colors.black),
              title: const Text("My Orders", style: TextStyle(color: Colors.black),),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const OrdersPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.category, color: Colors.black),
              title: const Text("Shop by Category", style: TextStyle(color: Colors.black),),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ShopByCategoryPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.shopping_cart, color: Colors.black),
              title: const Text("Carts", style: TextStyle(color: Colors.black),),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CartPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.favorite, color: Colors.black),
              title: const Text("Wishlist", style: TextStyle(color: Colors.black),),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const WishlistPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.person, color: Colors.black),
              title: const Text("Profile", style: TextStyle(color: Colors.black),),
              // trailing: const Icon(Icons.edit),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage()));
              },
            ),
          ] else ...[
            ListTile(
              leading: Icon(Icons.add_box, color: const Color.fromARGB(255, 218, 213, 214)),
              title: const Text("Add Product"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const Addproduct()));
              },
            ),
            ListTile(
              leading: Icon(Icons.receipt_long, color: const Color.fromARGB(255, 224, 218, 220)),
              title: const Text("Order Details"),
              onTap: () {
                Navigator.pop(context);
                // Navigator.push(context, MaterialPageRoute(builder: (context) => const OrderDetailsPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.shopping_cart, color: const Color.fromARGB(255, 214, 205, 208)),
              title: const Text("Cart"),
              onTap: () {
                Navigator.pop(context);
                // Navigator.push(context, MaterialPageRoute(builder: (context) => const CartPage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.person, color: const Color.fromARGB(255, 233, 225, 228)),
              title: const Text("Profile"),
              onTap: () {
                Navigator.pop(context);
                // Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage()));
              },
            ),
            ListTile(
              leading: Icon(Icons.person, color: const Color.fromARGB(255, 238, 234, 235)),
              title: const Text("Products Show"),
              onTap: () {
                Navigator.pop(context);
                // Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfilePage()));
              },
            ),
          ],

          const Divider(),

          ListTile(
              leading: Icon(Icons.logout, color: Colors.black),
  title: const Text("Logout", style: TextStyle(color: Colors.black),),
  onTap: () async {
    Navigator.pop(context); // close the drawer first
    await FirebaseAuth.instance.signOut(); // 🔐 Sign out from Firebase

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Logged out")),
    );

    // 🧭 Navigate to Login Page and remove previous routes
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const Login()),
      (Route<dynamic> route) => false,
    );
  },
),
        ],
      ),
    );
  }
}
