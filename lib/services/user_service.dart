import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:travel_app/models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final String _collection = 'users';

  // Create profile
  Future<void> createUserProfile(UserModel user) async {
    try {
      await _firestore.collection(_collection).doc(user.uid).set(user.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // Get current user's profile
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection(_collection).doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Update profile
  Future<void> updateUserProfile(UserModel user) async {
    try {
      await _firestore.collection(_collection).doc(user.uid).update(
        user.copyWith(updatedAt: DateTime.now()).toMap(),
      );
    } catch (e) {
      rethrow;
    }
  }

  // Update profile image reference
  Future<void> updateProfileImage(String uid, String imageUrl) async {
    try {
      await _firestore.collection(_collection).doc(uid).update({
        'profileImage': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Upload profile image to Storage and update Firestore
  Future<String> uploadProfileImage(String uid, File imageFile) async {
    try {
      // Storage structure: profile_images/{uid}/profile.jpg
      final ref = _storage.ref().child('profile_images').child(uid).child('profile.jpg');
      
      // Upload the file
      await ref.putFile(imageFile);
      
      // Get download URL
      final downloadUrl = await ref.getDownloadURL();
      
      // Update Firestore
      await updateProfileImage(uid, downloadUrl);
      
      return downloadUrl;
    } catch (e) {
      rethrow;
    }
  }

  // Update phone/name
  Future<void> updateNameAndPhone(String uid, String name, String phone) async {
    try {
      await _firestore.collection(_collection).doc(uid).update({
        'name': name,
        'phone': phone,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Update updatedAt
  Future<void> updateTimestamp(String uid) async {
    try {
      await _firestore.collection(_collection).doc(uid).update({
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }
}
