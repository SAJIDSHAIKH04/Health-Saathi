import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import '../data/medicine_database.dart';
import '../models/medicine.dart';
import '../theme/app_theme.dart';
import '../widgets/medicine_animation_widget.dart';

class MedicineDetailScreen extends ConsumerWidget {
  final String medicineId;

  const MedicineDetailScreen({super.key, required this.medicineId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medicine = findMedicineById(medicineId);
    final locale = context.locale.languageCode;

    if (medicine == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Medicine not found')),
        body: const Center(child: Text('This medicine could not be found.')),
      );
    }

    // Localized strings
    final name = medicine.getName(locale);
    final description = medicine.getDescription(locale);
    final genericName = medicine.genericName ?? '';
    final category = medicine.category;

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MedicineAnimationWidget(animationAsset: medicine.animationAsset),
          const SizedBox(height: 16),
          Text('$genericName • $category',
              style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          _sectionTitle(context, 'uses'.tr()),
          _bulletList(medicine.uses),
          const SizedBox(height: 16),
          _sectionTitle(context, 'dosage'.tr()),
          if (medicine.dosageInfo != null)
            _dosageCard(medicine.dosageInfo!) // ✅ non-null assertion after check
          else
            const Text('Dosage information not available'),
          const SizedBox(height: 16),
          _sectionTitle(context, 'side_effects'.tr()),
          _bulletList(medicine.sideEffects),
          const SizedBox(height: 16),
          _warningBlock(context, 'warnings'.tr(), medicine.warnings),
          const SizedBox(height: 16),
          _warningBlock(context, 'contraindications'.tr(), medicine.contraindications),
          const SizedBox(height: 16),
          _sectionTitle(context, 'interactions'.tr()),
          ...medicine.interactions.map((i) => _interactionTile(i)),
          const SizedBox(height: 16),
          _sectionTitle(context, 'pregnancy_safety'.tr()),
          // ✅ handle nullable pregnancySafety
          Text(medicine.pregnancySafety?.label ?? 'Not established',
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.warningOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppTheme.warningOrange),
                const SizedBox(width: 10),
                Expanded(child: Text(medicine.expiryWarning)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.lightbulb_outline, color: AppTheme.primaryBlue),
                const SizedBox(width: 10),
                Expanded(child: Text(medicine.tip)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Reminder feature coming soon.')),
                    );
                  },
                  icon: const Icon(Icons.alarm_add_outlined),
                  label: Text('set_reminder'.tr()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please consult a licensed doctor or pharmacist.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.medical_services_outlined),
                  label: Text('consult_doctor'.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    );
  }

  Widget _bulletList(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) => Text('•  $item')).toList(),
    );
  }

  Widget _dosageCard(DosageInfo dosage) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _dosageRow('Typical dose', dosage.typicalDose),
            _dosageRow('Max daily dose', dosage.maxDailyDose),
            _dosageRow('Form', dosage.form),
            _dosageRow('Frequency', dosage.frequency),
            if (dosage.specialInstructions != null)
              _dosageRow('Special instructions', dosage.specialInstructions!),
          ],
        ),
      ),
    );
  }

  Widget _dosageRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(color: Colors.black87, fontSize: 15),
          children: [
            TextSpan(text: '$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  Widget _warningBlock(BuildContext context, String title, List<String> items) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.emergencyRed.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.emergencyRed.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.emergencyRed)),
          const SizedBox(height: 6),
          ...items.map((item) => Text('•  $item')),
        ],
      ),
    );
  }

  Widget _interactionTile(MedicineInteraction interaction) {
    final severityColor = switch (interaction.severity) {
      InteractionSeverity.minor => AppTheme.safeGreen,
      InteractionSeverity.moderate => AppTheme.warningOrange,
      InteractionSeverity.major => AppTheme.emergencyRed,
      InteractionSeverity.contraindicated => AppTheme.emergencyRed,
    };
    return Card(
      child: ListTile(
        title: Text(interaction.interactingDrug),
        subtitle: Text(interaction.description),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: severityColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            interaction.severity.name.toUpperCase(),
            style: TextStyle(color: severityColor, fontWeight: FontWeight.bold, fontSize: 11),
          ),
        ),
      ),
    );
  }
}