import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_provider.dart';

class SoilLabFinderButton extends StatefulWidget {
  const SoilLabFinderButton({super.key});
  @override
  State<SoilLabFinderButton> createState() => _SoilLabFinderButtonState();
}

class _SoilLabFinderButtonState extends State<SoilLabFinderButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    )..forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  String _district(AppProvider provider) {
    final user = provider.currentUser ?? const <String, dynamic>{};
    final nested = user['farmer_profile'] is Map
        ? user['farmer_profile'] as Map
        : const {};
    final values = [
      provider.profile['district'],
      user['district'],
      nested['district'],
    ];
    for (final value in values) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    return (provider.profile['location'] ?? '').split(',').first.trim();
  }

  Future<void> _open() async {
    final district = _district(context.read<AppProvider>());
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SoilLabSheet(district: district),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ScaleTransition(
      scale: CurvedAnimation(parent: _animation, curve: Curves.elasticOut),
      child: FloatingActionButton.small(
        heroTag: 'soil-lab-finder',
        tooltip: l10n.soilLabFindButton,
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        onPressed: _open,
        child: const Icon(Icons.location_searching_rounded),
      ),
    );
  }
}

class _Lab {
  const _Lab(
    this.name,
    this.district,
    this.city,
    this.category,
    this.address,
    this.pin,
    this.phone,
  );
  final String name, district, city, category, address, pin, phone;

  static List<List<String>> parseCsv(String text) {
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var quoted = false;
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (c == '"') {
        if (quoted && i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = !quoted;
        }
      } else if (c == ',' && !quoted) {
        row.add(cell.toString());
        cell.clear();
      } else if ((c == '\n' || c == '\r') && !quoted) {
        if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
        row.add(cell.toString());
        cell.clear();
        if (row.any((v) => v.trim().isNotEmpty)) rows.add(row);
        row = <String>[];
      } else {
        cell.write(c);
      }
    }
    if (cell.isNotEmpty || row.isNotEmpty) {
      row.add(cell.toString());
      rows.add(row);
    }
    return rows;
  }

  static List<_Lab> fromCsv(String text) {
    final rows = parseCsv(text);
    if (rows.isEmpty) return const [];
    final headers = {
      for (var i = 0; i < rows.first.length; i++)
        rows.first[i].trim().toLowerCase(): i,
    };
    String field(List<String> row, String key) {
      final index = headers[key];
      return index == null || index >= row.length ? '' : row[index].trim();
    }

    return rows
        .skip(1)
        .map(
          (r) => _Lab(
            field(r, 'laboratory name'),
            field(r, 'district'),
            field(r, 'city/taluka'),
            field(r, 'category'),
            field(r, 'exact address'),
            field(r, 'pincode'),
            field(r, 'phone'),
          ),
        )
        .where((lab) => lab.name.isNotEmpty)
        .toList();
  }
}

class _SoilLabSheet extends StatefulWidget {
  const _SoilLabSheet({required this.district});
  final String district;
  @override
  State<_SoilLabSheet> createState() => _SoilLabSheetState();
}

class _SoilLabSheetState extends State<_SoilLabSheet> {
  static Future<List<_Lab>>? _labs;
  final _search = TextEditingController();
  late bool _districtOnly;
  @override
  void initState() {
    super.initState();
    _districtOnly = widget.district.isNotEmpty;
    _search.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<List<_Lab>> _load() => _labs ??= rootBundle
      .loadString('assets/data/gujarat_soil_laboratories_directory.csv')
      .then(_Lab.fromCsv);
  static String _key(String value) {
    final key = value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return key == 'ahmadabad' ? 'ahmedabad' : key;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = _search.text.toLowerCase().trim();
    return FractionallySizedBox(
      heightFactor: .88,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.borderColor(context),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 8, 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.science_outlined,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      l10n.soilLabTitle,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 2, 18, 6),
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: l10n.soilLabSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: _search.clear,
                          icon: const Icon(Icons.close_rounded),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 18,
                end: 18,
                bottom: 8,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  children: [
                    if (widget.district.isNotEmpty)
                      ChoiceChip(
                        label: Text(widget.district),
                        selected: _districtOnly,
                        onSelected: (_) => setState(() => _districtOnly = true),
                      ),
                    ChoiceChip(
                      label: Text(l10n.soilLabAllGujarat),
                      selected: !_districtOnly,
                      onSelected: (_) => setState(() => _districtOnly = false),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<_Lab>>(
                future: _load(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData) {
                    return Center(child: Text(l10n.soilLabLoadFailed));
                  }
                  final filtered = snapshot.data!.where((lab) {
                    final inDistrict =
                        !_districtOnly ||
                        _key(lab.district) == _key(widget.district);
                    final text =
                        '${lab.name} ${lab.district} ${lab.city} ${lab.category} ${lab.address}'
                            .toLowerCase();
                    return inDistrict && text.contains(query);
                  }).toList();
                  if (filtered.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _districtOnly && query.isEmpty
                              ? l10n.soilLabNoDistrictMatch
                              : l10n.soilLabNoResults,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 9),
                    itemBuilder: (_, i) => _LabCard(lab: filtered[i]),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
              child: Text(
                l10n.soilLabVerifyNotice,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppTheme.textSecondary(context)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabCard extends StatelessWidget {
  const _LabCard({required this.lab});
  final _Lab lab;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final place = [
      lab.city,
      lab.district,
    ].where((v) => v.isNotEmpty).join(' · ');
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppTheme.borderColor(context)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    lab.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.soilLabCopyLocation,
                  onPressed: lab.address.isEmpty
                      ? null
                      : () async {
                          final location = [
                            lab.name,
                            lab.address,
                            place,
                            lab.pin,
                          ].where((part) => part.trim().isNotEmpty).join(', ');
                          await Clipboard.setData(
                            ClipboardData(text: location),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.soilLabLocationCopied),
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.copy_rounded, size: 19),
                ),
              ],
            ),
            if (place.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(
                place,
                style: const TextStyle(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (lab.category.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(lab.category, style: Theme.of(context).textTheme.bodySmall),
            ],
            if (lab.address.isNotEmpty) ...[
              const SizedBox(height: 9),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.place_outlined,
                    size: 18,
                    color: AppTheme.primaryGreen,
                  ),
                  const SizedBox(width: 5),
                  Expanded(child: Text(lab.address)),
                ],
              ),
            ],
            if (lab.pin.isNotEmpty || lab.phone.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                children: [
                  if (lab.pin.isNotEmpty)
                    Text('${l10n.soilLabPincode}: ${lab.pin}'),
                  if (lab.phone.isNotEmpty)
                    Text('${l10n.soilLabPhone}: ${lab.phone}'),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
