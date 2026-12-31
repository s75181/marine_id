class SpeciesModel {
  final String id;
  final String commonName;
  final String scientificName;
  final String category;
  final String habitat;
  final String size;
  final String diet;
  final String conservationStatus;
  final String description;
  final String imageUrl;
  final bool aiSupported;
  final String modelLabel;
  final Map<String, dynamic> sources;

  SpeciesModel({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.category,
    required this.habitat,
    required this.size,
    required this.diet,
    required this.conservationStatus,
    required this.description,
    this.imageUrl = '',
    this.aiSupported = false,
    this.modelLabel = '',
    this.sources = const {},
  });

  factory SpeciesModel.fromMap(String id, Map<String, dynamic> map) {
    return SpeciesModel(
      id: id,
      commonName: map['commonName'] ?? '',
      scientificName: map['scientificName'] ?? '',
      category: map['category'] ?? 'Fish',
      habitat: map['habitat'] ?? '',
      size: map['size'] ?? '',
      diet: map['diet'] ?? '',
      conservationStatus: map['conservationStatus'] ?? 'Not Evaluated',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      aiSupported: map['aiSupported'] == true,
      modelLabel: map['modelLabel'] ?? '',
      sources: Map<String, dynamic>.from(map['sources'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() => {
    'commonName': commonName,
    'scientificName': scientificName,
    'category': category,
    'habitat': habitat,
    'size': size,
    'diet': diet,
    'conservationStatus': conservationStatus,
    'description': description,
    'imageUrl': imageUrl,
    'aiSupported': aiSupported,
    'modelLabel': modelLabel,
    'sources': sources,
  };
}

