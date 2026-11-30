import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/auth_language_picker.dart';
import '../components/crop_selector_dropdown.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _districtController;
  late final TextEditingController _countryController;
  late final TextEditingController _stateController;
  late final TextEditingController _acreageController;
  late final TextEditingController _farmNameController;
  late final TextEditingController _otherCropsController;
  late final TextEditingController _irrigationController;
  late final TextEditingController _experienceController;
  String _selectedCrop = 'Guava';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppProvider>();
    final profile = provider.profile;
    final user = provider.currentUser ?? const <String, dynamic>{};
    _nameController = TextEditingController(
      text: user['full_name'] as String? ?? profile['name'] ?? '',
    );
    _locationController = TextEditingController(
      text: user['village_city'] as String? ?? profile['location'] ?? '',
    );
    _districtController = TextEditingController(
      text: user['district'] as String? ?? '',
    );
    _countryController = TextEditingController(
      text: user['country'] as String? ?? 'India',
    );
    _stateController = TextEditingController(
      text: user['state'] as String? ?? 'Gujarat',
    );
    _acreageController = TextEditingController(
      text: user['farm_size']?.toString() ?? profile['acreage'] ?? '',
    );
    _farmNameController = TextEditingController(
      text: user['farm_name'] as String? ?? '',
    );
    final savedCrops =
        (user['crops_cultivated'] as String? ??
                profile['primary_crop'] ??
                'Guava')
            .split(',')
            .map((crop) => crop.trim())
            .where((crop) => crop.isNotEmpty)
            .toList();
    _otherCropsController = TextEditingController(
      text: savedCrops.skip(1).join(', '),
    );
    _irrigationController = TextEditingController(
      text: user['irrigation_method'] as String? ?? '',
    );
    _experienceController = TextEditingController(
      text: user['farming_experience']?.toString() ?? '',
    );
    _selectedCrop = savedCrops.isEmpty ? 'Guava' : savedCrops.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _districtController.dispose();
    _countryController.dispose();
    _stateController.dispose();
    _acreageController.dispose();
    _farmNameController.dispose();
    _otherCropsController.dispose();
    _irrigationController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final provider = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    try {
      await provider.updateFarmerProfile({
        'full_name': _nameController.text.trim(),
        'village_city': _locationController.text.trim(),
        'district': _districtController.text.trim(),
        'country': _countryController.text.trim(),
        'preferred_language': provider.currentLocale.languageCode,
        'state': _stateController.text.trim(),
        'farm_name': _farmNameController.text.trim(),
        'crops_cultivated': [
          _selectedCrop,
          ..._otherCropsController.text
              .split(',')
              .map((crop) => crop.trim())
              .where((crop) => crop.isNotEmpty),
        ].join(', '),
        'farm_size': double.tryParse(_acreageController.text.trim()),
        'irrigation_method': _irrigationController.text.trim(),
        'farming_experience': int.tryParse(_experienceController.text.trim()),
      });
      await provider.updateProfile({
        'name': _nameController.text.trim(),
        'location': _locationController.text.trim(),
        'acreage': _acreageController.text.trim(),
        'primary_crop': _selectedCrop,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.profileSaveSuccess),
          backgroundColor: AppTheme.primaryGreen,
        ),
      );
      Navigator.of(context).pop();
    } on AuthException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.code == 'network'
                ? l10n.authNetworkError
                : l10n.profileSaveError,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileScreenTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthLanguagePicker(),
              const SizedBox(height: 16),
              Center(
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: AppTheme.accentLight,
                  child: const Icon(
                    Icons.person,
                    size: 54,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.profileFarmerName,
                  prefixIcon: const Icon(
                    Icons.person_outline,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? l10n.profileRequired
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _countryController,
                decoration: InputDecoration(
                  labelText: l10n.authCountry,
                  prefixIcon: const Icon(
                    Icons.public_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? l10n.authCountryRequired
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stateController,
                decoration: InputDecoration(
                  labelText: l10n.profileState,
                  prefixIcon: const Icon(
                    Icons.map_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? l10n.profileRequired
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _districtController,
                decoration: InputDecoration(
                  labelText: l10n.profileDistrict,
                  prefixIcon: const Icon(
                    Icons.location_city_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _locationController,
                decoration: InputDecoration(
                  labelText: l10n.profileFarmLocation,
                  prefixIcon: const Icon(
                    Icons.location_on_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _farmNameController,
                decoration: InputDecoration(
                  labelText: l10n.profileFarmName,
                  prefixIcon: const Icon(
                    Icons.home_work_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _acreageController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.profileTotalArea,
                  prefixIcon: const Icon(
                    Icons.landscape_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final area = double.tryParse(value.trim());
                  return area == null || area < 0
                      ? l10n.profileAreaInvalid
                      : null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                l10n.profileCrops,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppTheme.primaryDarkGreen,
                ),
              ),
              const SizedBox(height: 6),
              CropSelectorDropdown(
                selectedCrop: _selectedCrop,
                onChanged: (value) {
                  if (value != null) setState(() => _selectedCrop = value);
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _otherCropsController,
                decoration: InputDecoration(
                  labelText: l10n.profileOtherCrops,
                  prefixIcon: const Icon(
                    Icons.grass_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _irrigationController,
                decoration: InputDecoration(
                  labelText: l10n.profileIrrigation,
                  prefixIcon: const Icon(
                    Icons.water_drop_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _experienceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.profileExperience,
                  prefixIcon: const Icon(
                    Icons.work_history_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final years = int.tryParse(value.trim());
                  return years == null || years < 0 || years > 100
                      ? l10n.profileAreaInvalid
                      : null;
                },
              ),
              const SizedBox(height: 36),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveProfile,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(l10n.commonSave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
