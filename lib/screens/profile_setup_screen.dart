import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_profile.dart';
import '../providers/user_profile_provider.dart';
import '../providers/auth_provider.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _weightController;
  late TextEditingController _allergiesController;
  Gender _selectedGender = Gender.male;
  File? _profileImage;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _ageController = TextEditingController();
    _weightController = TextEditingController();
    _allergiesController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _profileImage = File(picked.path));
    }
  }

  Future<String?> _saveImage(File image) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final path = '${dir.path}/$fileName';
      await image.copy(path);
      return path;
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      try {
        final user = ref.read(authStateProvider);
        if (user == null) return;

        String? imagePath;
        if (_profileImage != null) {
          imagePath = await _saveImage(_profileImage!);
        }

        final profile = UserProfile(
          userId: user.id,
          name: _nameController.text.trim(),
          age: int.parse(_ageController.text),
          gender: _selectedGender,
          weight: _weightController.text.isEmpty ? null : double.parse(_weightController.text),
          allergies: _allergiesController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
          profileImagePath: imagePath,
        );

        await ref.read(profileNotifierProvider.notifier).saveProfile(profile);
        context.go('/');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving profile: $e')),
        );
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Complete Profile'.tr())),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                  child: _profileImage == null ? const Icon(Icons.add_a_photo, size: 40) : null,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Name'.tr()),
                validator: (v) => v!.isEmpty ? 'Required'.tr() : null,
              ),
              TextFormField(
                controller: _ageController,
                decoration: InputDecoration(labelText: 'Age'.tr()),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required'.tr() : null,
              ),
              DropdownButtonFormField<Gender>(
                value: _selectedGender,
                items: Gender.values.map((g) {
                  return DropdownMenuItem(
                    value: g,
                    child: Text(g.name.tr()),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _selectedGender = v!),
                decoration: InputDecoration(labelText: 'Gender'.tr()),
              ),
              TextFormField(
                controller: _weightController,
                decoration: InputDecoration(labelText: 'Weight (kg)'.tr()),
                keyboardType: TextInputType.number,
              ),
              TextFormField(
                controller: _allergiesController,
                decoration: InputDecoration(labelText: 'Allergies (comma separated)'.tr()),
              ),
              const SizedBox(height: 20),
              _isSaving
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                onPressed: _saveProfile,
                child: Text('Save Profile'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}