import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:uuid/uuid.dart';
import '../models/medicine.dart';
import '../models/medicine_reminder.dart';
import '../data/medicine_database.dart';
import '../providers/reminder_provider.dart';
import '../providers/auth_provider.dart';

class AddReminderScreen extends ConsumerStatefulWidget {
  const AddReminderScreen({super.key});

  @override
  ConsumerState<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends ConsumerState<AddReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  Medicine? _selectedMedicine;
  String _dosage = '';
  TimeOfDay _time = TimeOfDay.now();
  List<int> _selectedDays = [];
  String _note = '';

  final List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider);
    final locale = context.locale.languageCode; // get current language

    return Scaffold(
      appBar: AppBar(title: Text('Add Reminder'.tr())),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<Medicine>(
                decoration: InputDecoration(labelText: 'Medicine'.tr()),
                items: medicineDatabase.map((m) {
                  // ✅ Use getName() with current locale
                  final displayName = m.getName(locale);
                  return DropdownMenuItem(
                    value: m,
                    child: Text(displayName),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedMedicine = v),
                validator: (v) => v == null ? 'Select a medicine'.tr() : null,
              ),
              TextFormField(
                decoration: InputDecoration(labelText: 'Dosage (e.g. 500mg)'.tr()),
                onChanged: (v) => _dosage = v,
                validator: (v) => v!.isEmpty ? 'Required'.tr() : null,
              ),
              ListTile(
                title: Text('Time'.tr()),
                subtitle: Text(_time.format(context)),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _time,
                  );
                  if (picked != null) setState(() => _time = picked);
                },
              ),
              const SizedBox(height: 8),
              Text('Repeat on'.tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
              Wrap(
                spacing: 8.0,
                children: List.generate(7, (index) {
                  final dayNum = index + 1; // 1=Monday
                  final isSelected = _selectedDays.contains(dayNum);
                  return FilterChip(
                    label: Text(_weekdays[index].tr()),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedDays.add(dayNum);
                        } else {
                          _selectedDays.remove(dayNum);
                        }
                      });
                    },
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextFormField(
                decoration: InputDecoration(labelText: 'Note (optional)'.tr()),
                onChanged: (v) => _note = v,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate() && _selectedDays.isNotEmpty) {
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('You must be logged in to add a reminder.')),
                      );
                      return;
                    }

                    final med = _selectedMedicine!;
                    final name = med.getName(locale); // store localized name

                    final reminder = MedicineReminder(
                      id: const Uuid().v4(),
                      userId: user.id,
                      medicineId: med.id,
                      medicineName: name, // ✅ use localized name
                      dosage: _dosage,
                      hour: _time.hour,
                      minute: _time.minute,
                      daysOfWeek: _selectedDays,
                      note: _note,
                    );

                    ref.read(reminderNotifierProvider.notifier).addReminder(reminder);
                    Navigator.pop(context);
                  } else if (_selectedDays.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Select at least one day'.tr())),
                    );
                  }
                },
                child: Text('Save Reminder'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}