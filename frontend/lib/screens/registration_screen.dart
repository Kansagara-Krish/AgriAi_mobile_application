import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/agri_header_back_button.dart';
import '../components/auth_visuals.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nameFocusNode = FocusNode();
  final _emailController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _mobileController = TextEditingController();
  final _mobileFocusNode = FocusNode();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordController = TextEditingController();
  final _confirmPasswordFocusNode = FocusNode();
  final _countryController = TextEditingController(text: 'India');
  final _countryFocusNode = FocusNode();
  final _stateController = TextEditingController(text: 'Gujarat');
  final _stateFocusNode = FocusNode();
  final _districtController = TextEditingController();
  final _districtFocusNode = FocusNode();
  final _villageController = TextEditingController();
  final _villageFocusNode = FocusNode();
  bool _passwordVisible = false;
  bool _whatsappOptIn = false;
  String? _errorCode;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    _emailController.dispose();
    _emailFocusNode.dispose();
    _mobileController.dispose();
    _mobileFocusNode.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordController.dispose();
    _confirmPasswordFocusNode.dispose();
    _countryController.dispose();
    _countryFocusNode.dispose();
    _stateController.dispose();
    _stateFocusNode.dispose();
    _districtController.dispose();
    _districtFocusNode.dispose();
    _villageController.dispose();
    _villageFocusNode.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _errorCode = null;
      _errorMessage = null;
    });
    final provider = context.read<AppProvider>();
    final l10n = AppLocalizations.of(context)!;
    try {
      final registration = await provider.register({
        'full_name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'mobile_number': _mobileController.text.trim(),
        'whatsapp_opt_in': _whatsappOptIn.toString(),
        'password': _passwordController.text,
        'country': _countryController.text.trim(),
        'state': _stateController.text.trim(),
        'district': _districtController.text.trim(),
        'village_city': _villageController.text.trim(),
        'preferred_language': provider.currentLocale.languageCode,
      });
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
      final confirmationSent =
          registration['whatsapp_confirmation_sent'] == true;
      final successMessage = confirmationSent
          ? l10n.authRegistrationSuccessWhatsapp
          : _whatsappOptIn
          ? l10n.authRegistrationSuccessWhatsAppPending
          : l10n.authRegistrationSuccess;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorCode = error.code;
        _errorMessage = error.message;
      });
    }
  }

  String _localizedError(AppLocalizations l10n) {
    switch (_errorCode) {
      case 'account_exists':
        return l10n.authAccountExists;
      case 'mobile_number_exists':
        return l10n.authMobileExists;
      case 'invalid_mobile':
        return l10n.authMobileInvalid;
      case 'weak_password':
        return l10n.authPasswordWeak;
      case 'invalid_email':
        return l10n.authEmailInvalid;
      case 'invalid_name':
        return l10n.authNameRequired;
      case 'validation_error':
        return _errorMessage ?? l10n.authSomethingWrong;
      case 'network':
        return l10n.authNetworkError;
      case 'insecure_connection':
        return l10n.authSecureConnectionRequired;
      case 'server':
      case 'invalid_response':
      case 'authentication_not_configured':
      case 'request_failed':
        return l10n.authSomethingWrong;
      default:
        return _errorMessage ?? l10n.authSomethingWrong;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLoading = context.watch<AppProvider>().isAuthenticating;

    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.authRegisterTitle),
        actions: [
          IconButton(
            tooltip: l10n.settingsScreenTitle,
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
              children: [
                const Center(child: AuthLogoGlow(size: 76)),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameController,
                  focusNode: _nameFocusNode,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  decoration: InputDecoration(
                    labelText: l10n.authFullName,
                    prefixIcon: AuthAnimatedFieldIcon(
                      icon: Icons.person_outline,
                      focusNode: _nameFocusNode,
                    ),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.authNameRequired
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _emailController,
                  focusNode: _emailFocusNode,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  decoration: InputDecoration(
                    labelText: l10n.authEmailLabel,
                    prefixIcon: AuthAnimatedFieldIcon(
                      icon: Icons.email_outlined,
                      focusNode: _emailFocusNode,
                    ),
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (email.isEmpty) return l10n.authEmailRequired;
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(email)) {
                      return l10n.authEmailInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _mobileController,
                  focusNode: _mobileFocusNode,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  decoration: InputDecoration(
                    labelText: l10n.authMobile,
                    prefixIcon: AuthAnimatedFieldIcon(
                      icon: Icons.phone_outlined,
                      focusNode: _mobileFocusNode,
                    ),
                  ),
                  validator: (value) {
                    final cleaned = (value ?? '').trim().replaceAll(
                      RegExp(r'[\s()-]'),
                      '',
                    );
                    if (!RegExp(r'^\+?[0-9]{10,15}$').hasMatch(cleaned)) {
                      return l10n.authMobileInvalid;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _whatsappOptIn,
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (value) =>
                      setState(() => _whatsappOptIn = value ?? false),
                  title: Text(
                    l10n.authWhatsappOptIn,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _passwordController,
                  focusNode: _passwordFocusNode,
                  obscureText: !_passwordVisible,
                  autofillHints: const [AutofillHints.newPassword],
                  decoration: InputDecoration(
                    labelText: l10n.authPasswordLabel,
                    prefixIcon: AuthAnimatedFieldIcon(
                      icon: Icons.lock_outline,
                      focusNode: _passwordFocusNode,
                    ),
                    suffixIcon: IconButton(
                      tooltip: _passwordVisible
                          ? l10n.authHidePassword
                          : l10n.authShowPassword,
                      onPressed: () =>
                          setState(() => _passwordVisible = !_passwordVisible),
                      icon: Icon(
                        _passwordVisible
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.authPasswordRequired;
                    }
                    if (!RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}$')
                        .hasMatch(value)) {
                      return l10n.authPasswordWeak;
                    }
                    return null;
                  },
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 12, top: 6),
                  child: Text(
                    l10n.authPasswordRequirements,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppTheme.textSecondary(context)),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirmPasswordController,
                  focusNode: _confirmPasswordFocusNode,
                  obscureText: !_passwordVisible,
                  decoration: InputDecoration(
                    labelText: l10n.authConfirmPassword,
                    prefixIcon: AuthAnimatedFieldIcon(
                      icon: Icons.lock_reset_outlined,
                      focusNode: _confirmPasswordFocusNode,
                    ),
                  ),
                  validator: (value) => value != _passwordController.text
                      ? l10n.authPasswordsMismatch
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _countryController,
                  focusNode: _countryFocusNode,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.authCountry,
                    prefixIcon: AuthAnimatedFieldIcon(
                      icon: Icons.public_outlined,
                      focusNode: _countryFocusNode,
                    ),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.authCountryRequired
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _stateController,
                  focusNode: _stateFocusNode,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.authState,
                    prefixIcon: AuthAnimatedFieldIcon(
                      icon: Icons.map_outlined,
                      focusNode: _stateFocusNode,
                    ),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.authStateRequired
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _districtController,
                  focusNode: _districtFocusNode,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.authDistrict,
                    prefixIcon: AuthAnimatedFieldIcon(
                      icon: Icons.location_city_outlined,
                      focusNode: _districtFocusNode,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _villageController,
                  focusNode: _villageFocusNode,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.authVillageCity,
                    prefixIcon: AuthAnimatedFieldIcon(
                      icon: Icons.home_outlined,
                      focusNode: _villageFocusNode,
                    ),
                  ),
                ),
                if (_errorCode != null) ...[
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _localizedError(l10n),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppTheme.alertRed),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _register,
                    child: isLoading
                        ? SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Theme.of(context).colorScheme.onPrimary,
                              semanticsLabel: l10n.authRegistering,
                            ),
                          )
                        : Text(l10n.authCreateAccount),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(l10n.authAlreadyAccount),
                    TextButton(
                      onPressed: isLoading
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(l10n.authLogin),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
