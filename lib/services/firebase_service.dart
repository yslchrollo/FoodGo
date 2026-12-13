import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class FirebaseService {
  static bool _initialized = false;
  static String? initError;

  static bool get isConnected => _initialized;

  static FirebaseAuth? get auth => _initialized ? FirebaseAuth.instance : null;
  static FirebaseFirestore? get firestore =>
      _initialized ? FirebaseFirestore.instance : null;
  static FirebaseStorage? get storage =>
      _initialized ? FirebaseStorage.instance : null;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      _initialized = Firebase.apps.isNotEmpty;
      initError = null;
    } catch (e) {
      _initialized = false;
      initError = e.toString();
      debugPrint('FoodGo Firebase not configured yet (running in local mode): $e');
    }
  }
}
