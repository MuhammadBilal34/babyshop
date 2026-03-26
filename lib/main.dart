import 'package:firebase_crud/Categories/Diaperspage.dart';
import 'package:firebase_crud/Categories/bathandsafety_page.dart';
import 'package:firebase_crud/Categories/feeding_page.dart';
import 'package:firebase_crud/Categories/shoespage.dart';
import 'package:firebase_crud/Categories/travel_page.dart';
import 'package:firebase_crud/admin/admin_review_page.dart';
import 'package:firebase_crud/admin/adminorder.dart';
import 'package:firebase_crud/component/admindrawer.dart';
import 'package:firebase_crud/pages/EditProfilePage.dart';
import 'package:firebase_crud/pages/orders_page.dart';
import 'package:firebase_crud/pages/settings_page.dart';
import 'package:firebase_crud/screens/cardpayment.dart';
import 'package:firebase_crud/screens/checkout_page.dart';
import 'package:firebase_crud/screens/place_order_page.dart';
import 'package:firebase_crud/screens/support_form_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crud/Categories/clothing_page.dart';
import 'package:firebase_crud/Categories/toys_page.dart';
import 'package:firebase_crud/admin/addproduct.dart';
import 'package:firebase_crud/admin/adminhome.dart';
import 'package:firebase_crud/admin/login_screen.dart';
import 'package:firebase_crud/admin/signup_screen.dart';
import 'package:firebase_crud/screens/ProfilePage.dart';
import 'package:firebase_crud/screens/cart_page.dart';
import 'package:firebase_crud/screens/home_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(BabyShopHubApp());
}

class BabyShopHubApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BabyShopHub',
      theme: ThemeData(primarySwatch: Colors.pink),
      home: BabyShopHomePage(),

      routes: {
        '/home': (context) => BabyShopHomePage(),
        '/clothing': (context) => ClothingPage(),
        '/diapers': (context) => DiapersPage(),
        '/toys': (context) => ToysPage(),
        '/bath': (context) => BathSafetyPage(),
        '/travel': (context) => TravelPage(),
        '/feeding': (context) => FeedingPage(),
        '/login': (context) => Login(),
        '/signup': (context) => Signup(),
        // '/profile': (context) => ProfilePage(),
        '/addproduct': (context) => Addproduct(),
        '/adminhome': (context) => AdminHomePage(),
        '/cart': (context) => CartPage(),
        '/checkout': (context) => CheckoutPage(),
        '/place': (context) => PlaceOrderPage(),
        '/orders': (context) => OrdersPage(),
        '/adminorders': (context) => Adminorder(),
        '/admindraw': (context) => Admindrawer(),
        '/card-payment': (context) => CardPaymentPage(),
        '/profile': (context) => ProfilePage(),
        '/shoes': (context) => Shoespage(),
        '/edit_profile': (context) => const EditProfilePage(),
        '/settings': (context) => const SettingsPage(),
        '/support': (context) => const SupportFormPage(),
        '/review': (context) => const AdminReviewsPage(),
        

        // Add other routes here
      },
      
    );
  }
}
