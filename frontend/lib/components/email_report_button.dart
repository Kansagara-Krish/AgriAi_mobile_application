import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../services/api_service.dart';

Future<bool> confirmAndSendReportEmail({
  required BuildContext context,
  required String sampleId,
  required String crop,
  VoidCallback? onSendingStarted,
}) async {
  final provider = context.read<AppProvider>();
  final l10n = AppLocalizations.of(context)!;

  if (!provider.isAuthenticated) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.profileReportsLoginRequired),
        backgroundColor: AppTheme.alertRed,
      ),
    );
    return false;
  }

  final email = provider.currentUser?['email']?.toString() ?? 'your registered email';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.pdfEmailReport),
      content: Text(
        'Send the diagnostic PDF report for $crop (Sample $sampleId) to $email?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.commonCancel),
        ),
        ElevatedButton.icon(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          icon: const Icon(Icons.send_outlined),
          label: const Text('Send Email'),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) {
    return false;
  }

  onSendingStarted?.call();

  try {
    await provider.apiService.emailMyReport(sampleId);
    if (!context.mounted) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.pdfEmailSent),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
    return true;
  } on ReportEmailException catch (error) {
    if (!context.mounted) return false;
    final message = error.code == 'email_service_not_configured'
        ? l10n.pdfEmailNotConfigured
        : l10n.pdfEmailFailed;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppTheme.alertRed),
    );
    return false;
  } on StateError {
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.authSecureConnectionRequired),
        backgroundColor: AppTheme.alertRed,
      ),
    );
    return false;
  } catch (_) {
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.pdfEmailFailed),
        backgroundColor: AppTheme.alertRed,
      ),
    );
    return false;
  }
}

class EmailReportButton extends StatefulWidget {
  final String sampleId;
  final String crop;

  const EmailReportButton({
    super.key,
    required this.sampleId,
    required this.crop,
  });

  @override
  State<EmailReportButton> createState() => _EmailReportButtonState();
}

class _EmailReportButtonState extends State<EmailReportButton> {
  bool _isSending = false;

  Future<void> _handlePressed() async {
    try {
      await confirmAndSendReportEmail(
        context: context,
        sampleId: widget.sampleId,
        crop: widget.crop,
        onSendingStarted: () {
          if (mounted) {
            setState(() => _isSending = true);
          }
        },
      );
    } finally {
      if (mounted && _isSending) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isAuthenticated = context.watch<AppProvider>().isAuthenticated;
    if (!isAuthenticated) {
      return const SizedBox.shrink();
    }

    return OutlinedButton.icon(
      onPressed: _isSending ? null : _handlePressed,
      icon: _isSending
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.email_outlined),
      label: Text(l10n.pdfEmailReport),
    );
  }
}
