import 'package:flutter/material.dart';

import 'animated_page_content.dart';
import '../constants/theme.dart';
import 'whatsapp_report_button.dart';
import '../l10n/app_localizations.dart';

class DiagnosticResultActionBar extends StatelessWidget {
  const DiagnosticResultActionBar({
    super.key,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimaryPressed,
    this.sampleId,
    this.crop,
    this.onOpenReport,
  });

  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrimaryPressed;
  final String? sampleId;
  final String? crop;
  final VoidCallback? onOpenReport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasReport = sampleId != null && sampleId!.trim().isNotEmpty;

    return AnimatedPageContent(
      duration: const Duration(milliseconds: 260),
      child: Material(
        color: AppTheme.surfaceCard(context),
        elevation: 10,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: onPrimaryPressed,
                    icon: Icon(primaryIcon),
                    label: Text(primaryLabel),
                  ),
                ),
                if (hasReport) ...[
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton.icon(
                            onPressed: onOpenReport,
                            icon: const Icon(
                              Icons.picture_as_pdf_outlined,
                              size: 19,
                            ),
                            label: Text(
                              l10n.resultOpenPdf,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: WhatsAppReportButton(
                            sampleId: sampleId!,
                            crop: crop ?? '',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 14,
                        color: AppTheme.accentOnSurface(context),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        l10n.resultSavedToHistory,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
