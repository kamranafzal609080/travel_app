import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_app/models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'bookings';

  // Create booking
  Future<void> createBooking(BookingModel booking) async {
    try {
      await _firestore.collection(_collection).doc(booking.id).set(booking.toMap());
    } catch (e) {
      rethrow;
    }
  }

  // Get user's bookings
  Future<List<BookingModel>> getUserBookings(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs.map((doc) => BookingModel.fromMap(doc.id, doc.data())).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Check availability
  Future<bool> checkAvailability(String packageId) async {
    try {
      final doc = await _firestore.collection('packages').doc(packageId).get();
      if (doc.exists && doc.data() != null) {
        return doc.data()?['isAvailable'] ?? true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
