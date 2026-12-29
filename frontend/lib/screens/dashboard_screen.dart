import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../providers/app_provider.dart';
import '../models/farm_reminder.dart';
import '../constants/theme.dart';
import '../components/diagnostic_tool_card.dart';
import '../components/animated_page_content.dart';
import '../components/agri_floating_bottom_bar.dart';
import '../components/agri_adaptive_header.dart';
import '../components/agri_app_drawer.dart';
import '../components/dashboard_welcome_toast.dart';
import '../components/farm_planner_entry_card.dart';
import '../services/device_location_service.dart';
import '../services/farm_reminder_service.dart';
import 'main_navigation_shell.dart';
import 'leaf_disease_screen.dart';
import 'soil_form_screen.dart';
import 'integrated_advisory_screen.dart';
import 'history_screen.dart';
import 'history_details_screen.dart';
import 'crop_library_screen.dart';
import 'chat_screen.dart';
import 'farm_planner_screen.dart';
import 'weather_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with AutomaticKeepAliveClientMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  OverlayEntry? _welcomeToastEntry;
  Map<String, dynamic>? _weatherPreview;
  String? _weatherPreviewLanguage;
  String? _requestedWeatherPreviewLanguage;
  bool _weatherPreviewLoading = false;
  List<FarmReminder> _reminderPreview = const [];
  final FarmReminderService _reminderService = FarmReminderService.instance;
  final DeviceLocationService _deviceLocation = DeviceLocationService();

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
      _loadWeatherPreview();
      _loadReminderPreview();
      _showWelcomeToast();
    });
  }

  Future<void> _loadWeatherPreview({String? languageCode}) async {
    final apiService = context.read<AppProvider>().apiService;
    final language =
        languageCode ?? context.read<AppProvider>().currentLocale.languageCode;
    _requestedWeatherPreviewLanguage = language;
    try {
      const consentKey = 'agriai_approximate_location_weather_consent_v1';
      final preferences = await SharedPreferences.getInstance();
      if (!(preferences.getBool(consentKey) ?? false)) return;
      if (await _deviceLocation.permissionStatus() != 'granted' ||
          !await _deviceLocation.isLocationEnabled()) {
        return;
      }
      if (!mounted) return;
      setState(() {
        _weatherPreviewLoading = true;
        if (_weatherPreviewLanguage != language) _weatherPreview = null;
      });
      final location = await _deviceLocation.currentPosition();
      final planner = await apiService.getFarmPlanner(
        latitude: location.latitude,
        longitude: location.longitude,
        locationLabel: location.city,
        language: language,
      );
      if (mounted) {
        setState(() {
          _weatherPreview = planner;
          _weatherPreviewLanguage = language;
        });
      }
    } catch (_) {
      // Keep the dashboard calm and let the planner show recovery details.
    } finally {
      if (mounted) setState(() => _weatherPreviewLoading = false);
    }
  }

  Future<void> _openFarmPlanner() async {
    _dismissWelcomeToast();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const FarmPlannerScreen()));
    if (mounted) {
      await _loadWeatherPreview();
      await _loadReminderPreview();
    }
  }

  Future<void> _loadReminderPreview() async {
    try {
      final reminders = await _reminderService.loadReminders();
      if (!mounted) return;
      final upcoming = reminders.where((item) => !item.completed).toList()
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
      setState(() => _reminderPreview = upcoming.take(2).toList());
    } catch (_) {
      // Keep dashboard usable if local reminder data cannot be read.
    }
  }

  Future<void> _openWeather() async {
    _dismissWelcomeToast();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WeatherScreen(weatherData: _weatherPreview),
      ),
    );
    if (mounted) await _loadWeatherPreview();
  }

  void _showWelcomeToast() {
    if (!mounted || _welcomeToastEntry != null) return;

    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;
    final provider = context.read<AppProvider>();
    final profile = provider.profile;
    final user = provider.currentUser;
    final farmerName =
        user?['full_name'] as String? ?? profile['name'] ?? l10n.commonFarmer;
    final locationParts = <String>{
      user?['village_city']?.toString().trim() ?? '',
      user?['district']?.toString().trim() ?? '',
      user?['state']?.toString().trim() ?? '',
    }..removeWhere((part) => part.isEmpty);
    final location = locationParts.isNotEmpty
        ? locationParts.join(', ')
        : (profile['location'] ?? 'Gujarat, India').toString();

    _welcomeToastEntry = OverlayEntry(
      builder: (overlayContext) {
        final safeTop = MediaQuery.paddingOf(overlayContext).top;
        return Positioned(
          top: safeTop + 66,
          left: 16,
          right: 16,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: DashboardWelcomeToast(
                message: l10n.dashboardWelcomeFarmer(farmerName),
                location: location,
                onDismiss: _dismissWelcomeToast,
              ),
            ),
          ),
        );
      },
    );
    Overlay.of(context, rootOverlay: true).insert(_welcomeToastEntry!);
  }

  void _dismissWelcomeToast() {
    final entry = _welcomeToastEntry;
    if (entry == null) return;
    _welcomeToastEntry = null;
    entry.remove();
    entry.dispose();
  }

  @override
  void dispose() {
    _dismissWelcomeToast();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final inShell = MainNavigationShell.maybeOf(context) != null;
    final l10n = AppLocalizations.of(context)!;
    final provider = Provider.of<AppProvider>(context);
    final activeLanguage = provider.currentLocale.languageCode;
    if (provider.currentNavIndex != 0 && _welcomeToastEntry != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _dismissWelcomeToast(),
      );
    }
    if (_weatherPreview != null &&
        _weatherPreviewLanguage != activeLanguage &&
        _requestedWeatherPreviewLanguage != activeLanguage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _requestedWeatherPreviewLanguage != activeLanguage) {
          _loadWeatherPreview(languageCode: activeLanguage);
        }
      });
    }
    return Scaffold(
      key: _scaffoldKey,
      drawerEnableOpenDragGesture: !inShell,
      onDrawerChanged: (isOpen) {
        if (isOpen) _dismissWelcomeToast();
      },
      drawer: inShell ? null : const AgriAppDrawer(),
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.pixels > 4) _dismissWelcomeToast();
          return false;
        },
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            if (!inShell)
              AgriAdaptiveSliverHeader(
                onMenuPressed: () {
                  _dismissWelcomeToast();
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
                    AnimatedPageContent(
                      delay: const Duration(milliseconds: 40),
                      duration: const Duration(milliseconds: 320),
                      child: _buildWeatherPreviewCard(context, l10n),
                    ),
                    const SizedBox(height: 14),
                    AnimatedPageContent(
                      delay: const Duration(milliseconds: 90),
                      child: _buildChatCard(context, l10n),
                    ),
                    const SizedBox(height: 16),
                    AnimatedPageContent(
                      delay: const Duration(milliseconds: 130),
                      child: FarmPlannerEntryCard(onTap: _openFarmPlanner),
                    ),
                    if (_reminderPreview.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      AnimatedPageContent(
                        delay: const Duration(milliseconds: 160),
                        child: _buildReminderPreviewCard(context, l10n),
                      ),
                    ],
                    const SizedBox(height: 24),

                    // Diagnostic Tools Section
                    AnimatedPageContent(
                      delay: const Duration(milliseconds: 170),
                      child: Row(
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
                              _dismissWelcomeToast();
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const LeafDiseaseScreen(),
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              side: BorderSide(
                                color: AppTheme.borderColor(context),
                              ),
                              foregroundColor: AppTheme.accentOnSurface(
                                context,
                              ),
                              shape: const StadiumBorder(),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n.dashboardViewAll),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    AnimatedPageContent(
                      delay: const Duration(milliseconds: 230),
                      child: _buildDiagnosticCards(context, l10n),
                    ),
                    const SizedBox(height: 24),

                    // Supported Cash & Fruit Crops
                    AnimatedPageContent(
                      delay: const Duration(milliseconds: 420),
                      child: Row(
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
                              _dismissWelcomeToast();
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
                    ),
                    const SizedBox(height: 8),
                    AnimatedPageContent(
                      delay: const Duration(milliseconds: 480),
                      child: SingleChildScrollView(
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
                    ),
                    const SizedBox(height: 24),

                    // Recent Diagnoses List
                    AnimatedPageContent(
                      delay: const Duration(milliseconds: 560),
                      child: Row(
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
                              final shell = MainNavigationShell.maybeOf(
                                context,
                              );
                              if (shell != null) {
                                shell.switchTab(3);
                              } else {
                                provider.markHistoryAsViewed();
                                _dismissWelcomeToast();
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
                            (item.soilStatus != null &&
                                item.leafDisease == null);
                        final isLeafOnly =
                            item.diagnosisType == 'leaf' ||
                            (item.leafDisease != null &&
                                item.soilStatus == null);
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
                              _dismissWelcomeToast();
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
      ),
      bottomNavigationBar: inShell
          ? null
          : const AgriFloatingBottomBar(currentIndex: 0),
    );
  }

  Widget _buildWeatherPreviewCard(BuildContext context, AppLocalizations l10n) {
    final weather = _weatherPreview?['weather'] is Map
        ? Map<String, dynamic>.from(_weatherPreview!['weather'] as Map)
        : null;
    final available =
        _weatherPreview?['weather_status'] == 'available' && weather != null;
    final current = weather?['current'] is Map
        ? Map<String, dynamic>.from(weather!['current'] as Map)
        : const <String, dynamic>{};
    final alerts =
        (_weatherPreview?['weather_alerts'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
    final firstAlert = alerts.isEmpty ? null : alerts.first;
    final temperature = current['temperature_c'];
    final temperatureText = temperature is num
        ? '${temperature.toStringAsFixed(0)}°C'
        : '—°C';
    final location = weather?['location']?.toString().trim() ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: _openWeather,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.borderColor(context)),
            boxShadow: [
              BoxShadow(
                color: AppTheme.forestGreen.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: _weatherPreviewLoading
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.wb_cloudy_outlined,
                          color: AppTheme.accentOnSurface(context),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            l10n.farmPlannerWeatherTitle,
                            style: TextStyle(
                              color: AppTheme.textPrimary(context),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    const LinearProgressIndicator(minHeight: 3),
                  ],
                )
              : Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppTheme.forestGreen.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        available
                            ? _dashboardWeatherIcon(current['weather_code'])
                            : Icons.location_on_outlined,
                        color: AppTheme.accentOnSurface(context),
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            available
                                ? (location.isEmpty
                                      ? l10n.farmPlannerWeatherTitle
                                      : location)
                                : l10n.dashboardWeatherSetup,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppTheme.textPrimary(context),
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            available
                                ? (firstAlert?['title']?.toString() ??
                                      current['condition']?.toString() ??
                                      l10n.dashboardWeatherToday)
                                : l10n.dashboardWeatherSetupSubtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppTheme.textSecondary(context),
                              fontSize: 12,
                              height: 1.3,
                            ),
                          ),
                          if (available && firstAlert != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              firstAlert['message']?.toString() ?? '',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppTheme.soilGold,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (available)
                      Text(
                        temperatureText,
                        style: TextStyle(
                          color: AppTheme.textPrimary(context),
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    else
                      Icon(
                        Icons.chevron_right_rounded,
                        color: AppTheme.textSecondary(context),
                      ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildReminderPreviewCard(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final dateFormat = DateFormat(
      'd MMM · h:mm a',
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: _openFarmPlanner,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.borderColor(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.notifications_active_outlined,
                    color: AppTheme.accentOnSurface(context),
                    size: 20,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      l10n.farmReminderCalendarTitle,
                      style: TextStyle(
                        color: AppTheme.textPrimary(context),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: AppTheme.textSecondary(context),
                    size: 19,
                  ),
                ],
              ),
              const SizedBox(height: 9),
              ..._reminderPreview.map(
                (reminder) => Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Row(
                    children: [
                      const SizedBox(width: 29),
                      Expanded(
                        child: Text(
                          reminder.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.textPrimary(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        dateFormat.format(reminder.scheduledAt),
                        style: TextStyle(
                          color: AppTheme.textSecondary(context),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _dashboardWeatherIcon(dynamic value) {
    final code = value is num ? value.toInt() : int.tryParse('$value');
    if (code == null) return Icons.cloud_outlined;
    if (code >= 95) return Icons.thunderstorm_outlined;
    if (code >= 80) return Icons.cloudy_snowing;
    if (code >= 61) return Icons.umbrella_outlined;
    if (code >= 45) return Icons.foggy;
    if (code >= 3) return Icons.cloud_outlined;
    return Icons.wb_sunny_outlined;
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
            _dismissWelcomeToast();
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
          _dismissWelcomeToast();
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
            _dismissWelcomeToast();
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
                .asMap()
                .entries
                .map(
                  (entry) => SizedBox(
                    width: cardWidth,
                    child: AnimatedPageContent(
                      delay: Duration(milliseconds: entry.key * 85),
                      child: entry.value,
                    ),
                  ),
                )
                .toList(),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnimatedPageContent(child: cards[0]),
            const SizedBox(height: 14),
            AnimatedPageContent(
              delay: const Duration(milliseconds: 85),
              child: cards[1],
            ),
            const SizedBox(height: 14),
            AnimatedPageContent(
              delay: const Duration(milliseconds: 170),
              child: cards[2],
            ),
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
          _dismissWelcomeToast();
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
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.support_agent_rounded,
                      color: AppTheme.accentOnSurface(context),
                      size: 27,
                    ),
                    Positioned(
                      right: 1,
                      top: 2,
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 12,
                        color: AppTheme.soilGold,
                      ),
                    ),
                  ],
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
