import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../config/constants.dart';
import '../models/sighting_model.dart';
import '../services/storage_service.dart';

class SightingProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final StorageService _storage = StorageService();

  List<SightingModel> _sightings = [];
  bool _isLoading = false;
  String? _error;

  Future<String?> _saveLocalPhoto(File file) async {
    final dir = await getApplicationDocumentsDirectory();
    final photos = Directory('${dir.path}/sighting_photos');
    if (!await photos.exists()) await photos.create(recursive: true);
    final name = '${const Uuid().v4()}.jpg';
    final dest = File('${photos.path}/$name');
    await file.copy(dest.path);
    return dest.path;
  }
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<SightingModel> get sightings => _sightings;

  Future<void> loadSightings(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final snap = await _firestore
          .collection(AppConstants.sightingsCollection)
          .where('userId', isEqualTo: userId)
          .get();
      _sightings =
          snap.docs.map((d) => SightingModel.fromMap(d.id, d.data())).toList();
      _sightings.sort((a, b) => b.sightingDate.compareTo(a.sightingDate));
    } catch (e) {
      _error = e.toString();
      debugPrint('Load sightings: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<String?> addSighting({
    required String userId,
    required String speciesId,
    required String speciesCommonName,
    required String speciesScientificName,
    File? photoFile,
    double? latitude,
    double? longitude,
    String? locationName,
    required DateTime sightingDate,
    String notes = '',
    bool fromAi = false,
    double? aiConfidence,
    String? aiSuggestedLabel,
  }) async {
    try {
      // Local photo storage (no Firebase Storage needed).
      String? localPhotoPath;
      if (photoFile != null) {
        try {
          localPhotoPath = await _saveLocalPhoto(photoFile);
        } catch (e) {
          debugPrint('Local photo save failed: $e');
        }
      }

      final data = {
        'userId': userId,
        'speciesId': speciesId,
        'speciesCommonName': speciesCommonName,
        'speciesScientificName': speciesScientificName,
        'photoUrl': null,
        'localPhotoPath': localPhotoPath,
        'hasLocalPhoto': localPhotoPath != null,
        'latitude': latitude,
        'longitude': longitude,
        'locationName': locationName,
        'sightingDate': Timestamp.fromDate(sightingDate),
        'notes': notes,
        'fromAi': fromAi,
        'aiConfidence': aiConfidence,
        'aiSuggestedLabel': aiSuggestedLabel,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': null,
      };

      final ref = await _firestore
          .collection(AppConstants.sightingsCollection)
          .add(data);

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({'sightingCount': FieldValue.increment(1)});

      await loadSightings(userId);
      return ref.id;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateSighting({
    required String sightingId,
    required String userId,
    String? speciesId,
    String? speciesCommonName,
    String? speciesScientificName,
    File? newPhotoFile,
    String? existingPhotoUrl,
    double? latitude,
    double? longitude,
    String? locationName,
    DateTime? sightingDate,
    String? notes,
  }) async {
    try {
      String? photoUrl = existingPhotoUrl;
      if (newPhotoFile != null) {
        try {
          photoUrl = await _storage.uploadSightingPhoto(
            userId: userId,
            file: newPhotoFile,
          );
        } catch (_) {
          // keep existing photoUrl on Spark
        }
      }

      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (speciesId != null) updates['speciesId'] = speciesId;
      if (speciesCommonName != null) {
        updates['speciesCommonName'] = speciesCommonName;
      }
      if (speciesScientificName != null) {
        updates['speciesScientificName'] = speciesScientificName;
      }
      if (photoUrl != null) updates['photoUrl'] = photoUrl;
      if (latitude != null) updates['latitude'] = latitude;
      if (longitude != null) updates['longitude'] = longitude;
      if (locationName != null) updates['locationName'] = locationName;
      if (sightingDate != null) {
        updates['sightingDate'] = Timestamp.fromDate(sightingDate);
      }
      if (notes != null) updates['notes'] = notes;

      await _firestore
          .collection(AppConstants.sightingsCollection)
          .doc(sightingId)
          .update(updates);

      await loadSightings(userId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSighting(String sightingId, String userId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.sightingsCollection)
          .doc(sightingId)
          .get();
      final photoUrl = doc.data()?['photoUrl'] as String?;
      if (photoUrl != null && photoUrl.isNotEmpty) {
        await _storage.deletePhoto(photoUrl);
      }
      await _firestore
          .collection(AppConstants.sightingsCollection)
          .doc(sightingId)
          .delete();
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({'sightingCount': FieldValue.increment(-1)});
      await loadSightings(userId);
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  SightingModel? getById(String id) {
    try {
      return _sightings.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }
}
