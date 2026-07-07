import 'dart:ui';

/// Metadata for one supported app language.
class LanguageOption {
  final String code; // e.g. 'en'
  final String countryCode; // e.g. 'US'
  final String nativeLabel; // e.g. 'मराठी'
  final String englishLabel; // e.g. 'Marathi'
  final String ttsLocale; // e.g. 'mr-IN' for flutter_tts / speech_to_text

  const LanguageOption({
    required this.code,
    required this.countryCode,
    required this.nativeLabel,
    required this.englishLabel,
    required this.ttsLocale,
  });

  Locale get locale => Locale(code, countryCode);
}

/// The 6 languages required by the spec.
const List<LanguageOption> supportedLanguages = [
  LanguageOption(
    code: 'en',
    countryCode: 'US',
    nativeLabel: 'English',
    englishLabel: 'English',
    ttsLocale: 'en-US',
  ),
  LanguageOption(
    code: 'hi',
    countryCode: 'IN',
    nativeLabel: 'हिन्दी',
    englishLabel: 'Hindi',
    ttsLocale: 'hi-IN',
  ),
  LanguageOption(
    code: 'mr',
    countryCode: 'IN',
    nativeLabel: 'मराठी',
    englishLabel: 'Marathi',
    ttsLocale: 'mr-IN',
  ),
  LanguageOption(
    code: 'gu',
    countryCode: 'IN',
    nativeLabel: 'ગુજરાતી',
    englishLabel: 'Gujarati',
    ttsLocale: 'gu-IN',
  ),
  LanguageOption(
    code: 'ta',
    countryCode: 'IN',
    nativeLabel: 'தமிழ்',
    englishLabel: 'Tamil',
    ttsLocale: 'ta-IN',
  ),
  LanguageOption(
    code: 'te',
    countryCode: 'IN',
    nativeLabel: 'తెలుగు',
    englishLabel: 'Telugu',
    ttsLocale: 'te-IN',
  ),
];

List<Locale> get supportedLocales => supportedLanguages.map((l) => l.locale).toList();

LanguageOption languageForCode(String code) {
  return supportedLanguages.firstWhere(
    (l) => l.code == code,
    orElse: () => supportedLanguages.first,
  );
}
