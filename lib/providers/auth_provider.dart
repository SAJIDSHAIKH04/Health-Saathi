import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/user.dart';

final userBoxProvider = Provider<Box<User>>((ref) {
  return Hive.box<User>('users');
});

final authStateProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier(ref.read(userBoxProvider));
});

class AuthNotifier extends StateNotifier<User?> {
  final Box<User> userBox;

  AuthNotifier(this.userBox) : super(_loadCurrentUser(userBox));

  static User? _loadCurrentUser(Box<User> box) {
    final appState = Hive.box('appState');
    final currentId = appState.get('currentUserId', defaultValue: '');
    if (currentId.isNotEmpty) {
      return box.get(currentId);
    }
    return null;
  }

  Future<void> signUp(String username, String email, String password) async {
    final user = User(
      id: const Uuid().v4(),
      username: username,
      email: email,
      passwordHash: password, // In real app, use hashing!
    );
    await userBox.put(user.id, user);
    _setCurrentUser(user.id);
    state = user;
  }

  Future<bool> login(String email, String password) async {
    final user = userBox.values.firstWhere(
          (u) => u.email == email && u.passwordHash == password,
      orElse: () => throw Exception('Invalid credentials'),
    );
    _setCurrentUser(user.id);
    state = user;
    return true;
  }

  void logout() {
    _setCurrentUser('');
    state = null;
  }

  void _setCurrentUser(String userId) {
    final appState = Hive.box('appState');
    appState.put('currentUserId', userId);
  }
}