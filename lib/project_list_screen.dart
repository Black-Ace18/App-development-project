import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProjectListScreen extends StatelessWidget {
  const ProjectListScreen({super.key});

  Color _getStatusColor(String status) {
    switch (status) {
      case "Ideating":
        return Colors.orange;
      case "Processing":
        return Colors.blue;
      case "Done":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final FirebaseService firebaseService = FirebaseService();
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("All Cases")),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple, Colors.pinkAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: firebaseService.getCases(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  "No cases submitted yet.",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              );
            }

            final cases = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cases.length,
              itemBuilder: (context, index) {
                final caseData = cases[index];
                final timestamp = caseData['timestamp'] as Timestamp?;
                final date = timestamp != null
                    ? DateFormat('dd MMM yyyy, HH:mm').format(timestamp.toDate())
                    : "Unknown";
                final status = caseData['status'] ?? "Ideating";

                return FutureBuilder<Map<String, dynamic>?>(
                  future: firebaseService.getUserInfo(caseData['userId']),
                  builder: (context, userSnapshot) {
                    final userData = userSnapshot.data;
                    final name = userData?['name'] ?? caseData['createdBy'] ?? "Unknown";
                    final idNum = userData?['idNumber'] ?? "Unknown";

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        title: Text(caseData['title']),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(caseData['description'] ?? ""),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color:
                                    _getStatusColor(status).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                status,
                                style: TextStyle(
                                  color: _getStatusColor(status),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text("Created by: $name (ID - $idNum)"),
                            Text("Last modified by: ${caseData['lastModifiedBy']}"),
                            const SizedBox(height: 4),
                            Text("Submitted: $date"),
                          ],
                        ),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (currentUser != null) {
                              final userInfo = await firebaseService.getUserInfo(currentUser.uid);
                              final modifiedBy = "${userInfo?['name']} (ID - ${userInfo?['idNumber']})";

                              await firebaseService.updateCaseStatus(
                                  caseData.id,
                                  value,
                                  modifiedBy);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                                value: "Ideating", child: Text("Ideating")),
                            const PopupMenuItem(
                                value: "Processing", child: Text("Processing")),
                            const PopupMenuItem(
                                value: "Done", child: Text("Done")),
                          ],
                          icon: const Icon(Icons.more_vert),
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
