import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminSupportRequestsPage extends StatelessWidget {
  const AdminSupportRequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FC),
      appBar: AppBar(
        title: const Text("Customer Support Requests"),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 112, 184, 233),
        elevation: 2,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('support_requests')
            .orderBy('timestamp', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final supportDocs = snapshot.data?.docs ?? [];

          if (supportDocs.isEmpty) {
            return const Center(
              child: Text(
                "No support requests found.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: supportDocs.length,
            itemBuilder: (context, index) {
              final doc = supportDocs[index];
              final data = doc.data() as Map<String, dynamic>;

              final email = data['email'] ?? 'N/A';
              final userId = data['userId'] ?? 'N/A';
              final subject = data['subject'] ?? 'No Subject';
              final message = data['message'] ?? 'No Message';
              final timestamp = data['timestamp']?.toDate();

              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.help_outline, color: Colors.blueGrey),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              subject,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Chip(
                            label: Text(
                              email,
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: const Color.fromARGB(255, 255, 55, 222),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "User ID: $userId",
                              style: const TextStyle(color: Colors.grey),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (timestamp != null)
                        Text(
                          "Submitted on: ${DateFormat('MMM dd, yyyy – hh:mm a').format(timestamp)}",
                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Optionally handle resolved status
                          },
                          icon: const Icon(Icons.check),
                          label: const Text("Mark as Resolved"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[400],
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            textStyle: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ),
                      )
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
