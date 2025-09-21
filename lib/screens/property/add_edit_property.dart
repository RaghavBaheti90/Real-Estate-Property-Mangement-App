import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';

class AddEditProperty extends StatefulWidget {
  final QueryDocumentSnapshot? doc;
  AddEditProperty({this.doc});

  @override
  _AddEditPropertyState createState() => _AddEditPropertyState();
}

class _AddEditPropertyState extends State<AddEditProperty> {
  final _formKey = GlobalKey<FormState>();
  late String title, description, address, propertyType, status;
  late double price;
  List<String> imageUrls = [];
  List<XFile>? _selectedImages;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    if (widget.doc != null) {
      final doc = widget.doc!;
      title = doc['title'];
      description = doc['description'];
      address = doc['address'];
      price = doc['price'] is int ? doc['price'].toDouble() : doc['price'];
      propertyType = doc['propertyType'];
      status = doc['status'];
      imageUrls = List<String>.from(doc['images'] ?? []);
    } else {
      title = description = address = propertyType = status = '';
      price = 0.0;
      imageUrls = [];
    }
  }

  Future<void> uploadImages() async {
    if (_selectedImages != null && _selectedImages!.isNotEmpty) {
      setState(() => _isUploading = true);

      try {
        for (var img in _selectedImages!) {
          final ref = FirebaseStorage.instance.ref().child(
            'property_images/${DateTime.now().millisecondsSinceEpoch}_${img.name}',
          );

          if (kIsWeb) {
            final bytes = await img.readAsBytes();
            await ref.putData(bytes);
          } else {
            await ref.putFile(File(img.path));
          }

          final url = await ref.getDownloadURL();
          imageUrls.add(url);
        }
        _selectedImages = null;
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error uploading images: $e')));
      } finally {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> saveProperty() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      // Fix: Add await here to wait for images to upload first
      await uploadImages();

      final data = {
        'title': title,
        'description': description,
        'address': address,
        'price': price,
        'propertyType': propertyType,
        'status': status,
        'images': imageUrls,
      };

      try {
        if (widget.doc != null) {
          await FirebaseFirestore.instance
              .collection('properties')
              .doc(widget.doc!.id)
              .update(data);
        } else {
          await FirebaseFirestore.instance.collection('properties').add(data);
        }
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving property: $e')));
      }
    }
  }

  Widget _buildImagePreview(XFile image) {
    if (kIsWeb) {
      return FutureBuilder<Uint8List>(
        future: image.readAsBytes(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return Container(
              margin: EdgeInsets.all(4),
              child: Image.memory(
                snapshot.data!,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            );
          }
          return Container(
            width: 100,
            height: 100,
            margin: EdgeInsets.all(4),
            color: Colors.grey[300],
            child: Icon(Icons.image),
          );
        },
      );
    } else {
      return Container(
        margin: EdgeInsets.all(4),
        child: Image.file(
          File(image.path),
          width: 100,
          height: 100,
          fit: BoxFit.cover,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final propertyTypes = ['Apartment', 'Villa', 'Plot'];
    final statuses = ['Available', 'Sold'];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.doc == null ? "Add Property" : "Edit Property"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                initialValue: title,
                decoration: InputDecoration(labelText: "Title"),
                onSaved: (v) => title = v ?? "",
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                initialValue: description,
                decoration: InputDecoration(labelText: "Description"),
                onSaved: (v) => description = v ?? "",
              ),
              TextFormField(
                initialValue: address,
                decoration: InputDecoration(labelText: "Address"),
                onSaved: (v) => address = v ?? "",
              ),
              TextFormField(
                initialValue: price == 0.0 ? "" : price.toString(),
                decoration: InputDecoration(labelText: "Price"),
                keyboardType: TextInputType.number,
                onSaved: (v) => price = double.tryParse(v ?? "0") ?? 0,
              ),
              DropdownButtonFormField<String>(
                value: propertyType.isEmpty ? null : propertyType,
                decoration: InputDecoration(labelText: "Property Type"),
                items: propertyTypes
                    .map(
                      (type) =>
                          DropdownMenuItem(value: type, child: Text(type)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => propertyType = v ?? ""),
              ),
              DropdownButtonFormField<String>(
                value: status.isEmpty ? null : status,
                decoration: InputDecoration(labelText: "Status"),
                items: statuses
                    .map(
                      (type) =>
                          DropdownMenuItem(value: type, child: Text(type)),
                    )
                    .toList(),
                onChanged: (v) => setState(() => status = v ?? ""),
              ),
              SizedBox(height: 10),

              Text(
                "Images:",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),

              ElevatedButton.icon(
                icon: Icon(Icons.upload),
                label: Text("Select Images"),
                onPressed: _isUploading
                    ? null
                    : () async {
                        final picker = ImagePicker();
                        final images = await picker.pickMultiImage();
                        if (images.isNotEmpty) {
                          setState(() {
                            _selectedImages = images;
                          });
                        }
                      },
              ),

              SizedBox(height: 10),

              if (_isUploading) LinearProgressIndicator(),

              SizedBox(height: 10),

              if (_selectedImages != null && _selectedImages!.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "New Images to Upload:",
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 5),
                    Wrap(
                      children: _selectedImages!
                          .map((img) => _buildImagePreview(img))
                          .toList(),
                    ),
                  ],
                ),

              if (imageUrls.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10),
                    Text(
                      "Existing Images:",
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    SizedBox(height: 5),
                    Wrap(
                      children: imageUrls
                          .map(
                            (url) => Container(
                              margin: EdgeInsets.all(4),
                              child: Image.network(
                                url,
                                width: 100,
                                height: 100,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      width: 100,
                                      height: 100,
                                      color: Colors.grey[300],
                                      child: Icon(Icons.error),
                                    ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),

              SizedBox(height: 20),
              ElevatedButton(
                child: Text(
                  widget.doc == null ? "Add Property" : "Update Property",
                ),
                onPressed: _isUploading ? null : saveProperty,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
