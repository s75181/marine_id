class UserModel {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final int sightingCount;
  final DateTime? createdAt;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.sightingCount = 0,
    this.createdAt,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      sightingCount: map['sightingCount'] ?? 0,
      createdAt: map['createdAt']?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'photoUrl': photoUrl,
    'sightingCount': sightingCount,
  };
}

