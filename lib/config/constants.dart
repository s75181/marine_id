class AppConstants {
  static const String appName = 'MarineID';
  static const String appTagline =
      'Marine Species Identification & Sighting Records';
  static const String sdgInfo =
      'Supporting United Nations Sustainable Development Goal 14: Life Below Water';

  static const String usersCollection = 'users';
  static const String speciesCollection = 'species';
  static const String sightingsCollection = 'sightings';

  static const String tfliteModelPath = 'assets/models/marine_species.tflite';
  static const String tfliteLabelsPath = 'assets/models/labels.txt';
  static const double lowConfidenceThreshold = 0.45;
  static const int inputSize = 224;

  static const int minPasswordLength = 6;
}

