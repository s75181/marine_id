import 'dart:io';

import 'package:flutter/foundation.dart';

class StorageService {
  /// Firebase Storage is disabled for the free Spark plan.
  static const bool cloudStorageEnabled = false;

  /// No cloud upload. Returns null so Firestore can still save the sighting.
  Future<String?> uploadSightingPhoto({
    required String userId,
    required File file,
  }) async {
    if (!cloudStorageEnabled) {
      debugPrint('Cloud photo upload disabled. Using Firestore without photo.');
      return null;
    }

    return null;
  }

  /// No cloud photo deletion needed.
  Future<void> deletePhoto(String url) async {
    if (!cloudStorageEnabled) {
      debugPrint('Cloud photo deletion disabled.');
      return;
    }
  }
}


