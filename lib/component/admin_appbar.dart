import 'package:firebase_crud/admin/admin_support_requests_page.dart';
import 'package:flutter/material.dart';

class AdminAppbar extends StatefulWidget implements PreferredSizeWidget {
  const AdminAppbar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  State<AdminAppbar> createState() => _AdminAppbarState();
}

class _AdminAppbarState extends State<AdminAppbar> {
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: const Color.fromARGB(238, 240, 86, 175),
      elevation: 3,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: Colors.white),
        onPressed: () {
          Scaffold.of(context).openDrawer();
        },
      ),
      title: !_isSearching
          ? const Text(
              "BabyShopHub Admin",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            )
          : Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (value) {
                  // Optional: Add filtering logic if needed
                  print("Searching: $value");
                },
                decoration: const InputDecoration(
                  hintText: "Search orders or products...",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 15),
                ),
              ),
            ),
      centerTitle: true,
      actions: [
        // if (!_isSearching)
        //   IconButton(
        //     icon: const Icon(Icons.search, color: Colors.white),
        //     onPressed: () {
        //       setState(() {
        //         _isSearching = true;
        //       });
        //     },
        //   ),
        // if (_isSearching)
        //   IconButton(
        //     icon: const Icon(Icons.close, color: Colors.white),
        //     onPressed: () {
        //       setState(() {
        //         _isSearching = false;
        //         _searchController.clear();
        //       });
        //     },
        //   ),

        IconButton(
          icon: const Icon(Icons.support_agent, color: Colors.white),
          tooltip: "Customer Support",
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AdminSupportRequestsPage()),
            );
          },
        ),
         IconButton(
          icon: const Icon(Icons.dashboard, color: Colors.white),
          tooltip: 'Admin DashBoard',
          onPressed: () {
            Navigator.pushNamed(context, "/adminhome");
          },
        ),
        IconButton(
          icon: const Icon(Icons.receipt_long, color: Colors.white),
          tooltip: 'Orders',
          onPressed: () {
            Navigator.pushNamed(context, "/adminorders");
          },
        ),
        IconButton(
          icon: const Icon(Icons.shopping_bag, color: Colors.white),
          tooltip: 'Add Products',
          onPressed: () {
            Navigator.pushNamed(context, "/addproduct");
          },
        ),
        IconButton(
          icon: const Icon(Icons.logout, color: Colors.white),
          tooltip: 'Logout',
          onPressed: () {
            Navigator.pushReplacementNamed(context, "/login");
          },
        ),
      ],
    );
  }
}


