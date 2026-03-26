
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crud/screens/account_information_page.dart';
import 'package:firebase_crud/screens/address_book_page.dart';
import 'package:firebase_crud/screens/home_screen.dart';
import 'package:firebase_crud/screens/support_form_page.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String selectedCity = 'Karachi';

  final List<String> cityList = [
    'Karachi',
    'Lahore',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Multan',
    'Peshawar',
    'Quetta',
    'Hyderabad',
    'Sialkot',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color.fromARGB(240, 100, 100, 100),
      ),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Account Information'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AccountInformationPage()),
              );
            },
          ),
          Divider(height: 1),
          ListTile(
            title: const Text('Address Book'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddressPage()),
              );
            },
          ),
          Divider(height: 1),
          const ListTile(
            leading: CircleAvatar(
              radius: 14,
              foregroundImage: AssetImage('assets/image/pakistan_flag.jpg'),
            ),
            title: Text('Country'),
            // subtitle: Text('Pakistan is your current country'),
          ),

          // ✅ City Dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: DropdownButtonFormField<String>(
              value: selectedCity,
              decoration: const InputDecoration(labelText: "Select City"),
              items: cityList.map((city) {
                return DropdownMenuItem(value: city, child: Text(city));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCity = value!;
                });
              },
            ),
          ),

          Divider(height: 24),
ListTile(
  title: const Text('Feedback'),
  trailing: const Icon(Icons.support_agent, size: 16),
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SupportFormPage()),
    );
  },
),

          const SizedBox(height: 20),
Center(
  child: ElevatedButton.icon(
    onPressed: () async {
      await FirebaseAuth.instance.signOut(); // ✅ Log out

      // ✅ Navigate to LoginPage and remove all previous routes
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const BabyShopHomePage()), // replace with your page
        (route) => false,
      );
    },
    icon: const Icon(Icons.logout, color: Colors.white),
    label: const Text(
      'Logout',
      style: TextStyle(fontSize: 16,color: Colors.black),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color.fromARGB(255, 2, 141, 255),
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
    ),
  ),
),

          // const SizedBox(height: 20),
          // const Center(child: Text('9.18.1 (445)', style: TextStyle(color: Colors.grey))),
        ],
      ),
    );
  }
}
