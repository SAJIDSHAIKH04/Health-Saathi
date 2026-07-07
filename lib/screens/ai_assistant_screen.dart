import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/api_client.dart';
import '../models/procedure_step.dart';
import '../providers/chat_provider.dart';
import '../widgets/procedure_viewer.dart';
import '../widgets/severity_banner.dart';

class AIAssistantScreen extends ConsumerStatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  ConsumerState<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends ConsumerState<AIAssistantScreen> {
  final TextEditingController _controller = TextEditingController();

  Future<void> _submit() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    final languageCode = context.locale.languageCode;

    // 🧪 DIRECT TEST: Bypass the agent and call the backend directly
    try {
      final client = ApiClient();
      final answer = await client.chat(text, languageCode);
      if (answer != null && answer.isNotEmpty) {
        // Show directly in the chat
        final currentState = ref.read(chatProvider);
        ref.read(chatProvider.notifier).state = currentState.copyWith(
          messages: [
            ...currentState.messages,
            ChatMessage(text: text, isUser: true),
            ChatMessage(text: answer, isUser: false),
          ],
          isLoading: false,
        );
        print('✅ Direct backend response shown in chat.');
        return;
      } else {
        print('⚠️ Direct backend returned empty, falling back to normal flow.');
      }
    } catch (e) {
      print('❌ Direct backend error: $e');
    }

    // Normal flow (using the agent)
    await ref.read(chatProvider.notifier).sendMessage(text, languageCode);
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(chatProvider);
    final lastProcedureMessage = chatState.messages.lastWhere(
          (msg) => !msg.isUser && msg.result != null && msg.result!.type == 'procedure',
      orElse: () => ChatMessage(text: '', isUser: false, result: null),
    );
    final guide = lastProcedureMessage.result?.procedure;

    return Scaffold(
      appBar: AppBar(title: Text('ai_help'.tr())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SeverityBanner(
                severity: ProcedureSeverity.medium,
                professionalHelpRequired: false,
              ),
              const SizedBox(height: 16),
              Text(
                'What is the emergency?',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'e.g. "someone is choking"',
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(onPressed: _submit, icon: const Icon(Icons.search)),
                ],
              ),
              const SizedBox(height: 16),
              if (chatState.isLoading) const LinearProgressIndicator(),
              if (chatState.error != null)
                Text(chatState.error!, style: const TextStyle(color: Colors.red)),
              if (guide != null)
                Expanded(
                  child: ProcedureViewer(procedure: guide),
                )
              else
                const Expanded(
                  child: Center(
                    child: Text(
                      'Describe the situation above to get step-by-step guidance.\n'
                          'In a life-threatening emergency, call 108 immediately.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}