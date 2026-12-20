/// Case-insensitive "is this skill in the list" check.
bool skillIn(List<String> list, String skill) {
  final s = skill.trim().toLowerCase();
  return list.any((x) => x.trim().toLowerCase() == s);
}

class UserModel {
  final String uid;
  final String name;
  final String bio;
  final List<String> skillsToTeach;
  final List<String> skillsToLearn;
  final double latitude;
  final double longitude;
  final double rating;

  UserModel({
    required this.uid,
    required this.name,
    required this.bio,
    required this.skillsToTeach,
    required this.skillsToLearn,
    required this.latitude,
    required this.longitude,
    this.rating = 5.0,
  });

  UserModel copyWith({
    String? name,
    String? bio,
    List<String>? skillsToTeach,
    List<String>? skillsToLearn,
    double? latitude,
    double? longitude,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      bio: bio ?? this.bio,
      skillsToTeach: skillsToTeach ?? this.skillsToTeach,
      skillsToLearn: skillsToLearn ?? this.skillsToLearn,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      rating: rating,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'bio': bio,
      'skillsToTeach': skillsToTeach,
      'skillsToLearn': skillsToLearn,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      bio: map['bio'] ?? '',
      skillsToTeach: List<String>.from(map['skillsToTeach'] ?? []),
      skillsToLearn: List<String>.from(map['skillsToLearn'] ?? []),
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
    );
  }
}
