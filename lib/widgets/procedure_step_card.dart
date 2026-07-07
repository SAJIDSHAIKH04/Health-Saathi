import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../models/procedure_step.dart';

class ProcedureStepCard extends StatelessWidget {
  final ProcedureStep step;
  final int stepNumber;

  const ProcedureStepCard({super.key, required this.step, required this.stepNumber});

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.languageCode;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${stepNumber}. ${step.getTitle(locale)}', // ✅ use getter
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              step.getDescription(locale), // ✅ use getter
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            if (step.tips.isNotEmpty) ...[
              const Text('Tips:', style: TextStyle(fontWeight: FontWeight.bold)),
              ...step.tips.map((tip) => Text('•  $tip')),
              const SizedBox(height: 8),
            ],
            if (step.warnings.isNotEmpty) ...[
              const Text('Warnings:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
              ...step.warnings.map((warning) => Text('•  $warning', style: const TextStyle(color: Colors.red))),
            ],
          ],
        ),
      ),
    );
  }
}