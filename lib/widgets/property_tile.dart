import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:real_estate_property_mangement_app/screens/property/add_edit_property.dart';

class PropertyTile extends StatelessWidget {
  final QueryDocumentSnapshot doc;
  PropertyTile(this.doc);

  @override
  Widget build(BuildContext context) {
    final images = doc["images"] ?? [];
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: images.isNotEmpty
            ? Image.network(images[0], width: 56, height: 56, fit: BoxFit.cover)
            : Icon(Icons.home),
        title: Text(doc['title']),
        subtitle: Text(
          '${doc['propertyType']} | ${doc['status']} | ₹${doc['price']}',
        ),
        trailing: IconButton(
          icon: Icon(Icons.delete),
          onPressed: () {
            _showDeleteDialog(context);
          },
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AddEditProperty(doc: doc)),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("Delete Property"),
          content: Text("Are you sure you want to delete '${doc['title']}'?"),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: Text("Delete", style: TextStyle(color: Colors.red)),
              onPressed: () {
                FirebaseFirestore.instance
                    .collection('properties')
                    .doc(doc.id)
                    .delete();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}
