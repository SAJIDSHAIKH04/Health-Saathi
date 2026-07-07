import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'dart:io';
import '../providers/auth_provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/quick_action_grid.dart';
import '../theme/app_theme.dart';
import '../theme/supported_languages.dart';
import '../state/app_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider);
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('home_title'.tr()),
        actions: [
          // Profile avatar
          Consumer(
            builder: (context, ref, _) {
              final profile = ref.watch(userProfileProvider).valueOrNull;
              return GestureDetector(
                onTap: () => context.push('/profile'),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundImage: profile?.profileImagePath != null
                        ? FileImage(File(profile!.profileImagePath!))
                        : null,
                    child: profile == null
                        ? const Icon(Icons.person, size: 18)
                        : Text(
                      profile.name.isNotEmpty ? profile.name[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.translate),
            tooltip: 'Language',
            onSelected: (code) => ref.read(currentLanguageProvider.notifier).state = code,
            itemBuilder: (context) => supportedLanguages
                .map((lang) => PopupMenuItem(
              value: lang.code,
              child: Text('${lang.nativeLabel} (${lang.englishLabel})'),
            ))
                .toList(),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'home_greeting'.tr(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              if (profileAsync.valueOrNull != null)
                Text(
                  'Welcome, ${profileAsync.value!.name}!'.tr(args: [profileAsync.value!.name]),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                ),
              const SizedBox(height: 24),
              QuickActionGrid(
                actions: [
                  QuickAction(
                    label: 'emergency'.tr(),
                    icon: Icons.emergency_rounded,
                    color: AppTheme.emergencyRed,
                    onTap: () => context.push('/ai-assistant'),
                  ),
                  QuickAction(
                    label: 'medicines'.tr(),
                    icon: Icons.medication_rounded,
                    color: AppTheme.primaryBlue,
                    onTap: () => context.push('/search'),
                  ),
                  QuickAction(
                    label: 'procedures'.tr(),
                    icon: Icons.list_alt_rounded,
                    color: AppTheme.safeGreen,
                    onTap: () => context.push('/search'),
                  ),
                  QuickAction(
                    label: 'chat'.tr(),
                    icon: Icons.chat_bubble_rounded,
                    color: AppTheme.warningOrange,
                    onTap: () => context.push('/chat'),
                  ),
                  // ❌ Profile quick action removed – use the app bar avatar instead
                  QuickAction(
                    label: 'For You'.tr(),
                    icon: Icons.health_and_safety,
                    color: Colors.teal,
                    onTap: () => context.push('/gender-recommendations'),
                  ),
                  QuickAction(
                    label: 'Reminders'.tr(),
                    icon: Icons.alarm,
                    color: Colors.orange,
                    onTap: () => context.push('/reminders'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}