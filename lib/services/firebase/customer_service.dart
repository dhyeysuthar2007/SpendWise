
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CustomerService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<void> saveApplication({
    required String name,
    required String phone,
    required String dob,
    required String email,
    required String address,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('application')
        .doc('profile')
        .set({
      'name': name.trim(),
      'phone': phone.trim(),
      'dob': dob,
      'email': email.trim(),
      'address': address.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<bool> hasApplication() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return false;

    final doc = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('application')
        .doc('profile')
        .get();

    return doc.exists;
  }
}
