

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AccountInformationPage extends StatefulWidget {
  const AccountInformationPage({super.key});

  @override
  State<AccountInformationPage> createState() => _AccountInformationPageState();
}

class _AccountInformationPageState extends State<AccountInformationPage> {
  final user = FirebaseAuth.instance.currentUser!;
  final _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? userData;
  bool isLoading = true;

  final List<String> genderOptions = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (doc.exists) {
      userData = doc.data();
    } else {
      userData = {
        'fullName': user.displayName ?? '',
        'email': user.email ?? '',
        'mobile': '',
        'gender': '',
        'birthday': '',
        'quickLogin': false,
      };
      await docRef.set(userData!);
    }

    setState(() => isLoading = false);
  }

  Future<void> updateField(String key, dynamic value) async {
    await _firestore.collection('users').doc(user.uid).update({key: value});
    userData![key] = value;
    setState(() {});
  }

  void showEditDialog(String title, String key, String currentValue) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Update $title"),
        content: TextField(controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              updateField(key, controller.text);
              Navigator.pop(ctx);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

// void showPasswordChangeDialog() {
//   final oldPassCtrl = TextEditingController();
//   final newPassCtrl = TextEditingController();

//   showDialog(
//     context: context,
//     builder: (ctx) => AlertDialog(
//       title: const Text("Change Password"),
//       content: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           TextField(
//             controller: oldPassCtrl,
//             obscureText: true,
//             decoration: const InputDecoration(labelText: "Current Password"),
//           ),
//           TextField(
//             controller: newPassCtrl,
//             obscureText: true,
//             decoration: const InputDecoration(labelText: "New Password"),
//           ),
//         ],
//       ),
//       actions: [
//         TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
//         TextButton(
//           onPressed: () async {
//             Navigator.pop(ctx); // Close dialog

//             // Show loader
//             showDialog(
//               context: context,
//               barrierDismissible: false,
//               builder: (_) => const Center(child: CircularProgressIndicator()),
//             );

//             try {
//               // Re-authenticate
//               final cred = EmailAuthProvider.credential(
//                 email: user.email!,
//                 password: oldPassCtrl.text,
//               );
//               await user.reauthenticateWithCredential(cred);

//               // Update password in Firebase Auth
//               await user.updatePassword(newPassCtrl.text);

//               // Update password in Firestore
//               await _firestore.collection('users').doc(user.uid).update({
//                 'password': newPassCtrl.text,
//               });

//               Navigator.pop(context); // Close loader
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("Password updated successfully")),
//               );
//             } catch (e) {
//               Navigator.pop(context); // Close loader
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(content: Text("Error: ${e.toString()}")),
//               );
//             }
//           },
//           child: const Text("Update"),
//         ),
//       ],
//     ),
//   );
// }


  void showGenderPicker() {
    String? selectedGender = userData!['gender'];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Select Gender"),
        content: DropdownButton<String>(
          value: (selectedGender != null && selectedGender.isNotEmpty) ? selectedGender : null,
          isExpanded: true,
          items: genderOptions.map((gender) {
            return DropdownMenuItem(value: gender, child: Text(gender));
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              updateField("gender", val);
              Navigator.pop(ctx);
            }
          },
        ),
      ),
    );
  }

  void pickBirthday() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      String formatted = DateFormat('yyyy-MM-dd').format(picked);
      updateField('birthday', formatted);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || userData == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Account Information"),
        backgroundColor: const Color.fromARGB(241, 63, 187, 224),
      ),
      body: ListView(
        children: [
          buildTile("Full Name", userData!['fullName'] ?? "", () {
            showEditDialog("Full Name", "fullName", userData!['fullName'] ?? "");
          }),
          // buildTile("Change Password", "", () => showPasswordChangeDialog()),
          SwitchListTile(
            title: const Text("Enable Quick Login"),
            value: userData!['quickLogin'] ?? false,
            onChanged: (val) => updateField("quickLogin", val),
          ),
          buildTile("Change Mobile", userData!['mobile'] ?? "", () {
            showEditDialog("Mobile", "mobile", userData!['mobile'] ?? "");
          }),
          buildTile("Change Email", userData!['email'] ?? "", () {
            showEditDialog("Email", "email", userData!['email'] ?? "");
          }),
          buildTile("Gender", userData!['gender'] ?? "Not Set", () => showGenderPicker()),
          buildTile("Birthday", userData!['birthday'] ?? "Not Set", () => pickBirthday()),
        ],
      ),
    );
  }

  Widget buildTile(String title, String value, VoidCallback onTap) {
    return ListTile(
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value.isNotEmpty ? value : "Not Set",
            style: const TextStyle(color: Colors.grey),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16),
        ],
      ),
      onTap: onTap,
    );
  }
}
