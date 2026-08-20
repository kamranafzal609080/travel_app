import 'package:cloud_firestore/cloud_firestore.dart';

class FlightModel {
  final String id;
  final String fromCode;
  final String fromCity;
  final String toCode;
  final String toCity;
  final String duration;
  final String departureTime;
  final String arrivalTime;
  final DateTime date;
  final String airlineName;
  final String airlineLogo;
  final double price;
  final String flightClass; // Economy, Business, Elite
  final String flightNo;
  final String gate;

  FlightModel({
    required this.id,
    required this.fromCode,
    required this.fromCity,
    required this.toCode,
    required this.toCity,
    required this.duration,
    required this.departureTime,
    required this.arrivalTime,
    required this.date,
    required this.airlineName,
    required this.airlineLogo,
    required this.price,
    this.flightClass = 'Economy',
    this.flightNo = 'RD8CV',
    this.gate = 'B2',
  });

  factory FlightModel.fromMap(String id, Map<String, dynamic> map) {
    return FlightModel(
      id: id,
      fromCode: map['fromCode'] ?? '',
      fromCity: map['fromCity'] ?? '',
      toCode: map['toCode'] ?? '',
      toCity: map['toCity'] ?? '',
      duration: map['duration'] ?? '',
      departureTime: map['departureTime'] ?? '',
      arrivalTime: map['arrivalTime'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      airlineName: map['airlineName'] ?? '',
      airlineLogo: map['airlineLogo'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      flightClass: map['flightClass'] ?? 'Economy',
      flightNo: map['flightNo'] ?? 'RD8CV',
      gate: map['gate'] ?? 'B2',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'fromCode': fromCode,
      'fromCity': fromCity,
      'toCode': toCode,
      'toCity': toCity,
      'duration': duration,
      'departureTime': departureTime,
      'arrivalTime': arrivalTime,
      'date': Timestamp.fromDate(date),
      'airlineName': airlineName,
      'airlineLogo': airlineLogo,
      'price': price,
      'flightClass': flightClass,
      'flightNo': flightNo,
      'gate': gate,
    };
  }

  FlightModel copyWith({DateTime? date}) {
    return FlightModel(
      id: id,
      fromCode: fromCode,
      fromCity: fromCity,
      toCode: toCode,
      toCity: toCity,
      duration: duration,
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      date: date ?? this.date,
      airlineName: airlineName,
      airlineLogo: airlineLogo,
      price: price,
      flightClass: flightClass,
      flightNo: flightNo,
      gate: gate,
    );
  }
}
