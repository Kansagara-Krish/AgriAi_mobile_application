import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../components/agri_header_back_button.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';

class MarketPrice {
  const MarketPrice(
    this.crop,
    this.market,
    this.place,
    this.variety,
    this.unit,
    this.modal,
    this.minimum,
    this.maximum,
    this.date,
  );
  final String crop, market, place, variety, unit;
  final double? modal, minimum, maximum;
  final DateTime? date;

  static String _key(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  static String _value(Map<String, dynamic> map, List<String> keys) {
    final values = {for (final e in map.entries) _key(e.key): e.value};
    for (final key in keys) {
      final value = values[_key(key)];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return '';
  }

  static double? _number(Map<String, dynamic> map, List<String> keys) {
    final text = _value(map, keys);
    final found = RegExp(r'-?\d[\d,]*(?:\.\d+)?').firstMatch(text);
    return found == null
        ? null
        : double.tryParse(found.group(0)!.replaceAll(',', ''));
  }

  factory MarketPrice.fromJson(Map<String, dynamic> map) {
    final crop = _value(map, [
      'commodity',
      'commodity_name',
      'crop',
      'crop_name',
      'product',
      'name',
      'item',
    ]);
    return MarketPrice(
      crop.isEmpty ? 'Market price' : crop,
      _value(map, ['market', 'mandi', 'market_name', 'mandi_name', 'apmc']),
      _value(map, ['state', 'state_name', 'district', 'district_name', 'city']),
      _value(map, ['variety', 'grade', 'quality']),
      _value(map, ['unit', 'price_unit', 'unit_name']),
      _number(map, [
        'modal_price',
        'modalprice',
        'modal',
        'price_per_quintal',
        'price',
        'rate',
      ]),
      _number(map, ['min_price', 'minimum_price', 'minprice', 'min']),
      _number(map, ['max_price', 'maximum_price', 'maxprice', 'max']),
      DateTime.tryParse(
        _value(map, [
          'arrival_date',
          'price_date',
          'updated_at',
          'date',
          'created_at',
        ]),
      ),
    );
  }
  static List<Map<String, dynamic>> parse(dynamic value) {
    dynamic rows(dynamic item, int depth) {
      if (item is List) return item;
      if (item is! Map || depth == 0) return null;
      final map = Map<String, dynamic>.from(item);
      const names = [
        'prices',
        'data',
        'records',
        'results',
        'items',
        'mandi_prices',
        'market_prices',
      ];
      for (final name in names) {
        for (final entry in map.entries) {
          if (_key(entry.key) == name) {
            final result = rows(entry.value, depth - 1);
            if (result != null) return result;
          }
        }
      }
      for (final entry in map.entries) {
        if (entry.value is List) return entry.value;
      }
      if (_value(map, [
        'commodity',
        'commodity_name',
        'crop',
        'product',
        'name',
      ]).isNotEmpty) {
        return [map];
      }
      return null;
    }

    final result = rows(value, 4);
    return result is List
        ? result
              .whereType<Map>()
              .map((item) => Map<String, dynamic>.from(item))
              .toList()
        : const [];
  }
}

class FarmerMarketPricesScreen extends StatefulWidget {
  const FarmerMarketPricesScreen({super.key});
  @override
  State<FarmerMarketPricesScreen> createState() =>
      _FarmerMarketPricesScreenState();
}

class _FarmerMarketPricesScreenState extends State<FarmerMarketPricesScreen> {
  final _search = TextEditingController();
  List<MarketPrice> _items = const [];
  bool _loading = true;
  bool _failed = false;
  DateTime? _fetched;
  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      if (mounted) setState(() {});
    });
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static const _cacheKey = 'farmer_market_prices_cache_v1';

