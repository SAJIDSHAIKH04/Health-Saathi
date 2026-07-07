class UserProfile {
  final String userId;          // 👈 Required – matches the User.id
  String name;
  int age;
  Gender gender;
  double? weight;
  List<String> allergies;
  String? profileImagePath;

  UserProfile({
    required this.userId,
    required this.name,
    required this.age,
    required this.gender,
    this.weight,
    this.allergies = const [],
    this.profileImagePath,
  });
}

enum Gender { male, female, other }