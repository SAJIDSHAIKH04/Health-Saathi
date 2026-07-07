import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../providers/user_profile_provider.dart';
import '../state/app_providers.dart';
import '../theme/supported_languages.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final currentLang = ref.watch(currentLanguageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Login'.tr()),
        actions: [
          // Language selector in app bar
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            tooltip: 'Language'.tr(),
            onSelected: (code) {
              ref.read(currentLanguageProvider.notifier).state = code;
            },
            itemBuilder: (context) {
              return supportedLanguages.map((lang) {
                return PopupMenuItem<String>(
                  value: lang.code,
                  child: Text('${lang.nativeLabel} (${lang.englishLabel})'),
                );
              }).toList();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'.tr()),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Password'.tr()),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
              onPressed: _login,
              child: Text('Login'.tr()),
            ),
            TextButton(
              onPressed: () => context.push('/signup'),
              child: Text('Create account'.tr()),
            ),
            const SizedBox(height: 20),
            // Language selector in body (optional, but shown here as alternative)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.language, size: 16),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: currentLang,
                  items: supportedLanguages.map((lang) {
                    return DropdownMenuItem<String>(
                      value: lang.code,
                      child: Text(lang.nativeLabel),
                    );
                  }).toList(),
                  onChanged: (code) {
                    if (code != null) {
                      ref.read(currentLanguageProvider.notifier).state = code;
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields'.tr())),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      final success = await ref.read(authStateProvider.notifier).login(email, password);
      if (success) {
        final profile = await ref.read(userProfileProvider.future);
        if (profile == null) {
          context.go('/profile-setup');
        } else {
          context.go('/');
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
}