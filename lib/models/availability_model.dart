import 'package:cloud_firestore/cloud_firestore.dart';

class AvailabilityModel {
  final String id;
  final DateTime date;
  final bool isAvailable;
  final double? price;
  final int? remainingSlots;

  AvailabilityModel({
    required this.id,
    required this.date,
    required this.isAvailable,
    this.price,
    this.remainingSlots,
  });

  factory AvailabilityModel.fromMap(String id, Map<String, dynamic> map) {
    return AvailabilityModel(
      id: id,
      date: (map['date'] as Timestamp).toDate(),
      isAvailable: map['isAvailable'] ?? true,
      price: (map['price'] as num?)?.toDouble(),
      remainingSlots: map['remainingSlots'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'isAvailable': isAvailable,
      'price': price,
      'remainingSlots': remainingSlots,
    };
  }
}