  Future<void> _load({bool force = false}) async {
    final preferences = await SharedPreferences.getInstance();
    final cached = preferences.getString(_cacheKey);
    if (!force && cached != null) {
      try {
        final record = jsonDecode(cached) as Map<String, dynamic>;
        final parsed = MarketPrice.parse(record['payload'])
            .map(MarketPrice.fromJson)
            .toList();
        if (parsed.isNotEmpty) {
          if (mounted) {
            setState(() {
              _items = parsed;
              _fetched = DateTime.tryParse(
                record['fetchedAt']?.toString() ?? '',
              );
              _loading = false;
              _failed = false;
            });
          }
          return;
        }
      } catch (_) {}
    }
    if (mounted) {
      setState(() {
        _loading = _items.isEmpty;
        _failed = false;
      });
    }
    try {
      final response = await http
          .get(
            Uri.parse('https://farmer.in/api/open/prices.json'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('bad response');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final parsed = MarketPrice.parse(decoded)
          .map(MarketPrice.fromJson)
          .toList();
      await preferences.setString(
        _cacheKey,
        jsonEncode({
          'fetchedAt': DateTime.now().toIso8601String(),
          'payload': decoded,
        }),
      );
      if (mounted) {
        setState(() {
          _items = parsed;
          _fetched = DateTime.now();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = _search.text.toLowerCase().trim();
    final filtered = _items
        .where(
          (item) => '${item.crop} ${item.market} ${item.place} ${item.variety}'
              .toLowerCase()
              .contains(query),
        )
        .toList();
    final locale = Localizations.localeOf(context).languageCode;
    final profile = context.read<AppProvider>().profile;
    final district = (profile['district'] ?? '').trim();
    final state = (profile['state'] ?? '').trim();
    final placeHint = [
      district,
      state,
    ].where((value) => value.isNotEmpty).join(', ');
    final locationKey = placeHint.toLowerCase();
    final locationSorted = [...filtered]
      ..sort((a, b) {
        bool matches(MarketPrice item) =>
            locationKey.isNotEmpty &&
            item.place.toLowerCase().contains(locationKey.split(',').first);
        return (matches(a) ? 0 : 1).compareTo(matches(b) ? 0 : 1);
      });
    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        title: Text(l10n.marketPricesTitle),
      ),
      body: RefreshIndicator(
        color: AppTheme.primaryGreen,
        onRefresh: () => _load(force: true),
        child: _loading
            ? ListView(
                children: [
                  const SizedBox(height: 150),
                  const Center(child: CircularProgressIndicator()),
                  const SizedBox(height: 12),
                  Center(child: Text(l10n.marketPricesLoading)),
                ],
              )
            : _failed
            ? ListView(
                padding: const EdgeInsets.all(28),
                children: [
                  const SizedBox(height: 75),
                  const Icon(
                    Icons.wifi_off_rounded,
                    size: 48,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(height: 14),
                  Text(l10n.marketPricesError, textAlign: TextAlign.center),
                  const SizedBox(height: 18),
                  Center(
                    child: FilledButton.icon(
                      onPressed: _load,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.marketPricesRetry),
                    ),
                  ),
                ],
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF176B45), Color(0xFF0C8B66)],
                      ),
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.storefront_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.marketPricesSubtitle,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (_fetched != null)
                                Text(
                                  '${l10n.marketPricesUpdated} ${DateFormat.yMMMd(locale).add_jm().format(_fetched!.toLocal())}',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _load(force: true),
                          tooltip: l10n.marketPricesRefresh,
                          color: Colors.white,
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                      ],
                    ),
                  ),
                  if (placeHint.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Chip(
                        avatar: const Icon(
                          Icons.location_on_outlined,
                          size: 18,
                        ),
                        label: Text('Showing $placeHint markets first'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      hintText: l10n.marketPricesSearch,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _search.text.isEmpty
                          ? null
                          : IconButton(
                              onPressed: _search.clear,
                              icon: const Icon(Icons.close_rounded),
                            ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 55),
                      child: Text(
                        l10n.marketPricesEmpty,
                        textAlign: TextAlign.center,
                      ),
                    )
                  else if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 55),
                      child: Text(
                        l10n.marketPricesNoMatches,
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ...locationSorted.map(
                      (item) => _PriceCard(item: item, locale: locale),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.marketPricesSource,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppTheme.textSecondary(context)),
                  ),
                ],
              ),
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  const _PriceCard({required this.item, required this.locale});
  final MarketPrice item;
  final String locale;
  String _money(double? value) => value == null
      ? '—'
      : '₹${NumberFormat.decimalPattern(locale).format(value.round())}';
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = [
      item.market,
      item.place,
    ].where((value) => value.isNotEmpty).toSet().join(' · ');
    final unit = item.unit.isEmpty ? ' / quintal' : ' / ${item.unit}';
    return Card(
      margin: const EdgeInsets.only(bottom: 11),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AppTheme.borderColor(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE8F4EB),
                  child: Icon(
                    Icons.grass_rounded,
                    color: AppTheme.primaryGreen,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.crop,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      if (item.variety.isNotEmpty)
                        Text(
                          item.variety,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppTheme.textSecondary(context),
                              ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (place.isNotEmpty) ...[
              const SizedBox(height: 11),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 17,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      place,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F7F2),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.marketPricesModal,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppTheme.textSecondary(context)),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_money(item.modal)}$unit',
                    style: const TextStyle(
                      color: AppTheme.primaryDarkGreen,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ),
            if (item.minimum != null || item.maximum != null) ...[
              const SizedBox(height: 8),
              Text(
                '${l10n.marketPricesRange}: ${_money(item.minimum)} – ${_money(item.maximum)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (item.date != null) ...[
              const SizedBox(height: 6),
              Text(
                '${l10n.marketPricesDate}: ${DateFormat.yMMMd(locale).format(item.date!.toLocal())}',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppTheme.textSecondary(context)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
