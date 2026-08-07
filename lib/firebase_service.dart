import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addUser({
    required String uid,
    required String name,
    required String idNumber,
  }) async {
    try {
      await _firestore.collection('Users').doc(uid).set({
        'name': name,
        'idNumber': idNumber,
      });
    } catch (e) {
      throw Exception("Failed to add user: $e");
    }
  }

  Future<Map<String, dynamic>?> getUserInfo(String uid) async {
    try {
      final doc = await _firestore.collection('Users').doc(uid).get();
      if (doc.exists) return doc.data();
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> submitCase({
    required String title,
    required String description,
    required String userId,
    required String userName,
    required String status,
  }) async {
    await _firestore.collection('cases').add({
      'title': title,
      'description': description,
      'status': status,
      'userId': userId,
      'createdBy': userName,
      'lastModifiedBy': userName,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getCases() {
    return _firestore
        .collection('cases')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> updateCaseStatus(
      String caseId, String status, String modifiedBy) async {
    await _firestore.collection('cases').doc(caseId).update({
      'status': status,
      'lastModifiedBy': modifiedBy,
    });
  }

  // -------------------------------------------------------
  // 🔥 REAL-TIME CASE COUNT STREAM FOR SPEEDOMETER DASHBOARD
  // -------------------------------------------------------
  Stream<Map<String, int>> getCaseStatusCounts() {
    return _firestore.collection("cases").snapshots().map((snapshot) {
      int ideating = 0;
      int processing = 0;
      int done = 0;

      for (var doc in snapshot.docs) {
        String status = doc["status"] ?? "";

        if (status == "Ideating") ideating++;
        if (status == "Processing") processing++;
        if (status == "Done") done++;
      }

      return {
        "Ideating": ideating,
        "Processing": processing,
        "Done": done,
      };
    });
  }
}
