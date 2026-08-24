import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String userId;

  // Common booking fields
  final String packageId;
  final String packageTitle;
  final String packageImage;
  final String location;
  final String bookingType;
  final String paymentMethod;

  final int duration;
  final DateTime startDate;
  final DateTime endDate;
  final int guests;

  final double price;
  final double totalAmount;

  final String bookingStatus;
  final String paymentStatus;

  // Flight-specific fields
  final String? fromCode;
  final String? fromCity;
  final String? toCode;
  final String? toCity;
  final String? departureTime;
  final String? arrivalTime;
  final String? airlineName;
  final String? airlineLogo;
  final String? flightClass;
  final String? flightNo;
  final String? gate;

  // Selected seat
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

    this.fromCode,
    this.fromCity,
    this.toCode,
    this.toCity,
    this.departureTime,
    this.arrivalTime,
    this.airlineName,
    this.airlineLogo,
    this.flightClass,
    this.flightNo,
    this.gate,

    this.seat,
    this.createdAt,
    this.updatedAt,
  });

  factory BookingModel.fromMap(
      String id,
      Map<String, dynamic> map,
      ) {
    return BookingModel(
      id: id,

      userId: map['userId'] ?? '',

      packageId: map['packageId'] ?? '',

      packageTitle: map['packageTitle'] ?? '',

      packageImage: map['packageImage'] ?? '',

      location:
      map['location'] ??
          map['destination'] ??
          '',

      bookingType:
      map['bookingType'] ?? 'package',

      paymentMethod:
      map['paymentMethod'] ?? '',

      duration:
      (map['duration'] ?? 0) is int
          ? map['duration'] ?? 0
          : int.tryParse(
        map['duration'].toString(),
      ) ??
          0,

      startDate:
      _timestampToDateTime(
        map['startDate'],
      ) ??
          DateTime.now(),

      endDate:
      _timestampToDateTime(
        map['endDate'],
      ) ??
          DateTime.now(),

      guests:
      (map['guests'] ?? 1) is int
          ? map['guests'] ?? 1
          : int.tryParse(
        map['guests'].toString(),
      ) ??
          1,

      price:
      _toDouble(map['price']),

      totalAmount:
      _toDouble(map['totalAmount']),

      bookingStatus:
      map['bookingStatus'] ??
          map['status'] ??
          'pending',

      paymentStatus:
      map['paymentStatus'] ??
          'unpaid',

      // Flight fields
      fromCode:
      map['fromCode']?.toString(),

      fromCity:
      map['fromCity']?.toString(),

      toCode:
      map['toCode']?.toString(),

      toCity:
      map['toCity']?.toString(),

      departureTime:
      map['departureTime']?.toString(),

      arrivalTime:
      map['arrivalTime']?.toString(),

      airlineName:
      map['airlineName']?.toString(),

      airlineLogo:
      map['airlineLogo']?.toString(),

      flightClass:
      map['flightClass']?.toString(),

      flightNo:
      map['flightNo']?.toString(),

      gate:
      map['gate']?.toString(),

      seat:
      map['seat']?.toString(),

      createdAt:
      _timestampToDateTime(
        map['createdAt'],
      ),

      updatedAt:
      _timestampToDateTime(
        map['updatedAt'],
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      // Common fields
      'userId': userId,
      'packageId': packageId,
      'packageTitle': packageTitle,
      'packageImage': packageImage,
      'location': location,
      'bookingType': bookingType,
      'paymentMethod': paymentMethod,

      'duration': duration,

      'startDate':
      Timestamp.fromDate(startDate),

      'endDate':
      Timestamp.fromDate(endDate),

      'guests': guests,

      'price': price,
      'totalAmount': totalAmount,

      'bookingStatus': bookingStatus,
      'paymentStatus': paymentStatus,

      // Flight fields
      'fromCode': fromCode,
      'fromCity': fromCity,
      'toCode': toCode,
      'toCity': toCity,
      'departureTime': departureTime,
      'arrivalTime': arrivalTime,
      'airlineName': airlineName,
      'airlineLogo': airlineLogo,
      'flightClass': flightClass,
      'flightNo': flightNo,
      'gate': gate,

      // Seat
      'seat': seat,

      // Timestamps
      'createdAt':
      createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : FieldValue.serverTimestamp(),

      'updatedAt':
      FieldValue.serverTimestamp(),
    };
  }

  // ============================================================
  // HELPERS
  // ============================================================

  static DateTime? _timestampToDateTime(
      dynamic value,
      ) {
    if (value == null) {
      return null;
    }

    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return null;
  }

  static double _toDouble(dynamic value) {
    if (value == null) {
      return 0.0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value.toString(),
    ) ??
        0.0;
  }
}