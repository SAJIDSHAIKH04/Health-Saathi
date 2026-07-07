import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import '../providers/user_profile_provider.dart';
import '../data/medicine_database.dart';
import '../models/medicine.dart';

class GenderRecommendationScreen extends ConsumerWidget {
  const GenderRecommendationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final locale = context.locale.languageCode;

    return Scaffold(
      appBar: AppBar(title: Text('Medicines for You'.tr())),
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.person_off, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text('Please set up your profile first'.tr()),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => context.go('/profile'),
                    child: Text('Go to Profile'.tr()),
                  ),
                ],
              ),
            );
          }

          final gender = profile.gender;
          List<Medicine> recommended = medicineDatabase;
          if (gender != null) {
            final genderKey = gender.name; // 'male', 'female', 'other'
            recommended = medicineDatabase.where((med) {
              final tag = med.genderTag;
              return tag == null || tag == 'both' || tag == genderKey;
            }).toList();
          }

          if (recommended.isEmpty) {
            return Center(child: Text('No recommendations available'.tr()));
          }

          return ListView.builder(
            itemCount: recommended.length,
            itemBuilder: (context, index) {
              final med = recommended[index];
              // ✅ Use language-aware getters
              final title = med.getName(locale);
              final description = med.getDescription(locale);

              return ListTile(
                title: Text(title),
                subtitle: Text(description.isNotEmpty ? description : 'No description available'.tr()),
                trailing: med.genderTag != null
                    ? Chip(
                  label: Text(med.genderTag!),
                  backgroundColor: med.genderTag == 'male'
                      ? Colors.blue[100]
                      : med.genderTag == 'female'
                      ? Colors.pink[100]
                      : Colors.grey[300],
                )
                    : null,
                onTap: () => context.push('/medicine/${med.id}'),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}