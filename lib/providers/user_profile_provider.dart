import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';
import '../services/database_helper.dart';
import 'auth_provider.dart';

final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

// Async provider that loads the profile for the current user
final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final user = ref.watch(authStateProvider);
  if (user == null) return null;
  final db = ref.watch(databaseHelperProvider);
  return await db.getProfile(user.id);
});

// Notifier for saving/updating profile
final profileNotifierProvider = StateNotifierProvider<ProfileNotifier, UserProfile?>((ref) {
  return ProfileNotifier(ref);
});

class ProfileNotifier extends StateNotifier<UserProfile?> {
  final Ref ref;

  ProfileNotifier(this.ref) : super(null);

  Future<void> loadProfile(String userId) async {
    final db = ref.read(databaseHelperProvider);
    state = await db.getProfile(userId);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final db = ref.read(databaseHelperProvider);
    final existing = await db.getProfile(profile.userId);
    if (existing == null) {
      await db.insertProfile(profile);
    } else {
      await db.updateProfile(profile);
    }
    state = profile;
  }

  Future<void> deleteProfile(String userId) async {
    final db = ref.read(databaseHelperProvider);
    await db.deleteProfile(userId);
    state = null;
  }

  Future<void> refresh() async {
    final user = ref.read(authStateProvider);
    if (user != null) {
      await loadProfile(user.id);
    } else {
      state = null;
    }
  }
}