import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../config/constants.dart';

class SpeciesImportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<Map<String, dynamic>> importFromAsset() async {
    final String raw =
    await rootBundle.loadString('assets/data/species_seed.json');
    final List<dynamic> list = json.decode(raw) as List<dynamic>;

    int imported = 0;
    int skipped = 0;
    final List<String> errors = [];

    final existingSnap =
    await _firestore.collection(AppConstants.speciesCollection).get();
    final existingNames = existingSnap.docs
        .map((d) => (d.data()['scientificName'] as String?)?.toLowerCase())
        .whereType<String>()
        .toSet();

    WriteBatch batch = _firestore.batch();
    int batchCount = 0;

    Future<void> commitBatch() async {
      if (batchCount == 0) return;
      try {
        await batch.commit();
      } catch (e) {
        errors.add(e.toString());
        debugPrint('Batch commit error: $e');
      }
      batch = _firestore.batch();
      batchCount = 0;
    }

    for (final item in list) {
      final map = Map<String, dynamic>.from(item as Map);
      final scientificName = (map['scientificName'] as String).trim();
      final key = scientificName.toLowerCase();

      if (existingNames.contains(key)) {
        skipped++;
        continue;
      }

      String docId = (map['modelLabel'] as String?)?.trim() ?? '';
      if (docId.isEmpty) {
        docId = scientificName
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
            .replaceAll(RegExp(r'^_|_$'), '');
      }

      final data = {
        'commonName': map['commonName'] ?? '',
        'scientificName': scientificName,
        'category': map['category'] ?? 'Fish',
        'habitat': map['habitat'] ?? '',
        'size': map['size'] ?? '',
        'diet': map['diet'] ?? '',
        'conservationStatus': map['conservationStatus'] ?? 'Not Evaluated',
        'description': map['description'] ?? '',
        'imageUrl': map['imageUrl'] ?? '',
        'aiSupported': map['aiSupported'] == true,
        'modelLabel': map['modelLabel'] ?? '',
        'sources': map['sources'] ?? {},
        'createdAt': FieldValue.serverTimestamp(),
      };

      final ref =
      _firestore.collection(AppConstants.speciesCollection).doc(docId);
      batch.set(ref, data, SetOptions(merge: false));
      existingNames.add(key);
      imported++;
      batchCount++;

      if (batchCount >= 400) {
        await commitBatch();
      }
    }

    await commitBatch();

    return {
      'imported': imported,
      'skipped': skipped,
      'total': list.length,
      'errors': errors,
    };
  }
}

