// import 'dart:io';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:real_estate_property_mangement_app/screens/dashboard_page.dart';
// import 'package:real_estate_property_mangement_app/screens/properties_page.dart';
// import 'package:real_estate_property_mangement_app/widgets/property_tile.dart';
// import 'package:real_estate_property_mangement_app/widgets/recent_activity_widget.dart';

// class HomePage extends StatefulWidget {
//   @override
//   _HomePageState createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage> {
//   int _currentTab = 0;

//   final List<Widget> _pages = [DashboardPage(), PropertiesPage()];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("PropertyPro")),
//       body: _pages[_currentTab],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentTab,
//         onTap: (index) {
//           setState(() {
//             _currentTab = index;
//           });
//         },
//         items: [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.dashboard),
//             label: "Dashboard",
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.home_work),
//             label: "Properties",
//           ),
//         ],
//       ),
//     );
//   }
// }

// class DashboardPage extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder(
//       future: Future.wait([
//         FirebaseFirestore.instance.collection('properties').get(),
//         FirebaseFirestore.instance.collection('agents').get(),
//       ]),
//       builder: (ctx, AsyncSnapshot<List<QuerySnapshot>> snapshot) {
//         if (!snapshot.hasData)
//           return Center(child: CircularProgressIndicator());
//         final propertyDocs = snapshot.data![0].docs;
//         final agentDocs = snapshot.data![1].docs;
//         final totalProperties = propertyDocs.length;
//         final sold = propertyDocs.where((d) => d['status'] == 'Sold').length;
//         final available = propertyDocs
//             .where((d) => d['status'] == 'Available')
//             .length;
//         final totalAgents = agentDocs.length;

//         return SingleChildScrollView(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 "Welcome back, Sarah!",
//                 style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//               ),
//               SizedBox(height: 20),

//               // Summary Cards
//               Row(
//                 children: [
//                   Expanded(
//                     child: Card(
//                       child: ListTile(
//                         title: Text("Total Properties: $totalProperties"),
//                         subtitle: Text("Available: $available | Sold: $sold"),
//                         leading: Icon(
//                           Icons.home_work,
//                           size: 40,
//                           color: Colors.blue,
//                         ),
//                       ),
//                     ),
//                   ),
//                   SizedBox(width: 10),
//                   Expanded(
//                     child: Card(
//                       child: ListTile(
//                         title: Text("Total Agents: $totalAgents"),
//                         leading: Icon(
//                           Icons.person,
//                           size: 40,
//                           color: Colors.green,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),

//               SizedBox(height: 20),

//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     "All Properties",
//                     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                   ),
//                   ElevatedButton.icon(
//                     icon: Icon(Icons.add),
//                     label: Text("Add Property"),
//                     onPressed: () => Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => AddEditProperty(),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 10),

//               // Properties Grid/List
//               if (propertyDocs.isEmpty)
//                 Card(
//                   child: Padding(
//                     padding: EdgeInsets.all(20),
//                     child: Center(
//                       child: Column(
//                         children: [
//                           Icon(Icons.home_work, size: 64, color: Colors.grey),
//                           SizedBox(height: 10),
//                           Text("No properties added yet"),
//                           SizedBox(height: 10),
//                           ElevatedButton(
//                             onPressed: () => Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => AddEditProperty(),
//                               ),
//                             ),
//                             child: Text("Add First Property"),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 )
//               else
//                 GridView.builder(
//                   shrinkWrap: true,
//                   physics: NeverScrollableScrollPhysics(),
//                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: MediaQuery.of(context).size.width > 1200
//                         ? 3
//                         : 2,
//                     childAspectRatio: 1.2,
//                     crossAxisSpacing: 10,
//                     mainAxisSpacing: 10,
//                   ),
//                   itemCount: propertyDocs.length,
//                   itemBuilder: (context, index) {
//                     final doc = propertyDocs[index];
//                     final images = doc["images"] ?? [];

