import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_crud/component/admin_appbar.dart';
import 'package:firebase_crud/component/admindrawer.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class Addproduct extends StatefulWidget {
  const Addproduct({Key? key}) : super(key: key);

  @override
  _AddproductState createState() => _AddproductState();
}

class _AddproductState extends State<Addproduct> {
  static const Color pinkPrimary = Color(0xFFFF69B4);
  static const Color pinkLight = Color(0xFFFFF0F5);
  static const Color pinkSecondary = Color(0xFFB03060);

  final _formKey = GlobalKey<FormState>();
  final titleController = TextEditingController();
  final priceController = TextEditingController();
  final brandController = TextEditingController();

  String selectedCategory = 'Diapers';
  String imgUrl = '';
  Uint8List? previewImage;
  final ImagePicker picker = ImagePicker();

  Future<void> getImage() async {
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final Uint8List byteImage = await image.readAsBytes();
        setState(() {
          imgUrl = base64Encode(byteImage);
          previewImage = byteImage;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error picking image: $e")),
      );
    }
  }

  void _addProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (imgUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an image"), backgroundColor: Colors.red),
      );
      return;
    }

    try {
      final categoriesSnapshot = await FirebaseFirestore.instance.collection('categories').get();
      String? matchedDocId;
      for (var doc in categoriesSnapshot.docs) {
        if (doc.id.toLowerCase() == selectedCategory.toLowerCase()) {
          matchedDocId = doc.id;
          break;
        }
      }

      if (matchedDocId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text("Category '$selectedCategory' not found in Firestore"),
              backgroundColor: Colors.red),
        );
        return;
      }

      final categoryRef = FirebaseFirestore.instance
          .collection('categories')
          .doc(matchedDocId)
          .collection('products');

      await categoryRef.add({
        'name': titleController.text.trim(),
        'price': double.tryParse(priceController.text.trim()) ?? 0.0,
        'image': imgUrl,
        'brand': brandController.text.trim(),
      });

      titleController.clear();
      priceController.clear();
      brandController.clear();

      setState(() {
        imgUrl = '';
        previewImage = null;
        selectedCategory = 'Diapers';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Product added successfully"), backgroundColor: pinkSecondary),
      );

      Navigator.pop(context);
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to add product: $error")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = ['Diapers', 'Baby Food', 'Clothing', 'Toys', 'Feeding', 'Bath', 'Shoes', 'Travel'];

    return Scaffold(
      appBar: AdminAppbar(),
      drawer:Admindrawer(),
      body: Row(
        children: [

          // Main Content
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Text(
                      "Add New Product",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Container(
                      constraints: const BoxConstraints(maxWidth: 500),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 12,
                            color: Colors.black12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: titleController,
                              validator: (value) =>
                                  value == null || value.isEmpty ? "Product title is required" : null,
                              decoration: _inputDecoration("Product Title", Icons.title),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: priceController,
                              validator: (value) =>
                                  value == null || value.isEmpty ? "Product price is required" : null,
                              keyboardType: TextInputType.number,
                              decoration: _inputDecoration("Product Price", Icons.attach_money),
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              value: selectedCategory,
                              items: categories
                                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                                  .toList(),
                              onChanged: (value) => setState(() => selectedCategory = value!),
                              decoration: _inputDecoration("Category", Icons.category),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: brandController,
                              validator: (value) =>
                                  value == null || value.isEmpty ? "Please enter brand" : null,
                              decoration: _inputDecoration("Enter Brand", Icons.business),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: getImage,
                              icon: const Icon(Icons.image),
                              label: const Text("Choose Image"),
                              style: _elevatedButtonStyle(theme),
                            ),
                            const SizedBox(height: 12),
                            if (previewImage != null)
                              Container(
                                height: 160,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                clipBehavior: Clip.hardEdge,
                                child: Image.memory(previewImage!, fit: BoxFit.cover),
                              ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _addProduct,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text("Add Product", style: TextStyle(fontSize: 18)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      prefixIcon: Icon(icon),
    );
  }

  ButtonStyle _elevatedButtonStyle(ThemeData theme) {
    return ElevatedButton.styleFrom(
      backgroundColor: theme.colorScheme.primary,
      foregroundColor: theme.colorScheme.onPrimary,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
