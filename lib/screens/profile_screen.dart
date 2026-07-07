import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_profile.dart';
import '../providers/user_profile_provider.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _weightController;
  late TextEditingController _allergiesController;
  Gender _selectedGender = Gender.male;
  File? _profileImage;
  bool _isLoading = true;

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

  void _save() async {
    if (_formKey.currentState!.validate()) {
      final user = ref.read(authStateProvider);
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You must be logged in.')),
        );
        return;
      }

      String? imagePath;
      if (_profileImage != null) {
        imagePath = await _saveImage(_profileImage!);
      }

      final profile = UserProfile(
        userId: user.id,
        name: _nameController.text.trim(),
        age: int.parse(_ageController.text),
        gender: _selectedGender,
        weight: _weightController.text.isEmpty
            ? null
            : double.tryParse(_weightController.text),
        allergies: _allergiesController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        profileImagePath: imagePath, // keep existing if not changed
      );

      await ref.read(profileNotifierProvider.notifier).saveProfile(profile);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile saved'.tr())),
      );
      Navigator.pop(context);
    }
  }

  void _logout() {
    ref.read(authStateProvider.notifier).logout();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'.tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout'.tr(),
          ),
        ],
      ),
      body: profileAsync.when(
        data: (profile) {
          // Populate controllers once profile loads
          if (profile != null && _nameController.text.isEmpty) {
            _nameController.text = profile.name;
            _ageController.text = profile.age.toString();
            _weightController.text = profile.weight?.toString() ?? '';
            _allergiesController.text = profile.allergies.join(', ');
            _selectedGender = profile.gender;
            if (profile.profileImagePath != null) {
              _profileImage = File(profile.profileImagePath!);
            }
          }

          return _buildForm(profile);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error loading profile: $err'),
              ElevatedButton(
                onPressed: () => ref.refresh(userProfileProvider),
                child: Text('Retry'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(UserProfile? profile) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
                child: _profileImage == null
                    ? Icon(Icons.add_a_photo, size: 40, color: Colors.grey[600])
                    : null,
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
              decoration: InputDecoration(
                labelText: 'Allergies (comma separated)'.tr(),
                hintText: 'e.g. penicillin, nuts'.tr(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _save,
              child: Text('Save'.tr()),
            ),
          ],
        ),
      ),
    );
  }
}