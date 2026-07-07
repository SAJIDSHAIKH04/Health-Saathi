import 'package:hive/hive.dart';

part 'user.g.dart';

@HiveType(typeId: 3)
class User {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String username;

  @HiveField(2)
  final String email;

  @HiveField(3)
  final String passwordHash;

  User({
    required this.id,
    required this.username,
    required this.email,
    required this.passwordHash,
  });
}