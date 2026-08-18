import 'package:cloud_firestore/cloud_firestore.dart';

class PackageModel {
  final String id;
  final String title;
  final String image;
  final String location;
  final double price;
  final String priceUnit; // e.g., "Night", "Person"
  final double rating;
  final String reviews;
  final String duration;
  final String description;
  final List<String> gallery;
  final List<String> included; // e.g., ["flight", "transfer", "hotel", "food"]
  final double? latitude;
  final double? longitude;
  final bool isPopular;
  final bool isTop;
  final bool isFeatured;
  final String category; // e.g., "package", "hotel", "resort"
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PackageModel({
    required this.id,
    required this.title,
    required this.image,
    required this.location,
    required this.price,
    this.priceUnit = 'Night',
    required this.rating,
    this.reviews = '0',
    this.duration = '',
    this.description = '',
    this.gallery = const [],
    this.included = const [],
    this.latitude,
    this.longitude,
    this.isPopular = false,
    this.isTop = false,
    this.isFeatured = false,
    this.category = 'package',
    this.createdAt,
    this.updatedAt,
  });

  factory PackageModel.fromMap(String id, Map<String, dynamic> map) {
    return PackageModel(
      id: id,
      title: map['title'] ?? '',
      image: map['image'] ?? '',
      location: map['location'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      priceUnit: map['priceUnit'] ?? 'Night',
      rating: (map['rating'] ?? 0).toDouble(),
      reviews: map['reviews'] ?? '0',
      duration: map['duration'] ?? '',
      description: map['description'] ?? '',
      gallery: List<String>.from(map['gallery'] ?? []),
      included: List<String>.from(map['included'] ?? []),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      isPopular: map['isPopular'] ?? false,
      isTop: map['isTop'] ?? false,
      isFeatured: map['isFeatured'] ?? false,
      category: map['category'] ?? 'package',
      createdAt: map['createdAt'] != null ? (map['createdAt'] as Timestamp).toDate() : null,
      updatedAt: map['updatedAt'] != null ? (map['updatedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'image': image,
      'location': location,
      'price': price,
      'priceUnit': priceUnit,
      'rating': rating,
      'reviews': reviews,
      'duration': duration,
      'description': description,
      'gallery': gallery,
      'included': included,
      'latitude': latitude,
      'longitude': longitude,
      'isPopular': isPopular,
      'isTop': isTop,
      'isFeatured': isFeatured,
      'category': category,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}
