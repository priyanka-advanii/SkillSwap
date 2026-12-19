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
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      rating: (map['rating'] as num).toDouble(),
    );
  }
}