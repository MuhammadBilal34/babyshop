import 'package:firebase_crud/screens/support_form_page.dart';
import 'package:flutter/material.dart';

class MyAppbar extends StatefulWidget implements PreferredSizeWidget {
  final Function(String)? onSearch;

  const MyAppbar({super.key, this.onSearch});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  State<MyAppbar> createState() => _MyAppbarState();
}

class _MyAppbarState extends State<MyAppbar> {
  bool _isSearching = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_handleSearch);
  }

  void _handleSearch() {
    if (_isSearching && widget.onSearch != null) {
      widget.onSearch!(_searchController.text.trim());
    }
  }

  @override
  void dispose() {
    _searchController.removeListener(_handleSearch);
    _searchController.dispose();
    super.dispose();
  }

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
              "BABY SHOP HUB",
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
                decoration: const InputDecoration(
                  hintText: "Search products...",
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 15),
                ),
              ),
            ),
      centerTitle: true,
      actions: [
        !_isSearching
            ? IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _isSearching = true;
                  });
                },
              )
            : IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _isSearching = false;
                    _searchController.clear();
                    widget.onSearch?.call('');
                  });
                },
              ),

                // 🆕 Support Button
        IconButton(
          icon: const Icon(Icons.support_agent, color: Colors.white),
          tooltip: "Customer Support",
          onPressed: () {
            Navigator.pushNamed(context, "/support");

          },
        ),
        
        IconButton(
          icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
                    tooltip: 'Cart',

          onPressed: () {
            Navigator.pushNamed(context, "/cart");
          },
        ),
        IconButton(
          icon: const Icon(Icons.list_alt, color: Colors.white),
                    tooltip: 'Order',

          onPressed: () {
            Navigator.pushNamed(context, '/orders');
          },
        ),
        IconButton(
          icon: const Icon(Icons.person, color: Colors.white),
                    tooltip: 'Login',

          onPressed: () {
            Navigator.pushNamed(context, "/login");
          },
        ),
      ],
    );
  }
}
