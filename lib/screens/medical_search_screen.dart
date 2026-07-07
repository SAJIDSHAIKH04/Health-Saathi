import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../data/medical_procedures_database.dart';
import '../data/medicine_database.dart';
import '../models/procedure_step.dart';
import '../state/app_providers.dart';
import '../widgets/guide_card.dart';

class MedicalSearchScreen extends ConsumerStatefulWidget {
  const MedicalSearchScreen({super.key});

  @override
  ConsumerState<MedicalSearchScreen> createState() => _MedicalSearchScreenState();
}

class _MedicalSearchScreenState extends ConsumerState<MedicalSearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final filter = ref.watch(searchFilterProvider);
    final locale = context.locale.languageCode; // current language

    // ------ PROCEDURES ------
    // Use the existing search function (which searches English fields)
    final matchedProcedures = query.isEmpty
        ? (filter == SearchFilter.emergency
        ? medicalProceduresDatabase
        .where((p) => p.severity == ProcedureSeverity.critical)
        .toList()
        : medicalProceduresDatabase)
        : searchProcedures(query); // this uses p.titles['en'], p.descriptions['en'], etc.

    // ------ MEDICINES ------
    // Build a filtered list; search in English name, genericName, and uses.
    final matchedMedicines = query.isEmpty
        ? medicineDatabase
        : medicineDatabase.where((m) {
      final nameEn = m.names['en']?.toLowerCase() ?? '';
      final generic = m.genericName?.toLowerCase() ?? '';
      final usesMatch = m.uses.any((u) => u.toLowerCase().contains(query.toLowerCase()));
      return nameEn.contains(query.toLowerCase()) ||
          generic.contains(query.toLowerCase()) ||
          usesMatch;
    }).toList();

    final showMedicines = filter == SearchFilter.all || filter == SearchFilter.medicines;
    final showProcedures = filter == SearchFilter.all ||
        filter == SearchFilter.procedures ||
        filter == SearchFilter.emergency;

    // Build the result widgets with localized titles/descriptions
    final results = <Widget>[
      if (showProcedures)
        ...matchedProcedures.map((p) => GuideCard(
          title: p.getTitle(locale), // localized title
          subtitle: p.getDescription(locale), // localized description
          icon: Icons.medical_services_rounded,
          severity: p.severity.name,
          onTap: () => context.push('/procedure/${p.id}'),
        )),
      if (showMedicines)
        ...matchedMedicines.map((m) => GuideCard(
          title: m.getName(locale), // localized name
          subtitle: m.getDescription(locale), // localized description
          icon: Icons.medication_rounded,
          onTap: () => context.push('/medicine/${m.id}'),
        )),
    ];

    return Scaffold(
      appBar: AppBar(title: Text('procedures'.tr())),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'search_hint'.tr(),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: query.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(searchQueryProvider.notifier).state = '';
                  },
                )
                    : null,
              ),
              onChanged: (value) => ref.read(searchQueryProvider.notifier).state = value,
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChipItem(label: 'filter_all'.tr(), value: SearchFilter.all),
                _FilterChipItem(label: 'filter_medicines'.tr(), value: SearchFilter.medicines),
                _FilterChipItem(label: 'filter_procedures'.tr(), value: SearchFilter.procedures),
                _FilterChipItem(label: 'filter_emergency'.tr(), value: SearchFilter.emergency),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: results.isEmpty
                ? Center(child: Text('no_results'.tr()))
                : ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: results,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _FilterChipItem extends ConsumerWidget {
  final String label;
  final SearchFilter value;

  const _FilterChipItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(searchFilterProvider);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: current == value,
        onSelected: (_) => ref.read(searchFilterProvider.notifier).state = value,
      ),
    );
  }
}