import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:health_saathi/services/ai_medical_agent.dart';
import 'package:health_saathi/services/chatbot_engine.dart';
import 'package:health_saathi/services/api_client.dart';
import 'package:health_saathi/data/medical_procedures_database.dart';
import 'package:health_saathi/data/medicine_database.dart';
import 'package:health_saathi/models/procedure_step.dart';
import 'package:health_saathi/models/medicine.dart';

// Build maps
final Map<String, MedicalProcedure> proceduresMap = Map.fromIterable(
  medicalProceduresDatabase,
  key: (e) => e.id,
  value: (e) => e,
);

final Map<String, Medicine> medicinesMap = Map.fromIterable(
  medicineDatabase,
  key: (e) => e.id,
  value: (e) => e,
);

// Agent provider
final aiAgentProvider = Provider<AIMedicalAgent>((ref) {
  final engine = ChatbotEngine(proceduresMap, medicinesMap);
  final apiClient = ApiClient();
  final cacheBox = Hive.box('aiCache');
  return AIMedicalAgent(engine, apiClient, cacheBox, proceduresMap, medicinesMap);
});

// Chat message model
class ChatMessage {
  final String text;
  final bool isUser;
  final MedicalResult? result;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.result,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

// Chat state
class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  ChatState({this.messages = const [], this.isLoading = false, this.error});

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Chat notifier
class ChatNotifier extends StateNotifier<ChatState> {
  final Ref ref;

  ChatNotifier(this.ref) : super(ChatState());

  Future<void> sendMessage(String text, String languageCode) async {
    state = state.copyWith(
      messages: [...state.messages, ChatMessage(text: text, isUser: true)],
      isLoading: true,
      error: null,
    );

    try {
      final agent = ref.read(aiAgentProvider);
      final result = await agent.answer(text, languageCode);

      String responseText;
      if (result.type == 'procedure') {
        final proc = result.procedure!;
        // ✅ Use language‑aware getters
        final title = proc.getTitle(languageCode);
        final description = proc.getDescription(languageCode);
        final stepsText = proc.steps?.map((s) => s.getDescription(languageCode)).join(' → ') ?? '';
        responseText = '📋 *$title*\n\n$description\n\n'
            'Steps: $stepsText\n\n'
            '⚠️ This is for educational purposes only. Always seek professional medical help.';
      } else if (result.type == 'medicine') {
        final med = result.medicine!;
        // ✅ Use language‑aware getters
        final title = med.getName(languageCode);
        final description = med.getDescription(languageCode);
        final dosage = med.dosageInfo?.typicalDose ?? 'Not specified';
        final warnings = med.warnings?.join('; ') ?? 'None listed';
        responseText = '💊 *$title*\n\n$description\n\n'
            'Dosage: $dosage\nWarnings: $warnings\n\n'
            '⚠️ Do not use without consulting a doctor.';
      } else {
        responseText = result.fallbackMessage!;
      }

      state = state.copyWith(
        messages: [...state.messages, ChatMessage(text: responseText, isUser: false, result: result)],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void clearMessages() {
    state = ChatState();
  }
}

// ✅ Provider for the chat screen to watch
final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref);
});