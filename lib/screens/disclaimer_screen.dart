import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../state/app_providers.dart';
import '../theme/app_theme.dart';

const String prefsDisclaimerKey = 'disclaimer_accepted';

/// Shown on first launch (and whenever the user resets it from Settings).
/// Requires explicit acceptance before the rest of the app is reachable —
/// enforced by the redirect logic in router.dart.
class DisclaimerScreen extends ConsumerStatefulWidget {
  const DisclaimerScreen({super.key});

  @override
  ConsumerState<DisclaimerScreen> createState() => _DisclaimerScreenState();
}

class _DisclaimerScreenState extends ConsumerState<DisclaimerScreen> {
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _checkPreviousAcceptance();
  }

  Future<void> _checkPreviousAcceptance() async {
    final prefs = await SharedPreferences.getInstance();
    final accepted = prefs.getBool(prefsDisclaimerKey) ?? false;
    if (accepted) {
      ref.read(disclaimerAcceptedProvider.notifier).state = true;
      if (mounted) context.go('/');
      return;
    }
    if (mounted) setState(() => _checking = false);
  }

  Future<void> _accept() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefsDisclaimerKey, true);
    ref.read(disclaimerAcceptedProvider.notifier).state = true;
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Icon(Icons.health_and_safety_rounded, size: 64, color: AppTheme.primaryBlue),
              const SizedBox(height: 24),
              Text(
                'disclaimer_title'.tr(),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    'disclaimer_body'.tr(),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _accept,
                  child: Text('disclaimer_accept'.tr()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
