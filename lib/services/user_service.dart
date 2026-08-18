import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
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
