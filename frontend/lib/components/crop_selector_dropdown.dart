import 'package:flutter/material.dart';

import '../constants/theme.dart';
import '../l10n/app_localizations.dart';

class CropSelectorDropdown extends StatefulWidget {
  final String selectedCrop;
  final ValueChanged<String?> onChanged;
  final bool includeAllOption;

  static const List<String> crops = [
    'Guava',
    'Papaya',
    'Brinjal',
    'Castor',
    'Cumin',
  ];

  const CropSelectorDropdown({
    super.key,
    required this.selectedCrop,
    required this.onChanged,
    this.includeAllOption = false,
  });

  @override
  State<CropSelectorDropdown> createState() => _CropSelectorDropdownState();
}

class _CropSelectorDropdownState extends State<CropSelectorDropdown> {
  bool _isOpen = false;
  bool _isPressed = false;

  IconData _iconForCrop(String crop) {
    switch (crop) {
      case 'All':
        return Icons.apps_rounded;
      case 'Guava':
        return Icons.eco_rounded;
      case 'Papaya':
        return Icons.spa_rounded;
      case 'Brinjal':
        return Icons.energy_savings_leaf_rounded;
      case 'Castor':
        return Icons.grass_rounded;
      case 'Cumin':
        return Icons.grain_rounded;
      default:
        return Icons.eco_rounded;
    }
  }

  Future<void> _openCropPicker(
    BuildContext context,
    List<String> list,
    Map<String, String> cropLabels,
    String activeValue,
  ) async {
    setState(() => _isOpen = true);
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.42),
      builder: (ctx) {
        return SafeArea(
          top: true,
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 72),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.surfaceCard(ctx),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(26),
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22102016),
                    blurRadius: 24,
                    offset: Offset(0, -6),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 42,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: AppTheme.borderColor(ctx),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 12, 10),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceTint(ctx),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.eco_rounded,
                              color: AppTheme.accentOnSurface(ctx),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(context)!.diseaseTargetCrop,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary(ctx),
                              ),
                            ),
                          ),
                          _AnimatedCloseButton(
                            onPressed: () => Navigator.of(ctx).pop(),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: AppTheme.borderColor(ctx)),
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          final crop = list[index];
                          final isSelected = crop == activeValue;
                          return _CropOptionTile(
                            label: cropLabels[crop] ?? crop,
                            icon: _iconForCrop(crop),
                            isSelected: isSelected,
                            onTap: () => Navigator.of(ctx).pop(crop),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    if (mounted) {
      setState(() => _isOpen = false);
      if (selected != null) {
        widget.onChanged(selected);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final list = widget.includeAllOption
        ? ['All', ...CropSelectorDropdown.crops]
        : CropSelectorDropdown.crops;
    final cropLabels = {
      'All': l10n.historyAllCrops,
      'Guava': l10n.cropGuava.split(' (').first,
      'Papaya': l10n.cropPapaya.split(' (').first,
      'Brinjal': l10n.cropBrinjal.split(' (').first,
      'Castor': l10n.cropCastor.split(' (').first,
      'Cumin': l10n.cropCumin.split(' (').first,
    };
    final activeValue = list.contains(widget.selectedCrop)
        ? widget.selectedCrop
        : list.first;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTap: () => _openCropPicker(context, list, cropLabels, activeValue),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isOpen
                  ? AppTheme.accentOnSurface(context)
                  : AppTheme.borderColor(context),
              width: _isOpen ? 1.8 : 1.4,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A145B44),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceTint(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _iconForCrop(activeValue),
                  color: AppTheme.accentOnSurface(context),
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  cropLabels[activeValue] ?? activeValue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppTheme.textPrimary(context),
                  ),
                ),
              ),
              AnimatedRotation(
                turns: _isOpen ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppTheme.accentOnSurface(context),
                  size: 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedCloseButton extends StatefulWidget {
  const _AnimatedCloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_AnimatedCloseButton> createState() => _AnimatedCloseButtonState();
}

class _AnimatedCloseButtonState extends State<_AnimatedCloseButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: IconButton(
          tooltip: 'Close',
          onPressed: widget.onPressed,
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.surfaceElevated(context),
            foregroundColor: AppTheme.textSecondary(context),
            shape: const CircleBorder(),
          ),
          icon: const Icon(Icons.close_rounded, size: 20),
        ),
      ),
    );
  }
}

class _CropOptionTile extends StatefulWidget {
  const _CropOptionTile({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_CropOptionTile> createState() => _CropOptionTileState();
}

class _CropOptionTileState extends State<_CropOptionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: Material(
          color: widget.isSelected
              ? AppTheme.surfaceTint(context)
              : AppTheme.surfaceElevated(context),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.isSelected
                      ? AppTheme.accentOnSurface(context)
                      : AppTheme.borderColor(context),
                  width: widget.isSelected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: widget.isSelected
                          ? AppTheme.primaryGreen
                          : AppTheme.surfaceCard(context),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(
                      widget.icon,
                      size: 19,
                      color: widget.isSelected
                          ? Colors.white
                          : AppTheme.accentOnSurface(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: widget.isSelected
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: AppTheme.textPrimary(context),
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: widget.isSelected
                        ? Icon(
                            Icons.check_circle_rounded,
                            key: const ValueKey('checked'),
                            color: AppTheme.accentOnSurface(context),
                            size: 22,
                          )
                        : Icon(
                            Icons.circle_outlined,
                            key: const ValueKey('unchecked'),
                            color: AppTheme.textSecondary(context),
                            size: 20,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
