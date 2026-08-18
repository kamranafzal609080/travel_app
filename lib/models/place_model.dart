import 'package:cloud_firestore/cloud_firestore.dart';

class PlaceModel {
  final String id;
  final String title;
  final String location;
  final String image;
  final double rating;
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
    return PlaceModel(
      id: id,
      title: map['title'] ?? '',
      location: map['location'] ?? '',
      image: map['image'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      visits: map['visits'] ?? 0,
      trendingScore: map['trendingScore'] ?? 0,
      description: map['description'] ?? '',
      gallery: List<String>.from(map['gallery'] ?? []),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      createdAt: map['createdAt'] != null ? (map['createdAt'] as Timestamp).toDate() : null,
      updatedAt: map['updatedAt'] != null ? (map['updatedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'location': location,
      'image': image,
      'rating': rating,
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