//                     return Card(
//                       elevation: 2,
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Expanded(
//                             flex: 3,
//                             child: Container(
//                               width: double.infinity,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.vertical(
//                                   top: Radius.circular(8),
//                                 ),
//                                 color: Colors.grey[200],
//                               ),
//                               child: images.isNotEmpty
//                                   ? ClipRRect(
//                                       borderRadius: BorderRadius.vertical(
//                                         top: Radius.circular(8),
//                                       ),
//                                       child: Image.network(
//                                         images[0],
//                                         fit: BoxFit.cover,
//                                         errorBuilder:
//                                             (context, error, stackTrace) =>
//                                                 Icon(
//                                                   Icons.home,
//                                                   size: 50,
//                                                   color: Colors.grey,
//                                                 ),
//                                       ),
//                                     )
//                                   : Icon(
//                                       Icons.home,
//                                       size: 50,
//                                       color: Colors.grey,
//                                     ),
//                             ),
//                           ),
//                           Expanded(
//                             flex: 2,
//                             child: Padding(
//                               padding: EdgeInsets.all(8),
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         doc['title'],
//                                         style: TextStyle(
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                         maxLines: 1,
//                                         overflow: TextOverflow.ellipsis,
//                                       ),
//                                       Text(
//                                         '₹${doc['price']}',
//                                         style: TextStyle(
//                                           color: Colors.green,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   Row(
//                                     mainAxisAlignment:
//                                         MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Container(
//                                         padding: EdgeInsets.symmetric(
//                                           horizontal: 8,
//                                           vertical: 4,
//                                         ),
//                                         decoration: BoxDecoration(
//                                           color: doc['status'] == 'Available'
//                                               ? Colors.green.withOpacity(0.2)
//                                               : Colors.red.withOpacity(0.2),
//                                           borderRadius: BorderRadius.circular(
//                                             12,
//                                           ),
//                                         ),
//                                         child: Text(
//                                           doc['status'],
//                                           style: TextStyle(
//                                             fontSize: 12,
//                                             color: doc['status'] == 'Available'
//                                                 ? Colors.green[700]
//                                                 : Colors.red[700],
//                                           ),
//                                         ),
//                                       ),
//                                       Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           IconButton(
//                                             icon: Icon(Icons.edit, size: 16),
//                                             onPressed: () => Navigator.push(
//                                               context,
//                                               MaterialPageRoute(
//                                                 builder: (context) =>
//                                                     AddEditProperty(doc: doc),
//                                               ),
//                                             ),
//                                           ),
//                                           IconButton(
//                                             icon: Icon(
//                                               Icons.delete,
//                                               size: 16,
//                                               color: Colors.red,
//                                             ),
//                                             onPressed: () =>
//                                                 _showDeleteDialog(context, doc),
//                                           ),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),

//               SizedBox(height: 20),

              
//               RecentActivityWidget(),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   void _showDeleteDialog(BuildContext context, QueryDocumentSnapshot doc) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text("Delete Property"),
//           content: Text("Are you sure you want to delete '${doc['title']}'?"),
//           actions: [
//             TextButton(
//               child: Text("Cancel"),
//               onPressed: () => Navigator.of(context).pop(),
//             ),
//             TextButton(
//               child: Text("Delete", style: TextStyle(color: Colors.red)),
//               onPressed: () {
//                 FirebaseFirestore.instance
//                     .collection('properties')
//                     .doc(doc.id)
//                     .delete();
//                 Navigator.of(context).pop();
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

// // Properties Page (CRUD + Image Upload)
// class PropertiesPage extends StatefulWidget {
//   @override
//   _PropertiesPageState createState() => _PropertiesPageState();
// }

// class _PropertiesPageState extends State<PropertiesPage> {
//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder(
//       stream: FirebaseFirestore.instance.collection('properties').snapshots(),
//       builder: (ctx, AsyncSnapshot<QuerySnapshot> snapshot) {
//         if (!snapshot.hasData)
//           return Center(child: CircularProgressIndicator());
//         return ListView(
//           children: [
//             ...snapshot.data!.docs.map((doc) => PropertyTile(doc)),
//             SizedBox(height: 10),
//             ElevatedButton(
//               child: Text("Add New Property"),
//               onPressed: () => Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => AddEditProperty()),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }


// // Add/Edit Property Page
// class AddEditProperty extends StatefulWidget {
//   final QueryDocumentSnapshot? doc;
//   AddEditProperty({this.doc});

//   @override
//   _AddEditPropertyState createState() => _AddEditPropertyState();
// }

// class _AddEditPropertyState extends State<AddEditProperty> {
//   final _formKey = GlobalKey<FormState>();
//   late String title, description, address, propertyType, status;
//   late double price;
//   List<String> imageUrls = [];
//   List<XFile>? _selectedImages;
//   bool _isUploading = false;

//   @override
//   void initState() {
//     super.initState();
//     if (widget.doc != null) {
//       final doc = widget.doc!;
//       title = doc['title'];
//       description = doc['description'];
//       address = doc['address'];
//       price = doc['price'] is int ? doc['price'].toDouble() : doc['price'];
//       propertyType = doc['propertyType'];
//       status = doc['status'];
//       imageUrls = List<String>.from(doc['images'] ?? []);
//     } else {
//       title = description = address = propertyType = status = '';
//       price = 0.0;
//       imageUrls = [];
//     }
//   }

//   Future<void> uploadImages() async {
//     if (_selectedImages != null && _selectedImages!.isNotEmpty) {
//       setState(() => _isUploading = true);

//       try {
//         for (var img in _selectedImages!) {
//           final ref = FirebaseStorage.instance.ref().child(
//             'property_images/${DateTime.now().millisecondsSinceEpoch}_${img.name}',
//           );

//           if (kIsWeb) {
//             // For web, use bytes
//             final bytes = await img.readAsBytes();
//             await ref.putData(bytes);
//           } else {
//             // For mobile, use file
//             await ref.putFile(File(img.path));
//           }

//           final url = await ref.getDownloadURL();
//           imageUrls.add(url);
//         }
//         // Clear selected images after successful upload
//         _selectedImages = null;
//       } catch (e) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Error uploading images: $e')));
//       } finally {
//         setState(() => _isUploading = false);
//       }
//     }
//   }

//   Future<void> saveProperty() async {
//     if (_formKey.currentState!.validate()) {
//       _formKey.currentState!.save();

//       // Upload new images first
//       await uploadImages();

//       final data = {
//         'title': title,
//         'description': description,
//         'address': address,
//         'price': price,
//         'propertyType': propertyType,
//         'status': status,
//         'images': imageUrls,
//       };

//       try {
//         if (widget.doc != null) {
//           await FirebaseFirestore.instance
//               .collection('properties')
//               .doc(widget.doc!.id)
//               .update(data);
//         } else {
//           await FirebaseFirestore.instance.collection('properties').add(data);
//         }
//         Navigator.pop(context);
//       } catch (e) {
//         ScaffoldMessenger.of(
//           context,
//         ).showSnackBar(SnackBar(content: Text('Error saving property: $e')));
//       }
//     }
//   }

//   Widget _buildImagePreview(XFile image) {
//     if (kIsWeb) {
//       return FutureBuilder<Uint8List>(
//         future: image.readAsBytes(),
//         builder: (context, snapshot) {
//           if (snapshot.hasData) {
//             return Container(
//               margin: EdgeInsets.all(4),
//               child: Image.memory(
//                 snapshot.data!,
//                 width: 100,
//                 height: 100,
//                 fit: BoxFit.cover,
//               ),
//             );
//           }
//           return Container(
//             width: 100,
//             height: 100,
//             margin: EdgeInsets.all(4),
//             color: Colors.grey[300],
//             child: Icon(Icons.image),
//           );
//         },
//       );
//     } else {
//       return Container(
//         margin: EdgeInsets.all(4),
//         child: Image.file(
//           File(image.path),
//           width: 100,
//           height: 100,
//           fit: BoxFit.cover,
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final propertyTypes = ['Apartment', 'Villa', 'Plot'];
//     final statuses = ['Available', 'Sold'];

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.doc == null ? "Add Property" : "Edit Property"),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             children: [
//               TextFormField(
//                 initialValue: title,
//                 decoration: InputDecoration(labelText: "Title"),
//                 onSaved: (v) => title = v ?? "",
//                 validator: (v) => v!.isEmpty ? "Required" : null,
//               ),
//               TextFormField(
//                 initialValue: description,
//                 decoration: InputDecoration(labelText: "Description"),
//                 onSaved: (v) => description = v ?? "",
//               ),
//               TextFormField(
//                 initialValue: address,
//                 decoration: InputDecoration(labelText: "Address"),
//                 onSaved: (v) => address = v ?? "",
//               ),
//               TextFormField(
//                 initialValue: price == 0.0 ? "" : price.toString(),
//                 decoration: InputDecoration(labelText: "Price"),
//                 keyboardType: TextInputType.number,
//                 onSaved: (v) => price = double.tryParse(v ?? "0") ?? 0,
//               ),
//               DropdownButtonFormField<String>(
//                 value: propertyType.isEmpty ? null : propertyType,
//                 decoration: InputDecoration(labelText: "Property Type"),
//                 items: propertyTypes
//                     .map(
//                       (type) =>
//                           DropdownMenuItem(value: type, child: Text(type)),
//                     )
//                     .toList(),
//                 onChanged: (v) => setState(() => propertyType = v ?? ""),
//               ),
//               DropdownButtonFormField<String>(
//                 value: status.isEmpty ? null : status,
//                 decoration: InputDecoration(labelText: "Status"),
//                 items: statuses
//                     .map(
//                       (type) =>
//                           DropdownMenuItem(value: type, child: Text(type)),
//                     )
//                     .toList(),
//                 onChanged: (v) => setState(() => status = v ?? ""),
//               ),
//               SizedBox(height: 10),

//               // Image upload section
//               Text(
//                 "Images:",
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//               ),
//               SizedBox(height: 10),

//               ElevatedButton.icon(
//                 icon: Icon(Icons.upload),
//                 label: Text("Select Images"),
//                 onPressed: _isUploading
//                     ? null
//                     : () async {
//                         final picker = ImagePicker();
//                         final images = await picker.pickMultiImage();
//                         if (images.isNotEmpty) {
//                           setState(() {
//                             _selectedImages = images;
//                           });
//                         }
//                       },
//               ),

//               SizedBox(height: 10),

//               // Show upload progress
//               if (_isUploading) LinearProgressIndicator(),

//               SizedBox(height: 10),

//               // Display images
//               if (_selectedImages != null && _selectedImages!.isNotEmpty)
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       "New Images to Upload:",
//                       style: TextStyle(fontWeight: FontWeight.w500),
//                     ),
//                     SizedBox(height: 5),
//                     Wrap(
//                       children: _selectedImages!
//                           .map((img) => _buildImagePreview(img))
//                           .toList(),
//                     ),
//                   ],
//                 ),

//               if (imageUrls.isNotEmpty)
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     SizedBox(height: 10),
//                     Text(
//                       "Existing Images:",
//                       style: TextStyle(fontWeight: FontWeight.w500),
//                     ),
//                     SizedBox(height: 5),
//                     Wrap(
//                       children: imageUrls
//                           .map(
//                             (url) => Container(
//                               margin: EdgeInsets.all(4),
//                               child: Image.network(
//                                 url,
//                                 width: 100,
//                                 height: 100,
//                                 fit: BoxFit.cover,
//                                 errorBuilder: (context, error, stackTrace) =>
//                                     Container(
//                                       width: 100,
//                                       height: 100,
//                                       color: Colors.grey[300],
//                                       child: Icon(Icons.error),
//                                     ),
//                               ),
//                             ),
//                           )
//                           .toList(),
//                     ),
//                   ],
//                 ),

//               SizedBox(height: 20),
//               ElevatedButton(
//                 child: Text(
//                   widget.doc == null ? "Add Property" : "Update Property",
//                 ),
//                 onPressed: _isUploading ? null : saveProperty,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // Agents Page (CRUD)
// class AgentsPage extends StatefulWidget {
//   @override
//   _AgentsPageState createState() => _AgentsPageState();
// }

// class _AgentsPageState extends State<AgentsPage> {
//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder(
//       stream: FirebaseFirestore.instance.collection('agents').snapshots(),
//       builder: (ctx, AsyncSnapshot<QuerySnapshot> snapshot) {
//         if (!snapshot.hasData)
//           return Center(child: CircularProgressIndicator());
//         return ListView(
//           children: [
//             ...snapshot.data!.docs.map((doc) => AgentTile(doc)),
//             SizedBox(height: 10),
//             ElevatedButton(
//               child: Text("Add New Agent"),
//               onPressed: () => Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (context) => AddEditAgent()),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }

// // Agent Tile and Add/Edit Agent Page follow a similar pattern as Property CRUD

// class AgentTile extends StatelessWidget {
//   final QueryDocumentSnapshot doc;
//   AgentTile(this.doc);

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       child: ListTile(
//         title: Text(doc['name']),
//         subtitle: Text(doc['contact']),
//         trailing: IconButton(
//           icon: Icon(Icons.delete),
//           onPressed: () {
//             FirebaseFirestore.instance
//                 .collection('agents')
//                 .doc(doc.id)
//                 .delete();
//           },
//         ),
//         onTap: () => Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => AddEditAgent(doc: doc)),
//         ),
//       ),
//     );
//   }
// }

// class AddEditAgent extends StatefulWidget {
//   final QueryDocumentSnapshot? doc;
//   AddEditAgent({this.doc});

//   @override
//   _AddEditAgentState createState() => _AddEditAgentState();
// }

// class _AddEditAgentState extends State<AddEditAgent> {
//   final _formKey = GlobalKey<FormState>();
//   late String name, contact, assignedProperties;

//   @override
//   void initState() {
//     super.initState();
//     name = widget.doc != null ? widget.doc!['name'] : '';
//     contact = widget.doc != null ? widget.doc!['contact'] : '';
//     assignedProperties = widget.doc != null
//         ? widget.doc!['assignedProperties'] ?? ''
//         : '';
//   }

//   Future<void> saveAgent() async {
//     if (_formKey.currentState!.validate()) {
//       _formKey.currentState!.save();
//       final data = {
//         'name': name,
//         'contact': contact,
//         'assignedProperties': assignedProperties,
//       };
//       if (widget.doc != null) {
//         await FirebaseFirestore.instance
//             .collection('agents')
//             .doc(widget.doc!.id)
//             .update(data);
//       } else {
//         await FirebaseFirestore.instance.collection('agents').add(data);
//       }
//       Navigator.pop(context);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.doc == null ? "Add Agent" : "Edit Agent"),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               TextFormField(
//                 initialValue: name,
//                 decoration: InputDecoration(labelText: "Name"),
//                 onSaved: (v) => name = v ?? "",
//                 validator: (v) => v!.isEmpty ? "Required" : null,
//               ),
//               TextFormField(
//                 initialValue: contact,
//                 decoration: InputDecoration(labelText: "Contact"),
//                 onSaved: (v) => contact = v ?? "",
//               ),
//               TextFormField(
//                 initialValue: assignedProperties,
//                 decoration: InputDecoration(labelText: "Assigned Properties"),
//                 onSaved: (v) => assignedProperties = v ?? "",
//                 maxLines: 3,
//               ),
//               SizedBox(height: 10),
//               ElevatedButton(
//                 child: Text(widget.doc == null ? "Add Agent" : "Update Agent"),
//                 onPressed: saveAgent,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


