import 'package:flutter/material.dart';

import '../components/agri_header_back_button.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../components/animated_page_content.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.helpTitle),
      ),
      body: AnimatedPageContent(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildCard(
              title: l10n.helpMultimodalEngine,
              icon: Icons.psychology,
              color: AppTheme.primaryGreen,
              child: Text(
                l10n.helpEngineDescription,
                style: TextStyle(fontSize: 14, height: 1.4),
              ),
            ),
            const SizedBox(height: 12),
            _buildCard(
              title: l10n.helpLeafPhoto,
              icon: Icons.camera_alt,
              color: AppTheme.secondaryGreen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ${l10n.helpLeafTip1}',
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• ${l10n.helpLeafTip2}',
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• ${l10n.helpLeafTip3}',
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCard(
              title: l10n.helpSoilSampling,
              icon: Icons.terrain,
              color: Colors.teal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ${l10n.helpSoilTip1}',
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• ${l10n.helpSoilTip2}',
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• ${l10n.helpSoilTip3}',
                    style: const TextStyle(fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildCard(
              title: l10n.helpSalinityHazard,
              icon: Icons.warning_amber_rounded,
              color: AppTheme.accentSalinity,
              child: Text(
                l10n.helpSalinityDescription,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppTheme.textPrimary(context),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildCard(
              title: l10n.helpSupportedCrops,
              icon: Icons.agriculture,
              color: AppTheme.primaryDarkGreen,
              child: Text(
                '${l10n.cropGuava.split(' (').first}, ${l10n.cropPapaya.split(' (').first}, ${l10n.cropBrinjal.split(' (').first}, ${l10n.cropCastor.split(' (').first}, ${l10n.cropCumin.split(' (').first}.',
                style: TextStyle(fontSize: 13, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.12),
                  radius: 18,
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
