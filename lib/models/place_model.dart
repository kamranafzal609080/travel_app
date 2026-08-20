import 'package:cloud_firestore/cloud_firestore.dart';

class PlaceModel {
  final String id;
  final String title;
  final String location;
  final String image;
  final double rating;
  final double price;
  final int visits;
  final int trendingScore;
  final String description;
  final List<String> gallery;
  final double? latitude;
  final double? longitude;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PlaceModel({
    required this.id,
    required this.title,
    required this.location,
    required this.image,
    required this.rating,
    this.price = 0.0,
    this.visits = 0,
    this.trendingScore = 0,
    this.description = '',
    this.gallery = const [],
    this.latitude,
    this.longitude,
    this.createdAt,
    this.updatedAt,
  });

  factory PlaceModel.fromMap(String id, Map<String, dynamic> map) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) {
        final cleaned = value.replaceAll(RegExp(r'[^0-9.]'), '');
        return double.tryParse(cleaned) ?? 0.0;
      }
      return 0.0;
    }

    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      if (value is String) {
        final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
        return int.tryParse(cleaned) ?? 0;
      }
      return 0;
    }

    List<String> parseGallery(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      if (value is String) {
        return value.split(',').map((e) => e.trim()).toList();
      }
      return [];
    }

    return PlaceModel(
      id: id,
      title: map['title'] ?? '',
      location: map['location'] ?? '',
      image: map['image'] ?? '',
      rating: parseDouble(map['rating']),
      price: parseDouble(map['price']),
      visits: parseInt(map['visits']),
      trendingScore: parseInt(map['trendingScore']),
      description: map['description'] ?? '',
      gallery: parseGallery(map['gallery']),
      latitude: map['latitude'] != null ? parseDouble(map['latitude']) : null,
      longitude: map['longitude'] != null ? parseDouble(map['longitude']) : null,
      createdAt: map['createdAt'] != null && map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate() : null,
      updatedAt: map['updatedAt'] != null && map['updatedAt'] is Timestamp 
          ? (map['updatedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'location': location,
      'image': image,
      'rating': rating,
      'price': price,
      'visits': visits,
      'trendingScore': trendingScore,
      'description': description,
      'gallery': gallery,
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
