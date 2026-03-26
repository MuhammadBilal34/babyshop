
// import 'package:firebase_crud/Categories/Diaperspage.dart';
import 'package:firebase_crud/Categories/bathandsafety_page.dart';
import 'package:firebase_crud/Categories/feeding_page.dart';
import 'package:firebase_crud/Categories/shoespage.dart';
import 'package:firebase_crud/Categories/travel_page.dart';
import 'package:firebase_crud/categories/diaperspage.dart';
import 'package:firebase_crud/pages/orders_page.dart';
import 'package:firebase_crud/pages/settings_page.dart';
import 'package:firebase_crud/screens/ProfilePage.dart';
// import 'package:firebase_crud/screens/cart_page.dart';
import 'package:firebase_crud/screens/home_screen.dart';
import 'package:firebase_crud/screens/place_order_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_crud/categories/clothing_page.dart';
import 'package:firebase_crud/categories/toys_page.dart';

// 👇 Dummy screens import karo ya create karo


class MyBottomNav extends StatefulWidget {
  const MyBottomNav({Key? key}) : super(key: key);

  @override
  _MyBottomNavState createState() => _MyBottomNavState();
}

class _MyBottomNavState extends State<MyBottomNav> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    if (index == 1) {
      // Category tapped → show dropdown
      _showCategoryDropdown();
    } else {
      _navigateToScreen(index);
    }
  }

  void _navigateToScreen(int index) {
    setState(() {
      _selectedIndex = index;
    });

    Widget targetScreen;
    switch (index) {
      case 0:
        targetScreen = const BabyShopHomePage();
        break;
      // case 2:
      //   targetScreen = const CartPage();
      //   break;
      // case 2:
      //   targetScreen = const OrdersPage();
      //   break;
      case 2:
        targetScreen = SettingsPage();
        break;
      default:
        return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => targetScreen),
    );
  }

  void _showCategoryDropdown() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          color:const Color.fromARGB(238, 240, 86, 175),
          padding: const EdgeInsets.all(10),
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.checkroom,color: Colors.black,),
                title: const Text('Clothing',style:TextStyle(color:  Colors.black,)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => ClothingPage()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.baby_changing_station,color: Colors.black,),
                title: const Text('Diapers',style:TextStyle(color:  Colors.black,)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => DiapersPage()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.toys,color: Colors.black,),
                title: const Text('Toys',style:TextStyle(color:  Colors.black,)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => ToysPage()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.food_bank_sharp,color: Colors.black,),
                title: const Text('Feeding',style:TextStyle(color:  Colors.black,)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => FeedingPage()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.card_travel_rounded,color: Color.from(alpha: 1, red: 0, green: 0, blue: 0),),
                title: const Text('Travel',style:TextStyle(color:  Colors.black,)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => TravelPage()));
                },
              ),
               ListTile(
                leading: const Icon(Icons.bathtub_sharp,color: Colors.black,),
                title: const Text('Bath & Safety',style:TextStyle(color: Colors.black,)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => BathSafetyPage()));
                },
              ),
              ListTile(
                leading: const Icon(Icons.directions_run,color: Colors.black,),
                title: const Text('Shoes',style:TextStyle(color:  Colors.black,)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(context,
                      MaterialPageRoute(builder: (context) => Shoespage()));
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      backgroundColor:  const Color.fromARGB(238, 240, 86, 175),
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined,color:Colors.black), label: "Home"),
        BottomNavigationBarItem(icon: Icon(Icons.category_outlined,color:Colors.black), label: "Category"),
        // BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: "Cart"),
        // BottomNavigationBarItem(icon: Icon(Icons.list_alt_outlined), label: "Orders"),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline,color:Colors.black), label: "Accounts"),
      ],
      onTap: _onItemTapped,
    );
  }
}

