import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../components/animated_page_content.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../models/diagnostic_models.dart';
import '../providers/app_provider.dart';
import 'history_details_screen.dart';

class FarmPlannerScreen extends StatefulWidget {
  const FarmPlannerScreen({super.key});

  @override
  State<FarmPlannerScreen> createState() => _FarmPlannerScreenState();
}

class _FarmPlannerScreenState extends State<FarmPlannerScreen> {
  Map<String, dynamic>? _planner;
  String? _selectedCrop;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPlanner());
  }

  Future<void> _loadPlanner({String? crop}) async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await context.read<AppProvider>().apiService.getFarmPlanner(
        crop: crop ?? _selectedCrop,
      );
      if (!mounted) return;
      setState(() {
        _planner = result;
        _selectedCrop = result['selected_crop']?.toString();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = AppLocalizations.of(context)!.farmPlannerLoadError);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final planner = _planner;
    final crops = (planner?['crops'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    final calendar = planner?['calendar'] is Map
        ? Map<String, dynamic>.from(planner!['calendar'] as Map)
        : null;
    final pests = planner?['pest_guidance'] is Map
        ? Map<String, dynamic>.from(planner!['pest_guidance'] as Map)
        : null;
    final weather = planner?['weather'] is Map
        ? Map<String, dynamic>.from(planner!['weather'] as Map)
        : null;
    final weatherAlerts = (planner?['weather_alerts'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    final weatherStatus = planner?['weather_status']?.toString() ?? 'no_location';
    final weatherMessage = planner?['weather_message']?.toString();
    final location = planner?['location']?.toString().trim() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.farmPlannerTitle),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: l10n.farmPlannerRetry,
            onPressed: _isLoading ? null : () => _loadPlanner(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        color: AppTheme.accentOnSurface(context),
        onRefresh: () => _loadPlanner(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedPageContent(
                      child: _buildHero(context, l10n, location),
                    ),
                    const SizedBox(height: 16),
                    if (_isLoading && planner == null)
                      _buildLoading(context, l10n)
                    else if (_error != null && planner == null)
                      _buildError(context, l10n)
                    else ...[
                      AnimatedPageContent(
                        delay: const Duration(milliseconds: 80),
                        child: _buildWeatherCard(
                          context,
                          l10n,
                          status: weatherStatus,
                          weather: weather,
                          alerts: weatherAlerts,
                          message: weatherMessage,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (crops.isEmpty)
                        _buildNoCrops(context, l10n)
                      else ...[
                        AnimatedPageContent(
                          delay: const Duration(milliseconds: 150),
                          child: _buildCropPicker(context, l10n, crops),
                        ),
                        if (calendar != null) ...[
                          const SizedBox(height: 16),
                          AnimatedPageContent(
                            delay: const Duration(milliseconds: 220),
                            child: _buildCalendarCard(context, l10n, calendar),
                          ),
                        ],
                        if (pests != null) ...[
                          const SizedBox(height: 16),
                          AnimatedPageContent(
                            delay: const Duration(milliseconds: 300),
                            child: _buildPestCard(context, l10n, pests),
                          ),
                        ],
                        _buildRecentDiagnosis(context, l10n),
                      ],
                    ],
                    if (_isLoading && planner != null) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(minHeight: 2),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, AppLocalizations l10n, String location) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.deepGreen, AppTheme.forestGreen, AppTheme.tealAccent],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.forestGreen.withValues(alpha: 0.20),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
            child: const Icon(Icons.agriculture_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.farmPlannerSubtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
                if (location.isNotEmpty) ...[
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: Colors.white),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherCard(
    BuildContext context,
    AppLocalizations l10n, {
    required String status,
    required Map<String, dynamic>? weather,
    required List<Map<String, dynamic>> alerts,
    required String? message,
  }) {
    final available = status == 'available' && weather != null;
    final current = weather?['current'] is Map
        ? Map<String, dynamic>.from(weather!['current'] as Map)
        : const <String, dynamic>{};
    final days = (weather?['daily'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    final displayMessage = switch (status) {
      'no_location' => l10n.farmPlannerWeatherNoLocation,
      'location_not_found' => l10n.farmPlannerWeatherNotFound,
      _ => message ?? l10n.farmPlannerWeatherUnavailableBody,
    };

    return _surfaceCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(context, Icons.wb_sunny_outlined, AppTheme.soilGold),
              const SizedBox(width: 11),
              Expanded(child: Text(l10n.farmPlannerWeatherTitle, style: _sectionTitle(context))),
              if (_isLoading)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentOnSurface(context)),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (!available) ...[
            Text(
              l10n.farmPlannerWeatherUnavailableTitle,
              style: TextStyle(color: AppTheme.textPrimary(context), fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 5),
            Text(displayMessage, style: TextStyle(color: AppTheme.textSecondary(context), height: 1.4, fontSize: 13)),
          ] else ...[
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: AppTheme.soilGold),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    weather['location']?.toString() ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppTheme.textPrimary(context), fontWeight: FontWeight.w700),
                  ),
                ),
                if (weather['updated_at'] != null)
                  Text(
                    '${l10n.farmPlannerWeatherUpdated} ${_formatWeatherTimestamp(weather['updated_at'].toString(), Localizations.localeOf(context).toLanguageTag())}',
                    style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 10),
                  ),
              ],
            ),
            if (weather['is_stale'] == true) ...[
              const SizedBox(height: 8),
              _noticeLine(
                context,
                Icons.schedule_rounded,
                weather['stale_notice']?.toString() ?? l10n.farmPlannerWeatherUnavailableBody,
              ),
            ],
            const SizedBox(height: 13),
            Row(
              children: [
                Icon(_weatherIcon(current['weather_code']), color: AppTheme.soilGold, size: 32),
                const SizedBox(width: 10),
                Text(
                  '${_weatherNumber(current['temperature_c'])}°C',
                  style: TextStyle(color: AppTheme.textPrimary(context), fontSize: 30, fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(current['condition']?.toString() ?? '', style: TextStyle(color: AppTheme.textPrimary(context), fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text(
                        '${l10n.farmPlannerWeatherHumidity} ${_weatherNumber(current['relative_humidity_pct'])}%  ·  ${l10n.farmPlannerWeatherWind} ${_weatherNumber(current['wind_speed_kmh'])} km/h',
                        style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (days.isNotEmpty) ...[
              const SizedBox(height: 17),
              Text(l10n.farmPlannerWeatherOutlook, style: TextStyle(color: AppTheme.textPrimary(context), fontWeight: FontWeight.w800)),
              const SizedBox(height: 9),
              SizedBox(
                height: 124,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: days.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 9),
                  itemBuilder: (context, index) => _weatherDayCard(context, l10n, days[index]),
                ),
              ),
            ],
            for (final alert in alerts) ...[
              const SizedBox(height: 11),
              _weatherAlertCard(context, alert),
            ],
            const SizedBox(height: 12),
            _noticeLine(context, Icons.info_outline_rounded, weather['caveat']?.toString() ?? l10n.farmPlannerSeasonNote),
          ],
          if (status != 'no_location') ...[
            const SizedBox(height: 8),
            _noticeLine(context, Icons.privacy_tip_outlined, l10n.farmPlannerWeatherPrivacyNotice),
          ],
          if (available) ...[
            const SizedBox(height: 12),
            Tooltip(
              message: l10n.farmPlannerCopySource,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () async {
                  await Clipboard.setData(
                    const ClipboardData(
                      text: 'Weather data: https://open-meteo.com/\nLicense: https://creativecommons.org/licenses/by/4.0/',
                    ),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.farmPlannerSourceCopied)));
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(Icons.link_rounded, size: 15, color: AppTheme.accentOnSurface(context)),
                      const SizedBox(width: 7),
                      Expanded(child: Text(l10n.farmPlannerWeatherSource, style: TextStyle(color: AppTheme.accentOnSurface(context), fontSize: 11, fontWeight: FontWeight.w700))),
                      Icon(Icons.copy_rounded, size: 14, color: AppTheme.textSecondary(context)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _weatherDayCard(BuildContext context, AppLocalizations l10n, Map<String, dynamic> day) {
    final parsedDate = DateTime.tryParse(day['date']?.toString() ?? '');
    final dateLabel = parsedDate == null
        ? (day['date']?.toString() ?? '')
        : DateFormat('EEE, d MMM', Localizations.localeOf(context).toLanguageTag()).format(parsedDate);
    return Container(
      width: 112,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated(context),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(dateLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 10, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(_weatherIcon(day['weather_code']), size: 19, color: AppTheme.soilGold),
              const SizedBox(width: 5),
              Expanded(child: Text(day['condition']?.toString() ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppTheme.textPrimary(context), fontSize: 10, fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 5),
          Text('${_weatherNumber(day['temperature_max_c'])}° / ${_weatherNumber(day['temperature_min_c'])}°', style: TextStyle(color: AppTheme.textPrimary(context), fontSize: 12, fontWeight: FontWeight.w800)),
          const Spacer(),
          Text('${l10n.farmPlannerWeatherRain} ${_weatherNumber(day['precipitation_sum_mm'], decimals: 1)} mm', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 9)),
          Text('${l10n.farmPlannerWeatherWind} ${_weatherNumber(day['wind_speed_max_kmh'])} km/h', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 9)),
        ],
      ),
    );
  }

  Widget _weatherAlertCard(BuildContext context, Map<String, dynamic> alert) {
    final icon = switch (alert['type']) {
      'rain' => Icons.water_drop_outlined,
      'heat' => Icons.thermostat_rounded,
      'wind' => Icons.air_rounded,
      _ => Icons.warning_amber_rounded,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppTheme.soilGold.withValues(alpha: AppTheme.isDark(context) ? 0.13 : 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.soilGold.withValues(alpha: 0.30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.soilGold, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(alert['title']?.toString() ?? '', style: TextStyle(color: AppTheme.textPrimary(context), fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(alert['message']?.toString() ?? '', style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 12, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _weatherNumber(dynamic value, {int decimals = 0}) {
    final number = value is num ? value : double.tryParse(value?.toString() ?? '');
    return number == null ? '—' : number.toStringAsFixed(decimals);
  }

  String _formatWeatherTimestamp(String value, String locale) {
    final timestamp = DateTime.tryParse(value);
    if (timestamp == null) return value;
    return DateFormat('d MMM, h:mm a', locale).format(timestamp.toLocal());
  }

  IconData _weatherIcon(dynamic value) {
    final code = value is num ? value.toInt() : int.tryParse(value?.toString() ?? '');
    if (code == null) return Icons.cloud_outlined;
    if (code >= 95) return Icons.thunderstorm_outlined;
    if (code >= 80) return Icons.cloudy_snowing;
    if (code >= 61) return Icons.umbrella_outlined;
    if (code >= 45) return Icons.foggy;
    if (code >= 3) return Icons.cloud_outlined;
    return Icons.wb_sunny_outlined;
  }

  Widget _buildCropPicker(
    BuildContext context,
    AppLocalizations l10n,
    List<Map<String, dynamic>> crops,
  ) {
    final selected = crops.any((crop) => crop['key'] == _selectedCrop)
        ? _selectedCrop
        : crops.first['key']?.toString();
    return _surfaceCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.farmPlannerSelectCrop, style: _sectionTitle(context)),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: selected,
            isExpanded: true,
            decoration: const InputDecoration(prefixIcon: Icon(Icons.eco_outlined)),
            items: crops.map((crop) {
              final key = crop['key']?.toString() ?? '';
              return DropdownMenuItem<String>(
                value: key,
                child: Text(crop['name']?.toString() ?? key),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null || value == _selectedCrop) return;
              setState(() => _selectedCrop = value);
              _loadPlanner(crop: value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarCard(
    BuildContext context,
    AppLocalizations l10n,
    Map<String, dynamic> calendar,
  ) {
    final months = (calendar['months'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((month) => Map<String, dynamic>.from(month))
        .toList();
    return _surfaceCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(context, Icons.calendar_month_rounded, AppTheme.tealAccent),
              const SizedBox(width: 11),
              Expanded(child: Text(l10n.farmPlannerCalendarTitle, style: _sectionTitle(context))),
              if (calendar['current_month_name'] != null)
                _smallPill(context, '${l10n.farmPlannerCurrentMonth}: ${calendar['current_month_name']}'),
            ],
          ),
          const SizedBox(height: 17),
          Text(
            calendar['current_note']?.toString() ?? '',
            style: TextStyle(color: AppTheme.textPrimary(context), height: 1.48),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 380 ? 3 : 4;
              final gap = 8.0;
              final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: months.map((month) {
                  final isCurrent = month['is_current'] == true;
                  final isActive = month['is_active'] == true;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    width: width,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppTheme.accentOnSurface(context).withValues(alpha: 0.11)
                          : AppTheme.surfaceElevated(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isCurrent ? AppTheme.accentOnSurface(context) : AppTheme.borderColor(context),
                        width: isCurrent ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                month['name']?.toString() ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppTheme.textPrimary(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            if (isActive)
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: AppTheme.accentOnSurface(context),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          month['phase']?.toString() ?? '',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 10, height: 1.25),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 14),
          _noticeLine(context, Icons.info_outline_rounded, calendar['region_note']?.toString() ?? l10n.farmPlannerSeasonNote),
          const SizedBox(height: 12),
          _sourceLink(context, l10n, calendar['source_label']?.toString(), calendar['source_url']?.toString()),
        ],
      ),
    );
  }

  Widget _buildPestCard(
    BuildContext context,
    AppLocalizations l10n,
    Map<String, dynamic> guidance,
  ) {
    final items = (guidance['items'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    return _surfaceCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(context, Icons.search_rounded, AppTheme.soilGold),
              const SizedBox(width: 11),
              Expanded(child: Text(l10n.farmPlannerPestTitle, style: _sectionTitle(context))),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: AppTheme.surfaceTint(context),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.farmPlannerWeeklyCheck, style: TextStyle(color: AppTheme.textPrimary(context), fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text(guidance['weekly_check']?.toString() ?? '', style: TextStyle(color: AppTheme.textSecondary(context), height: 1.4, fontSize: 13)),
              ],
            ),
          ),
          for (final item in items) ...[
            const SizedBox(height: 14),
            Text(item['name']?.toString() ?? '', style: TextStyle(color: AppTheme.textPrimary(context), fontSize: 15, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            _pestDetail(context, l10n.farmPlannerSigns, item['signs']?.toString() ?? '', Icons.visibility_outlined),
            const SizedBox(height: 8),
            _pestDetail(context, l10n.farmPlannerWhatToDo, item['action']?.toString() ?? '', Icons.check_circle_outline_rounded),
          ],
          if (guidance['source_label'] != null) ...[
            const SizedBox(height: 14),
            _sourceLink(context, l10n, guidance['source_label']?.toString(), guidance['source_url']?.toString()),
          ],
        ],
      ),
    );
  }

  Widget _buildRecentDiagnosis(BuildContext context, AppLocalizations l10n) {
    final crop = _selectedCrop;
    if (crop == null) return const SizedBox.shrink();
    final history = context.watch<AppProvider>().history;
    DiagnosisRecordModel? record;
    for (final item in history) {
      if (item.crop.toLowerCase().contains(crop.toLowerCase())) {
        record = item;
        break;
      }
    }
    if (record == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: _surfaceCard(
        context,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: _iconBadge(context, Icons.biotech_outlined, AppTheme.forestGreen),
          title: Text(l10n.farmPlannerLatestDiagnosis, style: _sectionTitle(context)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              '${localizedCrop(record.crop, l10n)} · ${localizedDiagnosis(record.leafDisease ?? record.soilStatus ?? record.diagnosisType, l10n)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => HistoryDetailsScreen(record: record!)),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading(BuildContext context, AppLocalizations l10n) {
    return _surfaceCard(
      context,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30),
        child: Column(
          children: [
            CircularProgressIndicator(color: AppTheme.accentOnSurface(context)),
            const SizedBox(height: 15),
            Text(l10n.farmPlannerLoading, style: TextStyle(color: AppTheme.textSecondary(context))),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, AppLocalizations l10n) {
    return _surfaceCard(
      context,
      child: Column(
        children: [
          Icon(Icons.cloud_off_outlined, color: AppTheme.alertRed, size: 32),
          const SizedBox(height: 10),
          Text(_error ?? l10n.farmPlannerRetry, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _loadPlanner(),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l10n.farmPlannerRetry),
          ),
        ],
      ),
    );
  }

  Widget _buildNoCrops(BuildContext context, AppLocalizations l10n) {
    return _surfaceCard(
      context,
      child: Column(
        children: [
          Icon(Icons.eco_outlined, size: 34, color: AppTheme.accentOnSurface(context)),
          const SizedBox(height: 10),
          Text(_planner?['notice']?.toString() ?? l10n.farmPlannerNoCrop, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _surfaceCard(BuildContext context, {required Widget child}) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppTheme.surfaceCard(context),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppTheme.borderColor(context)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: AppTheme.isDark(context) ? 0.08 : 0.035),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: child,
  );

  Widget _iconBadge(BuildContext context, IconData icon, Color color) => Container(
    width: 42,
    height: 42,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: color, size: 22),
  );

  Widget _smallPill(BuildContext context, String text) => Container(
    constraints: const BoxConstraints(maxWidth: 150),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: AppTheme.surfaceTint(context),
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: AppTheme.accentOnSurface(context), fontSize: 10, fontWeight: FontWeight.w800),
    ),
  );

  Widget _noticeLine(BuildContext context, IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 17, color: AppTheme.textSecondary(context)),
      const SizedBox(width: 7),
      Expanded(child: Text(text, style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 12, height: 1.4))),
    ],
  );

  Widget _sourceLink(BuildContext context, AppLocalizations l10n, String? label, String? url) {
    if (label == null || url == null) return const SizedBox.shrink();
    return Row(
      children: [
        Icon(Icons.menu_book_outlined, size: 16, color: AppTheme.accentOnSurface(context)),
        const SizedBox(width: 7),
        Expanded(child: Text('${l10n.farmPlannerSources}: $label', style: TextStyle(color: AppTheme.accentOnSurface(context), fontSize: 12, fontWeight: FontWeight.w700))),
      ],
    );
  }

  Widget _pestDetail(BuildContext context, String title, String body, IconData icon) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: AppTheme.accentOnSurface(context)),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: AppTheme.textPrimary(context), fontSize: 12, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(body, style: TextStyle(color: AppTheme.textSecondary(context), fontSize: 13, height: 1.4)),
          ],
        ),
      ),
    ],
  );

  TextStyle _sectionTitle(BuildContext context) => TextStyle(
    color: AppTheme.textPrimary(context),
    fontSize: 17,
    fontWeight: FontWeight.w800,
  );
}
