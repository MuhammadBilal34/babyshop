import 'package:firebase_crud/admin/admin_profile_page.dart';
import 'package:firebase_crud/admin/admin_review_page.dart';
import 'package:firebase_crud/admin/admin_support_requests_page.dart';
import 'package:flutter/material.dart';

class Admindrawer extends StatelessWidget {
  const Admindrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isLargeScreen = MediaQuery.of(context).size.width >= 800;

    final drawerContent = Container(
      width: 220,
      color: const Color.fromARGB(255, 255, 240, 245),
      child: Column(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color.fromARGB(239, 243, 161, 229)),
            child: Center(
              child: Text(
                'BabyShopHub Admin',
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.dashboard, color: Color.fromARGB(255, 79, 79, 80)),
                    title: const Text('Dashboard'),
                    onTap:
                        () => Navigator.pushReplacementNamed(
                          context,
                          '/adminhome',
                        ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.shopping_bag, color: Color.fromARGB(255, 85, 86, 87)),
                    title: const Text('Add Products'),
                    onTap: () => Navigator.pushNamed(context, '/addproduct'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.receipt, color: Color.fromARGB(255, 79, 80, 80)),
                    title: const Text('Orders'),
                    onTap: () => Navigator.pushNamed(context, '/adminorders'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.person, color: Color.fromARGB(255, 76, 77, 78)),
                    title: const Text('Reviews'),
                    onTap:
                        () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AdminReviewsPage(),
                          ),
                        ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.support_agent, color: Color.fromARGB(255, 81, 82, 83)),
                    title: const Text('Customer Support'),
                    onTap:
                        () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AdminSupportRequestsPage(),
                          ),
                        ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.people, color: Color.fromARGB(255, 75, 76, 77)),
                    title: const Text('Profile'),
                    onTap:
                        () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AdminProfilePage(),
                          ),
                        ),
                  ),
                  ExpansionTile(
                    leading: const Icon(Icons.category, color: Color.fromARGB(255, 82, 83, 83)),
                    title: const Text('Categories'),
                    children: [
                      ListTile(
                        title: const Text('Clothing'),
                        onTap: () => Navigator.pushNamed(context, '/clothing'),
                      ),
                      ListTile(
                        title: const Text('Toys'),
                        onTap: () => Navigator.pushNamed(context, '/toys'),
                      ),
                      ListTile(
                        title: const Text('Diapers'),
                        onTap: () => Navigator.pushNamed(context, '/diapers'),
                      ),
                      ListTile(
                        title: const Text('Bath and Safety'),
                        onTap: () => Navigator.pushNamed(context, '/bath'),
                      ),
                      ListTile(
                        title: const Text('Feeding'),
                        onTap: () => Navigator.pushNamed(context, '/feeding'),
                      ),
                      ListTile(
                        title: const Text('Travel'),
                        onTap: () => Navigator.pushNamed(context, '/travel'),
                      ),
                      ListTile(
                        title: const Text('Shoes'),
                        onTap: () => Navigator.pushNamed(context, '/shoes'),
                      ),
                    ],
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Color.fromARGB(255, 67, 68, 68)),
                    title: const Text('Logout'),
                    onTap:
                        () => Navigator.pushReplacementNamed(context, '/login'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return isLargeScreen ? drawerContent : Drawer(child: drawerContent);
  }
}
