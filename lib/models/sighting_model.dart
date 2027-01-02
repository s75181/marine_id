import 'package:cloud_firestore/cloud_firestore.dart';

class SightingModel {
  final String id;
  final String userId;
  final String speciesId;
  final String speciesCommonName;
  final String speciesScientificName;
  final String? photoUrl;
  final String? localPhotoPath;
  final double? latitude;
  final double? longitude;
  final String? locationName;
  final DateTime sightingDate;
  final String notes;
  final bool fromAi;
  final double? aiConfidence;
  final String? aiSuggestedLabel;
  final DateTime createdAt;
  final DateTime? updatedAt;

  SightingModel({
    required this.id,
    required this.userId,
    required this.speciesId,
    required this.speciesCommonName,
    required this.speciesScientificName,
    this.photoUrl,
    this.localPhotoPath,
    this.latitude,
    this.longitude,
    this.locationName,
    required this.sightingDate,
    this.notes = '',
    this.fromAi = false,
    this.aiConfidence,
    this.aiSuggestedLabel,
    required this.createdAt,
    this.updatedAt,
  });

  factory SightingModel.fromMap(String id, Map<String, dynamic> map) {
    return SightingModel(
      id: id,
      userId: map['userId'] ?? '',
      speciesId: map['speciesId'] ?? '',
      speciesCommonName: map['speciesCommonName'] ?? '',
      speciesScientificName: map['speciesScientificName'] ?? '',
      photoUrl: map['photoUrl'],
      localPhotoPath: map['localPhotoPath'],
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      locationName: map['locationName'],
      sightingDate: (map['sightingDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: map['notes'] ?? '',
      fromAi: map['fromAi'] == true,
      aiConfidence: (map['aiConfidence'] as num?)?.toDouble(),
      aiSuggestedLabel: map['aiSuggestedLabel'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'speciesId': speciesId,
    'speciesCommonName': speciesCommonName,
    'speciesScientificName': speciesScientificName,
    'photoUrl': photoUrl,
    'localPhotoPath': localPhotoPath,
    'latitude': latitude,
    'longitude': longitude,
    'locationName': locationName,
    'sightingDate': Timestamp.fromDate(sightingDate),
    'notes': notes,
    'fromAi': fromAi,
    'aiConfidence': aiConfidence,
    'aiSuggestedLabel': aiSuggestedLabel,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
  };
}
