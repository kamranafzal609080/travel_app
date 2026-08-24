import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/models/package_model.dart';
import 'package:travel_app/models/place_model.dart';
import 'package:travel_app/models/availability_model.dart';

class TravelService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // ============================================================
  // FETCH ALL PACKAGES
  // ============================================================
  Future<List<PackageModel>> getPackages() async {
    try {
      final snapshot =
      await _firestore.collection('packages').get();

      return snapshot.docs
          .map(
            (doc) => PackageModel.fromMap(
          doc.id,
          doc.data(),
        ),
      )
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // FETCH SINGLE PACKAGE BY ID
  // ============================================================
  Future<PackageModel?> getPackageById(
      String packageId) async {
    try {
      if (packageId.trim().isEmpty) {
        return null;
      }

      final doc = await _firestore
          .collection('packages')
          .doc(packageId.trim())
          .get();

      if (!doc.exists || doc.data() == null) {
        return null;
      }

      return PackageModel.fromMap(
        doc.id,
        doc.data()!,
      );
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // POPULAR PACKAGES
  // ============================================================
  Future<List<PackageModel>> getPopularPackages() async {
    try {
      final snapshot = await _firestore
          .collection('packages')
          .where('isPopular', isEqualTo: true)
          .get();

      if (snapshot.docs.isEmpty) {
        final allDocs = await _firestore
            .collection('packages')
            .limit(5)
            .get();

        return allDocs.docs
            .map(
              (doc) => PackageModel.fromMap(
            doc.id,
            doc.data(),
          ),
        )
            .toList();
      }

      return snapshot.docs
          .map(
            (doc) => PackageModel.fromMap(
          doc.id,
          doc.data(),
        ),
      )
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // TOP PACKAGES
  // ============================================================
  Future<List<PackageModel>> getTopPackages() async {
    try {
      final snapshot = await _firestore
          .collection('packages')
          .where('isTop', isEqualTo: true)
          .get();

      if (snapshot.docs.isEmpty) {
        final allDocs = await _firestore
            .collection('packages')
            .limit(5)
            .get();

        return allDocs.docs
            .map(
              (doc) => PackageModel.fromMap(
            doc.id,
            doc.data(),
          ),
        )
            .toList();
      }

      return snapshot.docs
          .map(
            (doc) => PackageModel.fromMap(
          doc.id,
          doc.data(),
        ),
      )
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // FEATURED PACKAGE
  // ============================================================
  Future<PackageModel?> getFeaturedPackage() async {
    try {
      final snapshot = await _firestore
          .collection('packages')
          .where('isFeatured', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return PackageModel.fromMap(
          snapshot.docs.first.id,
          snapshot.docs.first.data(),
        );
      }

      final anyDoc = await _firestore
          .collection('packages')
          .limit(1)
          .get();

      if (anyDoc.docs.isNotEmpty) {
        return PackageModel.fromMap(
          anyDoc.docs.first.id,
          anyDoc.docs.first.data(),
        );
      }

      return null;
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // FETCH PLACES
  // ============================================================
  Future<List<PlaceModel>> getPlaces() async {
    try {
      final snapshot =
      await _firestore.collection('places').get();

      return snapshot.docs
          .map(
            (doc) => PlaceModel.fromMap(
          doc.id,
          doc.data(),
        ),
      )
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // FETCH HOTELS
  // ============================================================
  Future<List<PackageModel>> getHotels() async {
    try {
      final snapshot = await _firestore
          .collection('packages')
          .where(
        'category',
        isEqualTo: 'hotel',
      )
          .get();

      if (snapshot.docs.isEmpty) {
        final allDocs = await _firestore
            .collection('packages')
            .limit(5)
            .get();

        return allDocs.docs
            .map(
              (doc) => PackageModel.fromMap(
            doc.id,
            doc.data(),
          ),
        )
            .toList();
      }

      return snapshot.docs
          .map(
            (doc) => PackageModel.fromMap(
          doc.id,
          doc.data(),
        ),
      )
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  // ============================================================
  // PACKAGE AVAILABILITY
  // ============================================================
  Future<List<AvailabilityModel>> getPackageAvailability(
      String packageId) async {
    try {
      final snapshot = await _firestore
          .collection('packages')
          .doc(packageId)
          .collection('availability')
          .orderBy('date')
          .get();

      return snapshot.docs
          .map(
            (doc) => AvailabilityModel.fromMap(
          doc.id,
          doc.data(),
        ),
      )
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}