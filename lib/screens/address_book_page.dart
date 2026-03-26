import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  final user = FirebaseAuth.instance.currentUser!;
  final _firestore = FirebaseFirestore.instance;

  Future<void> addAddress() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final stateCtrl = TextEditingController();
    String addressType = "HOME";

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Add New Address"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: "Phone")),
              TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: "Address")),
              TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: "City")),
              TextField(controller: stateCtrl, decoration: const InputDecoration(labelText: "State")),
              DropdownButtonFormField<String>(
                value: addressType,
                items: ['HOME', 'OFFICE', 'OTHER'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (val) => addressType = val!,
                decoration: const InputDecoration(labelText: "Address Type"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              final addressRef = _firestore
                  .collection('users')
                  .doc(user.uid)
                  .collection('address')
                  .doc();

              await addressRef.set({
                'name': nameCtrl.text,
                'phone': phoneCtrl.text,
                'address': addressCtrl.text,
                'city': cityCtrl.text,
                'state': stateCtrl.text,
                'addressType': addressType,
                'isDefault': false,
              });

              Navigator.pop(ctx);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void editAddressDialog(String id, Map<String, dynamic> data) {
    final nameCtrl = TextEditingController(text: data['name']);
    final phoneCtrl = TextEditingController(text: data['phone']);
    final addressCtrl = TextEditingController(text: data['address']);
    final cityCtrl = TextEditingController(text: data['city']);
    final stateCtrl = TextEditingController(text: data['state']);
    String addressType = data['addressType'];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Edit Address"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Name")),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: "Phone")),
              TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: "Address")),
              TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: "City")),
              TextField(controller: stateCtrl, decoration: const InputDecoration(labelText: "State")),
              DropdownButtonFormField<String>(
                value: addressType,
                items: ['HOME', 'OFFICE', 'OTHER']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => addressType = val!,
                decoration: const InputDecoration(labelText: "Address Type"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await _firestore
                  .collection('users')
                  .doc(user.uid)
                  .collection('address')
                  .doc(id)
                  .update({
                'name': nameCtrl.text,
                'phone': phoneCtrl.text,
                'address': addressCtrl.text,
                'city': cityCtrl.text,
                'state': stateCtrl.text,
                'addressType': addressType,
              });
              Navigator.pop(ctx);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  Future<void> setDefault(String addressId) async {
    final addressesRef = _firestore.collection('users').doc(user.uid).collection('address');

    final snapshot = await addressesRef.get();
    for (var doc in snapshot.docs) {
      await doc.reference.update({'isDefault': doc.id == addressId});
    }
  }

  Future<void> deleteAddress(String addressId) async {
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('address')
        .doc(addressId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Addresses"),
        backgroundColor: const Color.fromARGB(241, 63, 187, 224),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: addAddress,
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('users')
            .doc(user.uid)
            .collection('address')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("No addresses found."));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (ctx, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final id = docs[index].id;

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(data['name']),
                  subtitle: Text(
                    "${data['address']}, ${data['city']}, ${data['state']}\nType: ${data['addressType']}",
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          data['isDefault'] ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: data['isDefault'] ? Colors.green : Colors.grey,
                        ),
                        onPressed: () => setDefault(id),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => editAddressDialog(id, data),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteAddress(id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
