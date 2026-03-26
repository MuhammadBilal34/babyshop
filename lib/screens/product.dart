// import 'dart:convert';
// import 'dart:io';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:firebase_crud/screens/productdetail.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:firebase_storage/firebase_storage.dart';

// class Product extends StatefulWidget {
//   const Product({Key? key}) : super(key: key);

//   @override
//   _ProductState createState() => _ProductState();
// }
// class _ProductState extends State<Product> {
//   var products = FirebaseFirestore.instance.collection('products');
//   String? _selectedImage;
//   String? _existingImageBase64;
//   void _editProduct(DocumentSnapshot doc) {
//     TextEditingController titleController = TextEditingController(text: doc['title']);
//     TextEditingController descriptionController = TextEditingController(text: doc['description']);
//     TextEditingController priceController = TextEditingController(text: doc['price'].toString());
//     _selectedImage = null; // Reset selected image
//     _existingImageBase64 = doc['image']; // Store existing image base64
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Edit Product'),
//         content: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               TextField(
//                 controller: titleController,
//                 decoration: const InputDecoration(labelText: 'Title'),
//               ),
//               TextField(
//                 controller: descriptionController,
//                 decoration: const InputDecoration(labelText: 'Description'),
//               ),
//               TextField(
//                 controller: priceController,
//                 decoration: const InputDecoration(labelText: 'Price'),
//                 keyboardType: TextInputType.number,
//               ),
//               const SizedBox(height: 10),
//               // Display current or selected image
//               // _selectedImage != null
//               //     ? Image.file(_selectedImage!, height: 100, width: 100, fit: BoxFit.cover)
//               //     : (_existingImageBase64 != null
//               //         ? Image.memory(base64Decode(_existingImageBase64!), height: 100, width: 100, fit: BoxFit.cover)
//               //         : const Text('No image available')),
//               const SizedBox(height: 10),
//               // Button to pick a new image
//               ElevatedButton(
//                 onPressed: () async {
//                   final picker = ImagePicker();
//                   final pickedFile = await picker.pickImage(source: ImageSource.gallery);
//                   if (pickedFile != null) {
//                           String? imageBase64 = _existingImageBase64;
//                       final bytes = await pickedFile!.readAsBytes();
//                   imageBase64 = base64Encode(bytes);
//                     setState(() {
//                       _selectedImage = imageBase64;
//                     });
//                   }
//                 },
//                 child: const Text('Pick New Image'),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () async {
//               try {
//                 // Update Firestore document
//                 await FirebaseFirestore.instance.collection('products').doc(doc.id).update({
//                   'title': titleController.text,
//                   'description': descriptionController.text,
//                   'price': double.tryParse(priceController.text) ?? 0,
//                   'image': _selectedImage, // Update with new base64 or keep existing
//                 });
//                 Navigator.pop(context);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Product updated successfully.'),
//                     backgroundColor: Colors.green,
//                   ),
//                 );
//               } catch (e) {
//                 print(e);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text('Failed to update product: $e'),
//                     backgroundColor: Colors.red,
//                   ),
//                 );
//               }
//             },
//             child: const Text('Save'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//         ],
//       ),
//     );
//   }
  

//   void _deleteProduct(BuildContext context, String id) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: const Text('Confirm Deletion'),
//         content: const Text('Are you sure you want to delete this product?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(ctx).pop(),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () async {
//               Navigator.of(ctx).pop(); // Close the dialog
//               try {
//                 await FirebaseFirestore.instance.collection('products').doc(id).delete();
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Product deleted successfully.'),
//                     backgroundColor: Colors.green,
//                   ),
//                 );
//               } catch (e) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text('Failed to delete product.'),
//                     backgroundColor: Colors.red,
//                   ),
//                 );
//               }
//             },
//             child: const Text('Yes, Delete'),
//           ),
//         ],
//       ),
//     );
//   }


//   //search

//   // searchproducts()async{
//   //    String query= searchController.text.trim().toLowerCase();
//   //    if(query.isEmpty){
//   //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("please enter a search query"),
//   //     duration: Duration(seconds: 2),
//   //     backgroundColor: Colors.redAccent,
//   //     ));
//   //     return;
//   //    }else{
//   //     var searchResult=await products.where('title',isEqualTo: query)
//   //     .where('description', isEqualTo: query)
//   //     .get();
//   //     print(searchResult.docs);
//   //    }
//   // }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Products'),
//         centerTitle: true,
//         actions: [
//           IconButton(
//             onPressed: () {
//               Navigator.pushNamed(context, "/addproduct");
//             },
//             icon: const Icon(Icons.add_shopping_cart),
//           ),
//           IconButton(
//             onPressed: () {
//               Navigator.pushNamed(context, "/product");
//             },
//             icon: const Icon(Icons.visibility),
//           ),
//           IconButton(
//             onPressed: () {
//               Navigator.pushNamed(context, "/signup");
//             },
//             icon: const Icon(Icons.person),
//           ),
//           IconButton(onPressed: (){
//       Navigator.pushNamed(context,"/Home");
//     }, icon: Icon(Icons.home)),
//         ],
//       ),
//       drawer: Drawer(),
//       body: Center(
//         child: StreamBuilder(
//           stream: products.snapshots(),
//           builder: (context, snapshot) {
//             if (snapshot.hasData) {
//               var productList = snapshot.data!.docs;
//               return ListView.builder(
//                 itemCount: productList.length,
//                 itemBuilder: (context, index) {
//                   var product = productList[index];
//                   return ListTile(
//                     title: Text(product['title']),
//                     subtitle: Text(product['description']),
//                     leading: CircleAvatar(
//                       child: product['image'] != null
//                           ? Image.memory(base64Decode(product['image']), height: 40, fit: BoxFit.cover)
//                           : const Icon(Icons.image),
//                     ),
//                     trailing: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(product['image'] != null ? product['price'].toString() : 'N/A'),
//                         // IconButton(
//                         //   onPressed: () {
//                         //     Map<String, dynamic> productdetail = {
//                         //       'id': productList[index].id,
//                         //       'title': productList[index]['title'],
//                         //       'description': productList[index]['description'],
//                         //       'price': productList[index]['price'],
//                         //       'image': productList[index]['image'],
//                         //     };
//                         //   //   Navigator.push(
//                         //   //     context
//                         //   //     // MaterialPageRoute(builder: (context) => Productdetail(productdetail)),
//                         //   //   );
//                         //   // },
//                         //   icon: const Icon(Icons.info),
//                         // ),
//                         IconButton(
//                           icon: const Icon(Icons.edit, color: Colors.blue),
//                           onPressed: () => _editProduct(product),
//                         ),
//                         IconButton(
//                           icon: const Icon(Icons.delete, color: Colors.red),
//                           onPressed: () => _deleteProduct(context, product.id),
//                         ),
//                       ],
//                     ),
//                   );
//                 },
//               );
//             } else {
//               return const CircularProgressIndicator();
//             }
//           },
//         ),
//       ),
//     );
//   }
// }