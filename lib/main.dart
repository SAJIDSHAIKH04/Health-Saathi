import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:health_saathi/services/notification_service.dart';
import 'models/user.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'theme/supported_languages.dart';
import 'state/app_providers.dart';
import 'providers/chat_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notifications
  await NotificationService.init();

  // Hive for auth and caches
  await Hive.initFlutter();
  Hive.registerAdapter(UserAdapter());
  await Hive.openBox<User>('users');
  await Hive.openBox('appState'); // for currentUserId
  await Hive.openBox('aiCache');  // for AI responses

  // Localization
  await EasyLocalization.ensureInitialized();

  runApp(
    ProviderScope(
      child: EasyLocalization(
        supportedLocales: supportedLocales,
        path: 'assets/i18n',
        fallbackLocale: const Locale('en', 'US'),
        startLocale: const Locale('en', 'US'),
        useOnlyLangCode: false,
        child: const HealthSaathiApp(),
      ),
    ),
  );
}

class HealthSaathiApp extends ConsumerStatefulWidget {
  const HealthSaathiApp({super.key});

  @override
  ConsumerState<HealthSaathiApp> createState() => _HealthSaathiAppState();
}

class _HealthSaathiAppState extends ConsumerState<HealthSaathiApp> {
  @override
  void initState() {
    super.initState();
    _initServices();
  }

  Future<void> _initServices() async {
    await ref.read(offlineProcedureCacheProvider).init();
    await ref.read(ttsServiceProvider).init();

    final initialLanguage = languageForCode(ref.read(currentLanguageProvider));
    await ref.read(ttsServiceProvider).setLanguage(initialLanguage.ttsLocale);

    // Request notification permission
    await _requestNotificationPermission();

    ref.read(connectivityServiceProvider).onConnectivityChanged.listen((online) {
      ref.read(isOnlineProvider.notifier).state = online;
    });
    final initiallyOnline = await ref.read(connectivityServiceProvider).isOnline();
    ref.read(isOnlineProvider.notifier).state = initiallyOnline;
  }

  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.request();
    if (status.isGranted) {
      // permission granted
    } else if (status.isPermanentlyDenied) {
      // show dialog to open settings
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    ref.listen<String>(currentLanguageProvider, (previous, next) {
      if (previous == next) return;
      final option = languageForCode(next);
      context.setLocale(option.locale);
      ref.read(ttsServiceProvider).setLanguage(option.ttsLocale);
    });

    return MaterialApp.router(
      title: 'Health Saathi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
    );
  }
}