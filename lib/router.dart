import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:health_saathi/screens/reminder_list_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/profile_screen.dart'; // existing profile editing screen
import 'screens/disclaimer_screen.dart';
import 'screens/home_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/ai_assistant_screen.dart';
import 'screens/medical_search_screen.dart';
import 'screens/medicine_detail_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/gender_recommendation_screen.dart';
import 'screens/reminder_list_screen.dart';
import 'screens/add_reminder_screen.dart';
import 'widgets/procedure_viewer.dart';
import 'data/medical_procedures_database.dart';
import 'providers/auth_provider.dart';
import 'providers/user_profile_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final isLoggedIn = authState != null;

  return GoRouter(
    initialLocation: isLoggedIn ? '/' : '/login',
    redirect: (context, state) async {
      final goingToLogin = state.matchedLocation == '/login';
      final goingToSignup = state.matchedLocation == '/signup';
      final goingToProfileSetup = state.matchedLocation == '/profile-setup';

      // If not logged in and trying to access protected routes, redirect to login
      if (!isLoggedIn && !goingToLogin && !goingToSignup) {
        return '/login';
      }

      // If logged in and trying to access login/signup, redirect to home
      if (isLoggedIn && (goingToLogin || goingToSignup)) {
        return '/';
      }

      // If logged in and trying to access /, but no profile, redirect to profile-setup
      // We need to check profile existence asynchronously; we'll do it in the home screen.
      // For now, we'll let the home screen handle redirection.
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(), // edit profile
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) => const ChatScreen(),
      ),
      GoRoute(
        path: '/ai-assistant',
        builder: (context, state) => const AIAssistantScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const MedicalSearchScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/gender-recommendations',
        builder: (context, state) => const GenderRecommendationScreen(),
      ),
      GoRoute(
        path: '/reminders',
        builder: (context, state) => const ReminderListScreen(),
      ),
      GoRoute(
        path: '/add-reminder',
        builder: (context, state) => const AddReminderScreen(),
      ),
      GoRoute(
        path: '/medicine/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return MedicineDetailScreen(medicineId: id);
        },
      ),
      GoRoute(
        path: '/procedure/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final procedure = findProcedureById(id);
          if (procedure == null) {
            return const HomeScreen();
          }
          return ProcedureViewer(procedure: procedure);
        },
      ),
    ],
  );
});