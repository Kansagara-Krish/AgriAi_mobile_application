import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../providers/app_provider.dart';
import '../constants/theme.dart';
import '../components/diagnostic_tool_card.dart';
import '../components/agri_floating_bottom_bar.dart';
import '../components/agri_adaptive_header.dart';
import '../components/agri_app_drawer.dart';
import 'main_navigation_shell.dart';
import 'leaf_disease_screen.dart';
import 'soil_form_screen.dart';
import 'integrated_advisory_screen.dart';
import 'history_screen.dart';
import 'history_details_screen.dart';
import 'crop_library_screen.dart';
import 'chat_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with AutomaticKeepAliveClientMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      if (provider.history.isEmpty) {
        provider.fetchHistory();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final inShell = MainNavigationShell.maybeOf(context) != null;
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AppProvider>(context);
    final profile = provider.profile;
    final user = provider.currentUser;
    final farmerName =
        user?['full_name'] as String? ?? profile['name'] ?? l10n.commonFarmer;
    final location =
        user?['village_city'] as String? ??
        user?['state'] as String? ??
        profile['location'] ??
        'Gujarat, India';

    return Scaffold(
      key: _scaffoldKey,
      drawerEnableOpenDragGesture: !inShell,
      drawer: inShell ? null : const AgriAppDrawer(),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          AgriAdaptiveSliverHeader(
            title: l10n.dashboardTitle,
            onMenuPressed: () {
              if (inShell) {
                MainNavigationShell.of(context).openDrawer();
              } else {
                _scaffoldKey.currentState?.openDrawer();
              }
            },
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxWidth < 360;
                      return _buildWelcomeCard(
                        context,
                        l10n,
                        farmerName,
                        location,
                        isCompact,
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  _buildChatCard(context, l10n),
                  const SizedBox(height: 24),

                  // Diagnostic Tools Section
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.dashboardDiagnosticTools,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const LeafDiseaseScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          side: BorderSide(color: AppTheme.borderColor(context)),
                          foregroundColor: AppTheme.accentOnSurface(context),
                          shape: const StadiumBorder(),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.dashboardViewAll),
                            const SizedBox(width: 4),
                            const Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildDiagnosticCards(context, l10n),
                  const SizedBox(height: 24),

                  // Supported Cash & Fruit Crops
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.dashboardSupportedModels,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary(context),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CropLibraryScreen(),
                            ),
                          );
                        },
                        child: Text(
                          l10n.dashboardViewAll,
                          style: const TextStyle(
                            color: AppTheme.secondaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _cropChip(
                          l10n.cropGuava.split(' (').first,
                          'Psidium guajava',
                          Icons.eco,
                        ),
                        _cropChip(
                          l10n.cropPapaya.split(' (').first,
                          'Carica papaya',
                          Icons.spa,
                        ),
                        _cropChip(
                          l10n.cropBrinjal.split(' (').first,
                          'Solanum melongena',
                          Icons.grass,
                        ),
                        _cropChip(
                          l10n.cropCastor.split(' (').first,
                          'Ricinus communis',
                          Icons.energy_savings_leaf,
                        ),
                        _cropChip(
                          l10n.cropCumin.split(' (').first,
                          'Cuminum cyminum',
                          Icons.grain,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Recent Diagnoses List
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.dashboardRecentFieldDiagnoses,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary(context),
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          final shell = MainNavigationShell.maybeOf(context);
                          if (shell != null) {
                            shell.switchTab(3);
                          } else {
                            provider.markHistoryAsViewed();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const HistoryScreen(),
                              ),
                            );
                          }
                        },
                        child: Text(
                          l10n.dashboardArchives,
                          style: const TextStyle(
                            color: AppTheme.secondaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (provider.history.isEmpty)
                    Card(
                      color: AppTheme.surfaceTint(context),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Center(
                          child: Text(
                            l10n.dashboardEmptyHistory,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.accentOnSurface(context),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    ...provider.history.take(3).map((item) {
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
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.surfaceTint(context),
                            child: Icon(
                              recordIcon,
                              color: AppTheme.accentOnSurface(context),
                            ),
                          ),
                          title: Text(
                            '${localizedCrop(item.crop, l10n)} (${item.sampleId})',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            '${localizedDiagnosis(item.leafDisease ?? item.soilStatus ?? l10n.integratedAdvisory, l10n)} • ${l10n.historyRiskLabel(localizedRisk(item.overallRiskLevel ?? "Low", l10n))}',
                          ),
                          trailing: const Icon(Icons.chevron_right, size: 20),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    HistoryDetailsScreen(record: item),
                              ),
                            );
                          },
                        ),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: inShell
          ? null
          : const AgriFloatingBottomBar(currentIndex: 0),
    );
  }

  Widget _buildDiagnosticCards(BuildContext context, AppLocalizations l10n) {
    final cards = [
      DiagnosticToolCard(
        title: l10n.dashboardLeafTool,
        description: l10n.dashboardLeafToolDesc,
        cardType: DiagnosticCardType.leafVision,
        onTap: () {
          final shell = MainNavigationShell.maybeOf(context);
          if (shell != null) {
            shell.switchTab(1);
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LeafDiseaseScreen()),
            );
          }
        },
      ),
      DiagnosticToolCard(
        title: l10n.dashboardSoilTool,
        description: l10n.dashboardSoilToolDesc,
        cardType: DiagnosticCardType.soilAnalytics,
        onTap: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const SoilFormScreen()));
        },
      ),
      DiagnosticToolCard(
        title: l10n.dashboardAdvisoryTool,
        description: l10n.dashboardAdvisoryToolDesc,
        cardType: DiagnosticCardType.multimodalAdvisory,
        onTap: () {
          final shell = MainNavigationShell.maybeOf(context);
          if (shell != null) {
            shell.switchTab(2);
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const IntegratedAdvisoryScreen(),
              ),
            );
          }
        },
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 720) {
          final crossAxisCount = constraints.maxWidth >= 1050 ? 3 : 2;
          final cardWidth =
              (constraints.maxWidth - (crossAxisCount - 1) * 14) /
              crossAxisCount;
          return Wrap(
            spacing: 14,
            runSpacing: 14,
            children: cards
                .map((card) => SizedBox(width: cardWidth, child: card))
                .toList(),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            cards[0],
            const SizedBox(height: 14),
            cards[1],
            const SizedBox(height: 14),
            cards[2],
          ],
        );
      },
    );
  }

  Widget _buildChatCard(BuildContext context, AppLocalizations l10n) {
    final isDark = AppTheme.isDark(context);
    return Material(
      color: AppTheme.surfaceTint(context),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () {
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const ChatScreen()));
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderColor(context)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF284632)
                      : const Color(0xFFD6EBDD),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: AppTheme.accentOnSurface(context),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.chatTitle,
                      style: TextStyle(
                        color: AppTheme.textPrimary(context),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.chatSubtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppTheme.textSecondary(context),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_rounded,
                color: AppTheme.accentOnSurface(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(
    BuildContext context,
    AppLocalizations l10n,
    String farmerName,
    String location,
    bool isCompact,
  ) {
    final initial = farmerName.trim().isNotEmpty
        ? farmerName.trim().substring(0, 1).toUpperCase()
        : 'F';

    return Container(
      constraints: BoxConstraints(minHeight: isCompact ? 118 : 138),
      padding: EdgeInsets.fromLTRB(
        isCompact ? 16 : 20,
        isCompact ? 14 : 18,
        isCompact ? 16 : 20,
        isCompact ? 14 : 18,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF145B44), Color(0xFF0E4A3A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF145B44).withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: isCompact ? 68 : 82,
            height: isCompact ? 68 : 82,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: const TextStyle(
                color: Color(0xFF145B44),
                fontSize: 34,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(width: isCompact ? 12 : 18),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dashboardWelcomeFarmer(farmerName),
                  maxLines: isCompact ? 2 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isCompact ? 17 : 20,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: Color(0xFFFFC44D),
                      size: 18,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cropChip(String name, String scientific, IconData icon) {
    return Container(
      width: 130,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.accentOnSurface(context), size: 24),
          const SizedBox(height: 8),
          Text(
            name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            scientific,
            style: TextStyle(
              fontSize: 10,
              fontStyle: FontStyle.italic,
              color: AppTheme.textSecondary(context),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
