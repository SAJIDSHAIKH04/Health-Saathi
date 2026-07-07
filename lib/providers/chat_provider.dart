import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:health_saathi/services/ai_medical_agent.dart';
import 'package:health_saathi/services/chatbot_engine.dart';
import 'package:health_saathi/services/api_client.dart';
import 'package:health_saathi/data/medical_procedures_database.dart';
import 'package:health_saathi/data/medicine_database.dart';
import 'package:health_saathi/models/procedure_step.dart';
import 'package:health_saathi/models/medicine.dart';

final Map<String, MedicalProcedure> proceduresMap = {
  for (var p in medicalProceduresDatabase) p.id: p,
};

final Map<String, Medicine> medicinesMap = {
  for (var m in medicineDatabase) m.id: m,
};

final aiAgentProvider = Provider<AIMedicalAgent>((ref) {
  final engine = ChatbotEngine(proceduresMap, medicinesMap);
  final apiClient = ApiClient();
  final cacheBox = Hive.box('aiCache');
  return AIMedicalAgent(engine, apiClient, cacheBox, proceduresMap, medicinesMap);
});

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

class ChatNotifier extends StateNotifier<ChatState> {
  final Ref ref;

  ChatNotifier(this.ref) : super(ChatState());

  Future<void> sendMessage(String text, String languageCode) async {
    // Add user message
    state = state.copyWith(
      messages: [...state.messages, ChatMessage(text: text, isUser: true)],
      isLoading: true,
      error: null,
    );

    try {
      // 🟢 DIRECT BACKEND TEST – FIRST!
      print('🟢 Trying direct backend call...');
      final apiClient = ApiClient();
      final answer = await apiClient.chat(text, languageCode);

      if (answer != null && answer.isNotEmpty) {
        print('✅ Backend returned answer: ${answer.substring(0, 50)}...');
        state = state.copyWith(
          messages: [
            ...state.messages,
            ChatMessage(
              text: answer,
              isUser: false,
              result: MedicalResult.generated(answer),
            ),
          ],
          isLoading: false,
        );
        return; // ✅ Success – don't continue to agent
      } else {
        print('⚠️ Direct backend returned empty – falling back to agent.');
      }
    } catch (e) {
      print('❌ Direct backend error: $e – falling back to agent.');
    }

    // 🔁 Fallback to the agent (local matcher)
    print('🟡 Using agent fallback...');
    try {
      final agent = ref.read(aiAgentProvider);
      final result = await agent.answer(text, languageCode);

      String responseText;
      if (result.type == 'procedure') {
        final proc = result.procedure!;
        final title = proc.getTitle(languageCode);
        final description = proc.getDescription(languageCode);
        final stepsText = proc.steps
            ?.map((s) => s.getDescription(languageCode))
            .join(' → ') ?? '';
        responseText = '📋 *$title*\n\n$description\n\n'
            'Steps: $stepsText\n\n'
            '⚠️ This is for educational purposes only. Always seek professional medical help.';
      } else if (result.type == 'medicine') {
        final med = result.medicine!;
        final title = med.getName(languageCode);
        final description = med.getDescription(languageCode);
        final dosage = med.dosageInfo?.typicalDose ?? 'Not specified';
        final warnings = med.warnings.isNotEmpty ? med.warnings.join('; ') : 'None listed';
        responseText = '💊 *$title*\n\n$description\n\n'
            'Dosage: $dosage\nWarnings: $warnings\n\n'
            '⚠️ Do not use without consulting a doctor.';
      } else if (result.type == 'generated') {
        responseText = result.generatedText ?? 'No response.';
      } else {
        responseText = result.fallbackMessage ?? 'I cannot help with that.';
      }

      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(text: responseText, isUser: false, result: result),
        ],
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

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref);
});