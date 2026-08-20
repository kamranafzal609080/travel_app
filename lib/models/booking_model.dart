import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String userId;
  final String packageId;
  final String packageTitle;
  final String packageImage;
  final String location;
  final String bookingType; // e.g., "package", "hotel", "flight"
  final String paymentMethod;
  final int duration;
  final DateTime startDate;
  final DateTime endDate;
  final int guests;
  final double price;
  final double totalAmount;
  final String bookingStatus; // "confirmed", "cancelled", "pending"
  final String paymentStatus; // "paid", "unpaid"
  final String? seat;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  BookingModel({
    required this.id,
    required this.userId,
    required this.packageId,
    required this.packageTitle,
    required this.packageImage,
    required this.location,
    required this.bookingType,
    required this.paymentMethod,
    required this.duration,
    required this.startDate,
    required this.endDate,
    required this.guests,
    required this.price,
    required this.totalAmount,
    required this.bookingStatus,
    required this.paymentStatus,
    this.seat,
    this.createdAt,
    this.updatedAt,
  });

  factory BookingModel.fromMap(String id, Map<String, dynamic> map) {
    return BookingModel(
      id: id,
      userId: map['userId'] ?? '',
      packageId: map['packageId'] ?? '',
      packageTitle: map['packageTitle'] ?? '',
      packageImage: map['packageImage'] ?? '',
      location: map['location'] ?? map['destination'] ?? '',
      bookingType: map['bookingType'] ?? 'package',
      paymentMethod: map['paymentMethod'] ?? '',
      duration: map['duration'] ?? 0,
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      guests: map['guests'] ?? 1,
      price: (map['price'] ?? 0).toDouble(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      bookingStatus: map['bookingStatus'] ?? map['status'] ?? 'pending',
      paymentStatus: map['paymentStatus'] ?? 'unpaid',
      seat: map['seat'],
      createdAt: map['createdAt'] != null ? (map['createdAt'] as Timestamp).toDate() : null,
      updatedAt: map['updatedAt'] != null ? (map['updatedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'packageId': packageId,
      'packageTitle': packageTitle,
      'packageImage': packageImage,
      'location': location,
      'bookingType': bookingType,
      'paymentMethod': paymentMethod,
      'duration': duration,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'guests': guests,
      'price': price,
      'totalAmount': totalAmount,
      'bookingStatus': bookingStatus,
      'paymentStatus': paymentStatus,
      'seat': seat,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
