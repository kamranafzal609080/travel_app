import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:travel_app/models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseStorage _storage =
      FirebaseStorage.instance;

  final String _collection = 'users';

  // ============================================================
  // CREATE PROFILE
  // ============================================================

  Future<void> createUserProfile(
      UserModel user,
      ) async {
    await _firestore
        .collection(_collection)
        .doc(user.uid)
        .set(user.toMap());
  }

  // ============================================================
  // GET PROFILE
  // ============================================================

  Future<UserModel?> getUserProfile(
      String uid,
      ) async {
    final doc = await _firestore
        .collection(_collection)
        .doc(uid)
        .get();

    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(
        doc.data()!,
      );
    }

    return null;
  }

  // ============================================================
  // UPDATE PROFILE
  // ============================================================

  Future<void> updateUserProfile(
      UserModel user,
      ) async {
    await _firestore
        .collection(_collection)
        .doc(user.uid)
        .update(
      user
          .copyWith(
        updatedAt: DateTime.now(),
      )
          .toMap(),
    );
  }

  // ============================================================
  // UPDATE PROFILE IMAGE URL
  // ============================================================

  Future<void> updateProfileImage(
      String uid,
      String imageUrl,
      ) async {
    await _firestore
        .collection(_collection)
        .doc(uid)
        .update({
      'profileImage': imageUrl,
      'updatedAt':
      FieldValue.serverTimestamp(),
    });
  }

  // ============================================================
  // UPLOAD PROFILE IMAGE
  // ============================================================

  Future<String> uploadProfileImage(
      String uid,
      File imageFile,
      ) async {
    try {
      // --------------------------------------------------------
      // Create a unique storage reference for this user
      // --------------------------------------------------------

      final String fileName =
          'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final Reference ref =
      _storage
          .ref()
          .child('profile_images')
          .child(uid)
          .child(fileName);

      // --------------------------------------------------------
      // Upload image
      // --------------------------------------------------------

      final UploadTask uploadTask =
      ref.putFile(
        imageFile,
        SettableMetadata(
          contentType: 'image/jpeg',
        ),
      );

      // Wait until upload is completely finished
      await uploadTask;

      // --------------------------------------------------------
      // Get download URL
      // --------------------------------------------------------

      final String downloadUrl =
      await ref.getDownloadURL();

      // --------------------------------------------------------
      // Save URL in Firestore
      // --------------------------------------------------------

      await updateProfileImage(
        uid,
        downloadUrl,
      );

      return downloadUrl;
    } on FirebaseException catch (e) {
      throw Exception(
        'Firebase Storage error: ${e.code} - ${e.message}',
      );
    } catch (e) {
      throw Exception(
        'Profile image upload failed: $e',
      );
    }
  }

  // ============================================================
  // UPDATE NAME AND PHONE
  // ============================================================

  Future<void> updateNameAndPhone(
      String uid,
      String name,
      String phone,
      ) async {
    await _firestore
        .collection(_collection)
        .doc(uid)
        .update({
      'name': name,
      'phone': phone,
      'updatedAt':
      FieldValue.serverTimestamp(),
    });
  }

  // ============================================================
  // UPDATE TIMESTAMP
  // ============================================================

  Future<void> updateTimestamp(
      String uid,
      ) async {
    await _firestore
        .collection(_collection)
        .doc(uid)
        .update({
      'updatedAt':
      FieldValue.serverTimestamp(),
    });
  }
}