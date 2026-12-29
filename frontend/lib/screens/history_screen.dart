import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../components/crop_selector_dropdown.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../components/agri_floating_bottom_bar.dart';
import '../components/agri_adaptive_header.dart';
import '../components/agri_app_drawer.dart';
import '../components/agri_confirm_dialog.dart';
import '../components/animated_page_content.dart';
import 'history_details_screen.dart';
import 'main_navigation_shell.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with AutomaticKeepAliveClientMixin {
  String _selectedCrop = 'All';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<AppProvider>(context, listen: false);
      await provider.fetchHistory(
        crop: _selectedCrop == 'All' ? null : _selectedCrop,
      );
      if (mounted) {
        await provider.markHistoryAsViewed();
      }
    });
  }

  void _onCropFilterChanged(String? crop) {
    if (crop != null) {
      setState(() => _selectedCrop = crop);
      final provider = Provider.of<AppProvider>(context, listen: false);
      provider.fetchHistory(crop: crop == 'All' ? null : crop).then((_) {
        if (mounted) {
          provider.markHistoryAsViewed();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final inShell = MainNavigationShell.maybeOf(context) != null;
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AppProvider>(context);
    final history = provider.history;
    final isLoading = provider.isLoadingHistory;

    return Scaffold(
      drawerEnableOpenDragGesture: !inShell,
      drawer: inShell ? null : const AgriAppDrawer(),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          if (!inShell)
            AgriAdaptiveSliverHeader(
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  tooltip: l10n.historyRefreshRecords,
                  onPressed: () => provider.fetchHistory(
                    crop: _selectedCrop == 'All' ? null : _selectedCrop,
                  ),
                ),
              ],
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Text(
                    l10n.historyFilterCropLabel,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CropSelectorDropdown(
                      selectedCrop: _selectedCrop,
                      includeAllOption: true,
                      onChanged: _onCropFilterChanged,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (history.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.historyEmptyTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.historyEmptyDescription,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, idx) {
                  final item = history[idx];
                  Color riskColor = AppTheme.accentLeaf;
                  if (item.overallRiskLevel?.toLowerCase() == 'moderate') {
                    riskColor = Colors.orange;
                  }
                  if (item.overallRiskLevel?.toLowerCase() == 'high') {
                    riskColor = AppTheme.alertRed;
                  }
                  if (item.overallRiskLevel?.toLowerCase() == 'severe') {
                    riskColor = Colors.purple;
                  }

                  final dateStr = item.timestamp.contains('T')
                      ? item.timestamp.split('T').first
                      : item.timestamp;

                  final isSoilOnly =
                      item.diagnosisType == 'soil' ||
                      (item.soilStatus != null && item.leafDisease == null);
                  final isLeafOnly =
                      item.diagnosisType == 'leaf' ||
                      (item.leafDisease != null && item.soilStatus == null);
                  final recordIcon = isSoilOnly
                      ? Icons.terrain_outlined
                      : isLeafOnly
                      ? Icons.eco_outlined
                      : Icons.hub_outlined;

                  return AnimatedPageContent(
                    delay: Duration(milliseconds: idx.clamp(0, 6).toInt() * 55),
                    duration: Duration(
                      milliseconds: (280 + (idx.clamp(0, 6) * 45)),
                    ),
                    child: Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: riskColor.withValues(alpha: 0.15),
                          child: Icon(recordIcon, color: riskColor),
                        ),
                        title: Text(
                          item.customName != null &&
                                  item.customName!.trim().isNotEmpty
                              ? item.customName!.trim()
                              : localizedCrop(item.crop, l10n),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        subtitle: Text(
                          '${item.customName != null && item.customName!.trim().isNotEmpty ? '${localizedCrop(item.crop, l10n)} • ' : ''}${localizedDiagnosis(item.leafDisease ?? item.soilStatus ?? l10n.integratedAdvisory, l10n)}\n${l10n.historyDateLabel(dateStr)}  •  ${l10n.historyRiskLabel(localizedRisk(item.overallRiskLevel ?? "Low", l10n))}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l10n.historyRenameTooltip,
                              icon: Icon(
                                Icons.edit_outlined,
                                color: AppTheme.accentOnSurface(context),
                                size: 20,
                              ),
                              onPressed: () async {
                                final newName = await showDialog<String>(
                                  context: context,
                                  builder: (_) => _HistoryRenameDialog(
                                    initialValue: item.customName ?? '',
                                    title: l10n.historyRenameTitle,
                                    hint: l10n.historyRenameHint,
                                    cancelLabel: l10n.commonCancel,
                                    saveLabel: l10n.commonSave,
                                  ),
                                );
                                if (newName != null && mounted) {
                                  await provider.renameRecord(
                                    item.sampleId,
                                    newName,
                                  );
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.grey,
                                size: 20,
                              ),
                              onPressed: () async {
                                final confirm = await AgriConfirmDialog.show(
                                  context,
                                  title: l10n.historyDeleteTitle,
                                  message: l10n.historyDeleteMessage(
                                    item.sampleId,
                                  ),
                                  confirmLabel: l10n.commonDelete,
                                  cancelLabel: l10n.commonCancel,
                                  icon: Icons.delete_outline_rounded,
                                  isDestructive: true,
                                );
                                if (confirm) {
                                  provider.deleteRecord(item.id);
                                }
                              },
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  HistoryDetailsScreen(record: item),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                }, childCount: history.length),
              ),
            ),
        ],
      ),
      bottomNavigationBar: inShell
          ? null
          : const AgriFloatingBottomBar(currentIndex: 3),
    );
  }
}

class _HistoryRenameDialog extends StatefulWidget {
  const _HistoryRenameDialog({
    required this.initialValue,
    required this.title,
    required this.hint,
    required this.cancelLabel,
    required this.saveLabel,
  });

  final String initialValue;
  final String title;
  final String hint;
  final String cancelLabel;
  final String saveLabel;

  @override
  State<_HistoryRenameDialog> createState() => _HistoryRenameDialogState();
}

class _HistoryRenameDialogState extends State<_HistoryRenameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: TextField(
      controller: _controller,
      autofocus: true,
      maxLength: 120,
      decoration: InputDecoration(
        hintText: widget.hint,
        border: const OutlineInputBorder(),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(widget.cancelLabel),
      ),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
        child: Text(widget.saveLabel),
      ),
    ],
  );
}
