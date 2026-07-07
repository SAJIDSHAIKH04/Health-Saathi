import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../state/app_providers.dart';
import '../theme/supported_languages.dart';
import 'disclaimer_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _resetDisclaimer(BuildContext context, WidgetRef ref) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(prefsDisclaimerKey);
    ref.read(disclaimerAcceptedProvider.notifier).state = false;
    if (context.mounted) context.go('/disclaimer');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLangCode = ref.watch(currentLanguageProvider);
    final voiceInput = ref.watch(voiceInputEnabledProvider);
    final voiceOutput = ref.watch(voiceOutputEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr())),
      body: ListView(
        children: [
          _SectionHeader('language'.tr()),
          ...supportedLanguages.map((lang) => RadioListTile<String>(
                title: Text('${lang.nativeLabel} (${lang.englishLabel})'),
                value: lang.code,
                groupValue: currentLangCode,
                onChanged: (value) {
                  if (value != null) {
                    ref.read(currentLanguageProvider.notifier).state = value;
                  }
                },
              )),
          const Divider(),
          _SectionHeader('voice'.tr()),
          SwitchListTile(
            title: Text('voice_input'.tr()),
            subtitle: const Text('Enable microphone button in chat'),
            value: voiceInput,
            onChanged: (value) => ref.read(voiceInputEnabledProvider.notifier).state = value,
          ),
          SwitchListTile(
            title: Text('voice_output'.tr()),
            subtitle: const Text('Read procedure steps aloud'),
            value: voiceOutput,
            onChanged: (value) => ref.read(voiceOutputEnabledProvider.notifier).state = value,
          ),
          const Divider(),
          _SectionHeader('about'.tr()),
          const ListTile(
            title: Text('Health Saathi'),
            subtitle: Text(
              'Version 1.0.0 — Educational medical information tool. '
              'Not a substitute for professional medical advice.',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.restart_alt),
            title: Text('reset_disclaimer'.tr()),
            subtitle: const Text('Show the safety disclaimer again on next launch'),
            onTap: () => _resetDisclaimer(context, ref),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54),
      ),
    );
  }
}
