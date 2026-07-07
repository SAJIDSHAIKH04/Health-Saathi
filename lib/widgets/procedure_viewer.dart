import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/procedure_step.dart';
import '../state/app_providers.dart';
import '../widgets/procedure_step_card.dart';
import '../widgets/severity_banner.dart';
import '../services/tts_service.dart';

class ProcedureViewer extends ConsumerStatefulWidget {
  final MedicalProcedure procedure;

  const ProcedureViewer({super.key, required this.procedure});

  @override
  ConsumerState<ProcedureViewer> createState() => _ProcedureViewerState();
}

class _ProcedureViewerState extends ConsumerState<ProcedureViewer> {
  int _currentStep = 0;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.languageCode;
    final procedure = widget.procedure;
    final ttsService = ref.watch(ttsServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(procedure.getTitle(locale)), // ✅ use getter
      ),
      body: Column(
        children: [
          SeverityBanner(
            severity: procedure.severity,
            professionalHelpRequired: procedure.professionalHelpRequired,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    procedure.getDescription(locale), // ✅ use getter
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 16),
                  if (procedure.steps.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Step ${_currentStep + 1} of ${procedure.steps.length}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back),
                              onPressed: _currentStep > 0
                                  ? () => setState(() => _currentStep--)
                                  : null,
                            ),
                            IconButton(
                              icon: const Icon(Icons.arrow_forward),
                              onPressed: _currentStep < procedure.steps.length - 1
                                  ? () => setState(() => _currentStep++)
                                  : null,
                            ),
                            IconButton(
                              icon: const Icon(Icons.volume_up),
                              onPressed: () {
                                final step = procedure.steps[_currentStep];
                                final text =
                                    '${step.getTitle(locale)}. ${step.getDescription(locale)}'; // ✅ use getter
                                ttsService.speak(text);
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                    Expanded(
                      child: ProcedureStepCard(
                        step: procedure.steps[_currentStep],
                        stepNumber: _currentStep + 1,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}