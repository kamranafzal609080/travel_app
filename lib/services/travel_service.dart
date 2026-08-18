import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/models/place_model.dart';

class TravelService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch all packages
  Future<List<PackageModel>> getPackages() async {
    try {
      final snapshot = await _firestore.collection('packages').orderBy('createdAt', descending: true).get();
      return snapshot.docs.map((doc) => PackageModel.fromMap(doc.id, doc.data())).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Fetch popular packages
  Future<List<PackageModel>> getPopularPackages() async {
    try {
      final snapshot = await _firestore
          .collection('packages')
          .where('isPopular', isEqualTo: true)
          .get();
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
}
