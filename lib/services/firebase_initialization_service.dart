import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Handles Firebase initialization and authentication setup
class FirebaseInitializationService {
  static Future<void> initializeFirebase() async {
    try {
      await Firebase.initializeApp();
      await _checkAndInitializeAuth();
    } catch (e) {
      rethrow;
    }
  }

  static Future<void> _checkAndInitializeAuth() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      final credential = await FirebaseAuth.instance.signInAnonymously();
      final uid = credential.user?.uid;
      if (uid != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'created_at': FieldValue.serverTimestamp(),
          'last_login': FieldValue.serverTimestamp(),
          'is_anonymous': true,
        }, SetOptions(merge: true));
      }
    } else {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update({'last_login': FieldValue.serverTimestamp()});
    }
  }
}
