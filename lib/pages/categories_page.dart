import 'package:flutter/material.dart';

class ShopByCategoryPage extends StatelessWidget {
  const ShopByCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDEFF5),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(239, 241, 77, 187),
        elevation: 0,
        title: const Text('Shop by Category'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildCategoryItem(context, "Clothing", Icons.child_care, Colors.orange[100]!),
            _buildCategoryItem(context, "Toys", Icons.toys, Colors.cyan[100]!),
            _buildCategoryItem(context, "Diapers", Icons.baby_changing_station, Colors.brown[100]!),
            _buildCategoryItem(context, "Feeding", Icons.local_drink, Colors.teal[100]!),
            _buildCategoryItem(context, "Bath & Safety", Icons.shower, Colors.blue[100]!),
            _buildCategoryItem(context, "Travel", Icons.stroller, Colors.green[100]!),
            _buildCategoryItem(context, "Shoes", Icons.directions_run, const Color.fromARGB(255, 91, 92, 92)!),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
  ) {
    return GestureDetector(
      onTap: () => _navigateToCategory(context, title),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: const Color.fromARGB(255, 247, 64, 222)),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToCategory(BuildContext context, String title) {
    final routeMap = {
      "Clothing": "/clothing",
      "Toys": "/toys",
      "Diapers": "/diapers",
      "Feeding": "/feeding",
      "Bath & Safety": "/bath",
      "Travel": "/travel",
      "Shoes": "/shoes",
    };

    final routeName = routeMap[title];
    if (routeName != null) {
      Navigator.pushNamed(context, routeName);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No page defined for $title")),
      );
    }
  }
}
