import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/auth_language_picker.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../services/auth_service.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _message;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _requestReset() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _message = null;
    });
    final l10n = AppLocalizations.of(context)!;
    try {
      await context.read<AppProvider>().authService.requestPasswordReset(
        _emailController.text,
      );
      if (mounted) setState(() => _message = l10n.authResetNotConfigured);
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _message = error.code == 'reset_not_configured'
            ? l10n.authResetNotConfigured
            : error.code == 'network'
            ? l10n.authNetworkError
            : error.code == 'reset_not_configured'
            ? l10n.authResetNotConfigured
            : l10n.authSomethingWrong;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppTheme.neutralLight,
      appBar: AppBar(title: Text(l10n.authForgotTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthLanguagePicker(),
                  const SizedBox(height: 24),
                  Text(
                    l10n.authForgotDescription,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: InputDecoration(
                      labelText: l10n.authEmailLabel,
                      prefixIcon: const Icon(Icons.email_outlined),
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
                  if (_message != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _message!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppTheme.alertRed),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _requestReset,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : Text(l10n.authResetSubmit),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
