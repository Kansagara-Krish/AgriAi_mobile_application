import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/agri_header_back_button.dart';
import '../components/animated_page_content.dart';
import '../components/auth_language_picker.dart';
import '../components/crop_selector_dropdown.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../services/auth_service.dart';
import 'my_reports_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _mobileController;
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
  bool _whatsappOptIn = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppProvider>();
    final profile = provider.profile;
    final user = provider.currentUser ?? const <String, dynamic>{};
    _nameController = TextEditingController(
      text: user['full_name'] as String? ?? profile['name'] ?? '',
    );
    _emailController = TextEditingController(
      text: user['email'] as String? ?? '',
    );
    _mobileController = TextEditingController(
      text: user['mobile_number'] as String? ?? '',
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
    _whatsappOptIn = user['whatsapp_opt_in'] == true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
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
        'email': _emailController.text.trim(),
        'mobile_number': _mobileController.text.trim(),
        'whatsapp_opt_in': _whatsappOptIn,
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
                : error.code == 'insecure_connection'
                ? l10n.authSecureConnectionRequired
                : error.code == 'account_exists'
                ? l10n.authAccountExists
                : error.code == 'invalid_email'
                ? l10n.authEmailInvalid
                : error.code == 'invalid_mobile'
                ? l10n.authMobileInvalid
                : error.code == 'mobile_number_exists'
                ? l10n.authMobileExists
                : l10n.profileSaveError,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.accentOnSurface(context)),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppTheme.accentOnSurface(context),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.profileScreenTitle),
      ),
      body: AnimatedPageContent(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthLanguagePicker(),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.description_outlined,
                      color: AppTheme.accentOnSurface(context),
                    ),
                    title: Text(l10n.profileMyReports),
                    subtitle: Text(l10n.profileMyReportsSubtitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MyReportsScreen(),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: AppTheme.surfaceTint(context),
                    child: Icon(
                      Icons.person,
                      size: 54,
                      color: AppTheme.accentOnSurface(context),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                _buildSectionHeader(
                  context,
                  l10n.profilePersonalDetails,
                  Icons.person_outline,
                ),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: l10n.authEmailLabel,
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: AppTheme.accentOnSurface(context),
                    ),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return l10n.authEmailRequired;
                    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                        ? null
                        : l10n.authEmailInvalid;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l10n.authMobile,
                    prefixIcon: Icon(
                      Icons.phone_outlined,
                      color: AppTheme.accentOnSurface(context),
                    ),
                  ),
                  validator: (value) {
                    final mobile = (value ?? '').trim().replaceAll(
                      RegExp(r'[\s()-]'),
                      '',
                    );
                    return RegExp(r'^\+?[0-9]{10,15}$').hasMatch(mobile)
                        ? null
                        : l10n.authMobileInvalid;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.profileFarmerName,
                    prefixIcon: Icon(
                      Icons.person_outline,
                      color: AppTheme.accentOnSurface(context),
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
                    prefixIcon: Icon(
                      Icons.public_outlined,
                      color: AppTheme.accentOnSurface(context),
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
                    prefixIcon: Icon(
                      Icons.map_outlined,
                      color: AppTheme.accentOnSurface(context),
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
                    prefixIcon: Icon(
                      Icons.location_city_outlined,
                      color: AppTheme.accentOnSurface(context),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationController,
                  decoration: InputDecoration(
                    labelText: l10n.profileFarmLocation,
                    prefixIcon: Icon(
                      Icons.location_on_outlined,
                      color: AppTheme.accentOnSurface(context),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: _whatsappOptIn,
                  onChanged: (value) => setState(() => _whatsappOptIn = value),
                  secondary: Icon(
                    Icons.chat_outlined,
                    color: AppTheme.accentOnSurface(context),
                  ),
                  title: Text(l10n.profileWhatsappNotifications),
                  subtitle: Text(l10n.profileWhatsappNotificationsDescription),
                ),
                const Divider(height: 32),
                _buildSectionHeader(
                  context,
                  l10n.profileFarmDetails,
                  Icons.agriculture_outlined,
                ),
                TextFormField(
                  controller: _farmNameController,
                  decoration: InputDecoration(
                    labelText: l10n.profileFarmName,
                    prefixIcon: Icon(
                      Icons.home_work_outlined,
                      color: AppTheme.accentOnSurface(context),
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
                    prefixIcon: Icon(
                      Icons.landscape_outlined,
                      color: AppTheme.accentOnSurface(context),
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
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppTheme.accentOnSurface(context),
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
                    prefixIcon: Icon(
                      Icons.grass_outlined,
                      color: AppTheme.accentOnSurface(context),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _irrigationController,
                  decoration: InputDecoration(
                    labelText: l10n.profileIrrigation,
                    prefixIcon: Icon(
                      Icons.water_drop_outlined,
                      color: AppTheme.accentOnSurface(context),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _experienceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.profileExperience,
                    prefixIcon: Icon(
                      Icons.work_history_outlined,
                      color: AppTheme.accentOnSurface(context),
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
      ),
    );
  }
}
