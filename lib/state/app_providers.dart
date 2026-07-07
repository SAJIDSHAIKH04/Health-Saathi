import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/medicine.dart';
import '../models/procedure_step.dart';
import '../services/ai_medical_agent.dart';
import '../services/api_client.dart';
import '../services/chatbot_engine.dart';
import '../services/connectivity_service.dart';
import '../services/offline_procedure_cache.dart';
import '../services/stt_service.dart';
import '../services/tts_service.dart';
import '../theme/supported_languages.dart';
import '../data/medical_procedures_database.dart';
import '../data/medicine_database.dart';

// ---------------------------------------------------------------------------
// Service singletons
// ---------------------------------------------------------------------------

final offlineProcedureCacheProvider = Provider<OfflineProcedureCache>((ref) {
  return OfflineProcedureCache();
});

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final chatbotEngineProvider = Provider<ChatbotEngine>((ref) {
  // ✅ Explicit typed maps
  final proceduresMap = { for (var e in medicalProceduresDatabase) e.id : e };
  final medicinesMap = { for (var e in medicineDatabase) e.id : e };
  return ChatbotEngine(proceduresMap, medicinesMap);
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

final ttsServiceProvider = Provider<TtsService>((ref) {
  return TtsService();
});

final sttServiceProvider = Provider<SttService>((ref) {
  return SttService();
});

// ✅ Updated AIMedicalAgent provider with correct constructor
final aiMedicalAgentServiceProvider = Provider<AIMedicalAgent>((ref) {
  final engine = ref.watch(chatbotEngineProvider);
  final apiClient = ref.watch(apiClientProvider);
  final cacheBox = Hive.box('aiCache'); // ensure opened in main.dart

  // Build maps (same as above – we could refactor to a provider to avoid duplication)
  final proceduresMap = Map<String, MedicalProcedure>.fromIterable(
    medicalProceduresDatabase,
    key: (e) => e.id,
    value: (e) => e,
  );
  final medicinesMap = Map<String, Medicine>.fromIterable(
    medicineDatabase,
    key: (e) => e.id,
    value: (e) => e,
  );

  return AIMedicalAgent(
    engine,
    apiClient,
    cacheBox,
    proceduresMap,
    medicinesMap,
  );
});

// ---------------------------------------------------------------------------
// App-wide simple state
// ---------------------------------------------------------------------------

final currentLanguageProvider = StateProvider<String>((ref) => 'en');

final currentLanguageOptionProvider = Provider<LanguageOption>((ref) {
  return languageForCode(ref.watch(currentLanguageProvider));
});

final disclaimerAcceptedProvider = StateProvider<bool>((ref) => false);

final voiceInputEnabledProvider = StateProvider<bool>((ref) => true);
final voiceOutputEnabledProvider = StateProvider<bool>((ref) => true);

final isOnlineProvider = StateProvider<bool>((ref) => true);

final searchQueryProvider = StateProvider<String>((ref) => '');

enum SearchFilter { all, medicines, procedures, emergency }
final searchFilterProvider = StateProvider<SearchFilter>((ref) => SearchFilter.all);

final currentProcedureProvider = StateProvider<MedicalProcedure?>((ref) => null);