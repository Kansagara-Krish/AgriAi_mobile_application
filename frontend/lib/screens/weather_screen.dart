import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../components/agri_header_back_button.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../services/device_location_service.dart';

class WeatherScreen extends StatelessWidget {
  final Map<String, dynamic>? weatherData;

  const WeatherScreen({super.key, required this.weatherData});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final weather = weatherData?['weather'] is Map
        ? Map<String, dynamic>.from(weatherData!['weather'] as Map)
        : const <String, dynamic>{};
    final current = weather['current'] is Map
        ? Map<String, dynamic>.from(weather['current'] as Map)
        : const <String, dynamic>{};
    final available = weatherData?['weather_status'] == 'available';
    final days = (weather['daily'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
    final alerts =
        (weatherData?['weather_alerts'] as List<dynamic>? ?? const [])
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
    final temperature = current['temperature_c'];
    final condition = current['condition']?.toString() ?? '';
    final location = weather['location']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.farmPlannerWeatherTitle),
        backgroundColor: AppTheme.isDark(context)
            ? AppTheme.darkSurface
            : AppTheme.forestGreen,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        scrolledUnderElevation: 2,
      ),
      body: !available
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_outlined,
                      size: 44,
                      color: AppTheme.accentOnSurface(context),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.dashboardWeatherSetup,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.dashboardWeatherSetupSubtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textSecondary(context)),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () async {
                        await DeviceLocationService().openLocationSettings();
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.location_on_rounded),
                      label: Text(l10n.locationEnableGps),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              children: [
                _currentCard(
                  context,
                  l10n,
                  location: location,
                  temperature: temperature,
                  condition: condition,
                  code: current['weather_code'],
                  feelsLike: current['apparent_temperature_c'],
                  humidity: current['relative_humidity_pct'],
                  wind: current['wind_speed_kmh'],
                  rain: current['precipitation_mm'],
                ),
                if (alerts.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _sectionHeading(context, l10n.dashboardWeatherToday),
                  const SizedBox(height: 8),
                  ...alerts.map((alert) => _alertCard(context, alert)),
                ],
                if (days.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  _sectionHeading(context, l10n.farmPlannerWeatherOutlook),
                  const SizedBox(height: 10),
                  ...days.map((day) => _dayCard(context, l10n, day)),
                ],
              ],
            ),
    );
  }

  Widget _currentCard(
    BuildContext context,
    AppLocalizations l10n, {
    required String location,
    required dynamic temperature,
    required String condition,
    required dynamic code,
    required dynamic feelsLike,
    required dynamic humidity,
    required dynamic wind,
    required dynamic rain,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _weatherIcon(context, code, size: 48),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location.isEmpty
                          ? l10n.farmPlannerWeatherTitle
                          : location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      condition.isEmpty
                          ? l10n.farmPlannerWeatherNow
                          : condition,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppTheme.textSecondary(context)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_number(temperature)}°C',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppTheme.textPrimary(context),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 9,
            runSpacing: 9,
            children: [
              _metric(
                context,
                Icons.thermostat_outlined,
                l10n.farmPlannerWeatherFeelsLike,
                '${_number(feelsLike)}°C',
              ),
              _metric(
                context,
                Icons.water_drop_outlined,
                l10n.farmPlannerWeatherHumidity,
                '${_number(humidity)}%',
              ),
              _metric(
                context,
                Icons.air_rounded,
                l10n.farmPlannerWeatherWind,
                '${_number(wind)} km/h',
              ),
              _metric(
                context,
                Icons.grain_rounded,
                l10n.farmPlannerWeatherRain,
                '${_number(rain, decimals: 1)} mm',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: AppTheme.surfaceTint(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: AppTheme.accentOnSurface(context)),
          const SizedBox(width: 7),
          Text(
            '$label  $value',
            style: TextStyle(
              color: AppTheme.textPrimary(context),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(BuildContext context, String title) => Text(
    title,
    style: Theme.of(context).textTheme.titleMedium?.copyWith(
      color: AppTheme.textPrimary(context),
      fontWeight: FontWeight.w800,
    ),
  );

  Widget _dayCard(
    BuildContext context,
    AppLocalizations l10n,
    Map<String, dynamic> day,
  ) {
    final date = DateTime.tryParse(day['date']?.toString() ?? '');
    final dateLabel = date == null
        ? day['date']?.toString() ?? ''
        : DateFormat(
            'EEE, d MMM',
            Localizations.localeOf(context).toLanguageTag(),
          ).format(date);
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard(context),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Row(
        children: [
          _weatherIcon(context, day['weather_code'], size: 36),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLabel,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  day['condition']?.toString() ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppTheme.textSecondary(context),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${l10n.farmPlannerWeatherHigh} ${_number(day['temperature_max_c'])}°  ·  ${l10n.farmPlannerWeatherLow} ${_number(day['temperature_min_c'])}°',
            textAlign: TextAlign.end,
            style: TextStyle(
              color: AppTheme.textPrimary(context),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _alertCard(BuildContext context, Map<String, dynamic> alert) {
    final type = alert['type']?.toString();
    final icon = type == 'rain'
        ? Icons.water_drop_outlined
        : type == 'wind'
        ? Icons.air_rounded
        : Icons.warning_amber_rounded;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppTheme.soilGold.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.soilGold.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.soilGold),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert['title']?.toString() ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if ((alert['message']?.toString() ?? '').isNotEmpty)
                  Text(
                    alert['message'].toString(),
                    style: TextStyle(color: AppTheme.textSecondary(context)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _weatherIcon(
    BuildContext context,
    dynamic code, {
    required double size,
  }) {
    final value = code is num ? code.toInt() : int.tryParse('$code');
    final icon = value == null
        ? Icons.cloud_outlined
        : value >= 95
        ? Icons.thunderstorm_outlined
        : value >= 80
        ? Icons.cloudy_snowing
        : value >= 61
        ? Icons.water_drop_outlined
        : value >= 45
        ? Icons.cloud_outlined
        : Icons.wb_sunny_outlined;
    return Icon(icon, size: size, color: AppTheme.accentOnSurface(context));
  }

  String _number(dynamic value, {int decimals = 0}) {
    if (value is! num) return '—';
    return value.toStringAsFixed(decimals);
  }
}
