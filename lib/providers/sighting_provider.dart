import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../config/constants.dart';
import '../models/sighting_model.dart';
import '../services/storage_service.dart';

class SightingProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final StorageService _storage = StorageService();

  List<SightingModel> _sightings = [];
  bool _isLoading = false;
  String? _error;

  List<SightingModel> get sightings => _sightings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSightings(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final snap = await _firestore
          .collection(AppConstants.sightingsCollection)
          .where('userId', isEqualTo: userId)
          .get();
      _sightings = snap.docs
          .map((d) => SightingModel.fromMap(d.id, d.data()))
          .toList();
      // Sort newest first in code (no composite index required)
      _sightings.sort((a, b) {
        final da = a.sightingDate ?? DateTime(1970);
        final db = b.sightingDate ?? DateTime(1970);
        return db.compareTo(da);
      });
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
      // Cloud Storage disabled on Spark.
      // Keep the selected photo local; do not upload it.
      const String? photoUrl = null;

      final data = {
        'userId': userId,
        'speciesId': speciesId,
        'speciesCommonName': speciesCommonName,
        'speciesScientificName': speciesScientificName,
        'photoUrl': photoUrl,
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
          .update({
        'sightingCount': FieldValue.increment(1),
      });

      await loadSightings(userId);
      return ref.id;
    } catch (e) {
      _error = e.toString();
      debugPrint('Add sighting error: $e');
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

      // Preserve an existing photo URL if one exists.
      // New photos are not uploaded on Spark.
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
      debugPrint('Update sighting error: $e');
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteSighting(String sightingId, String userId) async {
    try {
      await _firestore
          .collection(AppConstants.sightingsCollection)
          .doc(sightingId)
          .delete();

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'sightingCount': FieldValue.increment(-1),
      });

      await loadSightings(userId);
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('Delete sighting error: $e');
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
