import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/models/place_model.dart';
import 'package:travel_app/models/availability_model.dart';

class TravelService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch all packages
  Future<List<PackageModel>> getPackages() async {
    try {
      // Temporarily removed orderBy('createdAt') to check if data exists at all
      // Documents missing the field would be excluded by orderBy
      final snapshot = await _firestore.collection('packages').get();
      return snapshot.docs.map((doc) => PackageModel.fromMap(doc.id, doc.data())).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Fetch popular packages
  Future<List<PackageModel>> getPopularPackages() async {
    try {
      // If isPopular field is missing from documents, this returns empty.
      // We check all packages and filter in memory if necessary for debugging, 
      // but let's try the query first.
      final snapshot = await _firestore
          .collection('packages')
          .where('isPopular', isEqualTo: true)
          .get();
      
      // Fallback: If no popular packages found, return first few from collection
      if (snapshot.docs.isEmpty) {
        final allDocs = await _firestore.collection('packages').limit(5).get();
        return allDocs.docs.map((doc) => PackageModel.fromMap(doc.id, doc.data())).toList();
      }

      return snapshot.docs.map((doc) => PackageModel.fromMap(doc.id, doc.data())).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Fetch top packages
  Future<List<PackageModel>> getTopPackages() async {
    try {
      final snapshot = await _firestore
          .collection('packages')
          .where('isTop', isEqualTo: true)
          .get();

      // Fallback
      if (snapshot.docs.isEmpty) {
        final allDocs = await _firestore.collection('packages').limit(5).get();
        return allDocs.docs.map((doc) => PackageModel.fromMap(doc.id, doc.data())).toList();
      }

      return snapshot.docs.map((doc) => PackageModel.fromMap(doc.id, doc.data())).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Fetch featured package
  Future<PackageModel?> getFeaturedPackage() async {
    try {
      final snapshot = await _firestore
          .collection('packages')
          .where('isFeatured', isEqualTo: true)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        return PackageModel.fromMap(snapshot.docs.first.id, snapshot.docs.first.data());
      }
      
      // Fallback: return any package if none marked as featured
      final anyDoc = await _firestore.collection('packages').limit(1).get();
      if (anyDoc.docs.isNotEmpty) {
        return PackageModel.fromMap(anyDoc.docs.first.id, anyDoc.docs.first.data());
      }

      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Fetch places
  Future<List<PlaceModel>> getPlaces() async {
    try {
      final snapshot = await _firestore.collection('places').get();
      return snapshot.docs.map((doc) => PlaceModel.fromMap(doc.id, doc.data())).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Fetch availability for a package
  Future<List<AvailabilityModel>> getPackageAvailability(String packageId) async {
    try {
      final snapshot = await _firestore
          .collection('packages')
          .doc(packageId)
          .collection('availability')
          .orderBy('date')
          .get();
      return snapshot.docs
          .map((doc) => AvailabilityModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}
