import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';
import '../services/api_service.dart';

Future<bool> confirmAndSendReportWhatsApp({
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

  final user = provider.currentUser ?? const <String, dynamic>{};
  final number = user['mobile_number']?.toString() ?? '';
  if (number.trim().isEmpty || user['whatsapp_opt_in'] != true) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.pdfWhatsAppSetupRequired),
        backgroundColor: AppTheme.alertRed,
      ),
    );
    return false;
  }
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.pdfEmailReport),
      content: Text(l10n.pdfWhatsAppConfirm(crop, sampleId, number)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.commonCancel),
        ),
        ElevatedButton.icon(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          icon: const Icon(Icons.send_outlined),
          label: Text(l10n.pdfEmailReport),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) {
    return false;
  }

  onSendingStarted?.call();

  try {
    await provider.apiService.sendMyReportOnWhatsApp(sampleId);
    if (!context.mounted) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.pdfEmailSent),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
    return true;
  } on WhatsAppReportException catch (error) {
    if (!context.mounted) return false;
    final message = switch (error.code) {
      'whatsapp_service_not_configured' => l10n.pdfEmailNotConfigured,
      'whatsapp_consent_required' => l10n.pdfWhatsAppConsentRequired,
      _ => l10n.pdfEmailFailed,
    };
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

class WhatsAppReportButton extends StatefulWidget {
  final String sampleId;
  final String crop;

  const WhatsAppReportButton({
    super.key,
    required this.sampleId,
    required this.crop,
  });

  @override
  State<WhatsAppReportButton> createState() => _WhatsAppReportButtonState();
}

class _WhatsAppReportButtonState extends State<WhatsAppReportButton> {
  bool _isSending = false;

  Future<void> _handlePressed() async {
    try {
      await confirmAndSendReportWhatsApp(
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

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(46),
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      onPressed: _isSending ? null : _handlePressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_isSending)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else
            const Icon(Icons.chat_outlined, size: 18),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              l10n.pdfEmailReport,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
