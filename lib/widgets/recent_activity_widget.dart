import 'package:flutter/material.dart';

class RecentActivityWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final activities = [
      {
        "description": "New property added: Luxury Villa in Downtown",
        "timeAgo": "2 hours ago",
      },
      {
        "description": "Property status updated: 123 Oak Street - Sold",
        "timeAgo": "4 hours ago",
      },
      {
        "description": "Property images updated for 789 Maple Drive",
        "timeAgo": "1 day ago",
      },
      {
        "description": "Price updated for Modern Apartment listing",
        "timeAgo": "2 days ago",
      },
      {"description": "New property inquiry received", "timeAgo": "3 days ago"},
    ];

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Recent Activity",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            ...activities
                .map(
                  (a) => ListTile(
                    leading: Icon(Icons.history, color: Colors.blue),
                    title: Text(a["description"]!),
                    subtitle: Text(a["timeAgo"]!),
                    dense: true,
                  ),
                )
                .toList(),
          ],
        ),
      ),
    );
  }
}
