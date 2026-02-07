import 'package:cloud_firestore/cloud_firestore.dart';

class ItemModel {
  final String id;
  final String title;
  final String description;
  final String type; // lost/found
  final String status; // open/closed
  final String imageUrl;
  final String ownerId;
  final String ownerName;
  final DateTime date;
  final String locationName;
  final double lat;
  final double lng;
  final DateTime createdAt;

  const ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.status,
    required this.imageUrl,
    required this.ownerId,
    required this.ownerName,
    required this.date,
    required this.locationName,
    required this.lat,
    required this.lng,
    required this.createdAt,
  });

  // ✅ Needed for FirestoreService.addItem()
  ItemModel copyWith({
    String? id,
    String? title,
    String? description,
    String? type,
    String? status,
    String? imageUrl,
    String? ownerId,
    String? ownerName,
    DateTime? date,
    String? locationName,
    double? lat,
    double? lng,
    DateTime? createdAt,
  }) {
    return ItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      ownerId: ownerId ?? this.ownerId,
      ownerName: ownerName ?? this.ownerName,
      date: date ?? this.date,
      locationName: locationName ?? this.locationName,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// ✅ Save id inside document too (optional, but useful)
  Map<String, dynamic> toMap() => {
    "id": id,
    "title": title,
    "description": description,
    "type": type,
    "status": status,
    "imageUrl": imageUrl,
    "ownerId": ownerId,
    "ownerName": ownerName,
    "date": Timestamp.fromDate(date),
    "locationName": locationName,
    "lat": lat,
    "lng": lng,
    "createdAt": Timestamp.fromDate(createdAt),
  };

  factory ItemModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    return ItemModel(
      id: doc.id,
      title: data["title"] ?? "",
      description: data["description"] ?? "",
      type: data["type"] ?? "lost",
      status: data["status"] ?? "open",
      imageUrl: data["imageUrl"] ?? "",
      ownerId: data["ownerId"] ?? "",
      ownerName: data["ownerName"] ?? "",
      date: (data["date"] as Timestamp?)?.toDate() ?? DateTime.now(),
      locationName: data["locationName"] ?? "",
      lat: (data["lat"] as num?)?.toDouble() ?? 0.0,
      lng: (data["lng"] as num?)?.toDouble() ?? 0.0,
      createdAt: (data["createdAt"] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// ✅ optional (useful when reading from map not document)
  factory ItemModel.fromMap(Map<String, dynamic> data) {
    return ItemModel(
      id: data["id"] ?? "",
      title: data["title"] ?? "",
      description: data["description"] ?? "",
      type: data["type"] ?? "lost",
      status: data["status"] ?? "open",
      imageUrl: data["imageUrl"] ?? "",
      ownerId: data["ownerId"] ?? "",
      ownerName: data["ownerName"] ?? "",
      date: (data["date"] as Timestamp?)?.toDate() ?? DateTime.now(),
      locationName: data["locationName"] ?? "",
      lat: (data["lat"] as num?)?.toDouble() ?? 0.0,
      lng: (data["lng"] as num?)?.toDouble() ?? 0.0,
      createdAt: (data["createdAt"] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
