import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../components/agri_header_back_button.dart';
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
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String? _message;
  bool _messageIsError = false;
  bool _isLoading = false;
  bool _codeRequested = false;
  bool _codeVerified = false;
  bool _passwordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _requestReset() async {
    if (!_codeRequested && !_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _message = null;
      _messageIsError = false;
    });
    final l10n = AppLocalizations.of(context)!;
    try {
      await context.read<AppProvider>().authService.requestPasswordReset(
        _emailController.text,
      );
      if (mounted) {
        setState(() {
          _codeRequested = true;
          _codeVerified = false;
          _message = l10n.authResetCodeSent;
          _messageIsError = false;
        });
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _messageIsError = true;
        _message = error.code == 'email_not_configured'
            ? l10n.authResetNotConfigured
            : error.code == 'email_delivery_failed'
            ? l10n.authEmailUnavailable
            : error.code == 'network'
            ? l10n.authNetworkError
            : error.code == 'insecure_connection'
            ? l10n.authSecureConnectionRequired
            : l10n.authSomethingWrong;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyCode() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _message = null;
      _messageIsError = false;
    });
    final l10n = AppLocalizations.of(context)!;
    try {
      await context.read<AppProvider>().authService.verifyResetCode(
        email: _emailController.text,
        code: _codeController.text,
      );
      if (mounted) {
        setState(() {
          _codeVerified = true;
          _message = null;
          _messageIsError = false;
        });
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _messageIsError = true;
        _message = error.code == 'reset_invalid_code'
            ? l10n.authResetInvalidCode
            : error.code == 'network'
            ? l10n.authNetworkError
            : error.code == 'insecure_connection'
            ? l10n.authSecureConnectionRequired
            : l10n.authSomethingWrong;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _message = null;
      _messageIsError = false;
    });
    final l10n = AppLocalizations.of(context)!;
    try {
      await context.read<AppProvider>().authService.resetPassword(
        email: _emailController.text,
        code: _codeController.text,
        newPassword: _passwordController.text,
      );
      if (mounted) {
        setState(() {
          _message = l10n.authResetSuccess;
          _messageIsError = false;
        });
      }
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _messageIsError = true;
        _message = error.code == 'reset_invalid_code'
            ? l10n.authResetInvalidCode
            : error.code == 'network'
            ? l10n.authNetworkError
            : error.code == 'insecure_connection'
            ? l10n.authSecureConnectionRequired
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
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.authForgotTitle),
      ),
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
                    _codeRequested
                        ? l10n.authResetCodeDescription
                        : l10n.authForgotDescription,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    readOnly: _codeRequested,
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
                  if (_codeRequested) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      readOnly: _codeVerified,
                      autofillHints: const [AutofillHints.oneTimeCode],
                      decoration: InputDecoration(
                        labelText: l10n.authResetCodeLabel,
                        prefixIcon: Icon(
                          _codeVerified
                              ? Icons.verified_outlined
                              : Icons.password_outlined,
                        ),
                      ),
                      validator: (value) {
                        if (!RegExp(r'^[0-9]{8}$')
                            .hasMatch(value?.trim() ?? '')) {
                          return l10n.authResetInvalidCode;
                        }
                        return null;
                      },
                    ),
                    if (_codeVerified) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: !_passwordVisible,
                        autofillHints: const [AutofillHints.newPassword],
                        decoration: InputDecoration(
                          labelText: l10n.authPasswordLabel,
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _passwordVisible
                                ? l10n.authHidePassword
                                : l10n.authShowPassword,
                            onPressed: () => setState(
                              () => _passwordVisible = !_passwordVisible,
                            ),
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
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: !_passwordVisible,
                        decoration: InputDecoration(
                          labelText: l10n.authConfirmPassword,
                          prefixIcon: const Icon(Icons.lock_reset_outlined),
                        ),
                        validator: (value) => value != _passwordController.text
                            ? l10n.authPasswordsMismatch
                            : null,
                      ),
                    ],
                  ],
                  if (_message != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _message!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _messageIsError
                              ? AppTheme.alertRed
                              : AppTheme.accentOnSurface(context),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  if (_codeRequested && !_codeVerified)
                    TextButton(
                      onPressed: _isLoading ? null : _requestReset,
                      child: Text(l10n.authResetResend),
                    ),
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : _codeVerified
                        ? _resetPassword
                        : _codeRequested
                        ? _verifyCode
                        : _requestReset,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : Text(
                            _codeVerified
                                ? l10n.authResetConfirm
                                : _codeRequested
                                ? 'Verify Code'
                                : l10n.authResetSubmit,
                          ),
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
