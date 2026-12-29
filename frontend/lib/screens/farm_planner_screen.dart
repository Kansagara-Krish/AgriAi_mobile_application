import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../components/agri_header_back_button.dart';
import '../components/animated_page_content.dart';
import '../constants/theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/display_value_localizer.dart';
import '../models/diagnostic_models.dart';
import '../models/farm_reminder.dart';
import '../providers/app_provider.dart';
import '../services/device_location_service.dart';
import '../services/farm_reminder_service.dart';
import 'history_details_screen.dart';

class FarmPlannerScreen extends StatefulWidget {
  const FarmPlannerScreen({super.key});

  @override
  State<FarmPlannerScreen> createState() => _FarmPlannerScreenState();
}

class _FarmPlannerScreenState extends State<FarmPlannerScreen>
    with WidgetsBindingObserver {
  static const _plannerCacheKey = 'agriai_farm_planner_cache_v2';
  Map<String, dynamic>? _planner;
  String? _plannerLanguage;
  String? _requestedPlannerLanguage;
  String? _selectedCrop;
  bool _isLoading = true;
  String? _error;
  bool _locationBlocked = false;
  bool _needsGpsSettings = false;
  bool _needsAppSettings = false;
  final DeviceLocationService _deviceLocation = DeviceLocationService();
  final FarmReminderService _reminderService = FarmReminderService.instance;
  List<FarmReminder> _reminders = const [];
  bool _notificationsAllowed = false;
  bool _requestingNotificationPermission = false;
  bool _showAllReminders = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _restorePlannerCacheOrFetch();
      _loadReminders();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshReminderPermissionState();
    }
  }

  Future<void> _restorePlannerCacheOrFetch() async {
    if (!mounted) return;
    final language = context.read<AppProvider>().currentLocale.languageCode;
    try {
      final preferences = await SharedPreferences.getInstance();
      final encoded = preferences.getString(_plannerCacheKey);
      if (encoded != null && encoded.isNotEmpty) {
        final cached = jsonDecode(encoded);
        if (cached is Map<String, dynamic> &&
            cached['language'] == language &&
            cached['planner'] is Map) {
          final planner = Map<String, dynamic>.from(cached['planner'] as Map);
          if (mounted) {
            setState(() {
              _planner = planner;
              _plannerLanguage = language;
              _requestedPlannerLanguage = language;
              _selectedCrop = planner['selected_crop']?.toString();
              _isLoading = false;
            });
          }
          return;
        }
      }
    } catch (_) {
      // Invalid or old cache data is ignored and fetched again.
    }
    await _loadPlanner(languageCode: language);
  }

  Future<void> _loadReminders() async {
    // Reminder records are local data. Load them even if the notifications
    // plugin is unavailable or Android notifications are currently blocked.
    try {
      final reminders = await _reminderService.loadReminders();
      if (mounted) {
        setState(() => _reminders = reminders);
      }
    } catch (_) {
      // Keep the screen usable if local preference access fails temporarily.
    }
    try {
      final allowed = await _reminderService.notificationsAllowed();
      if (mounted) setState(() => _notificationsAllowed = allowed);
    } catch (_) {
      if (mounted) setState(() => _notificationsAllowed = false);
    }
  }

  Future<void> _refreshReminderPermissionState() async {
    try {
      final allowed = await _reminderService.notificationsAllowed();
      if (!mounted) return;
      if (!allowed) {
        setState(() => _notificationsAllowed = false);
        return;
      }
      var updated = _reminders;
      final l10n = AppLocalizations.of(context)!;
      for (final item in _reminders.where(
        (reminder) => !reminder.completed && !reminder.notificationsEnabled,
      )) {
        final enabledReminder = item.copyWith(notificationsEnabled: true);
        try {
          await _reminderService.schedule(
            reminder: enabledReminder,
            notificationTitle: l10n.farmReminderNotificationTitle(
              item.crop.isEmpty ? l10n.farmReminderYourFarm : item.crop,
            ),
            notificationBody: l10n.farmReminderNotificationBody(item.title),
            dayBeforeBody: l10n.farmReminderDayBeforeBody(item.title),
          );
          updated = updated
              .map((saved) => saved.id == item.id ? enabledReminder : saved)
              .toList();
        } catch (_) {
          // Keep the reminder visible and let the farmer retry from the card.
        }
      }
      await _reminderService.saveReminders(updated);
      if (mounted) {
        setState(() {
          _notificationsAllowed = true;
          _reminders = updated;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _notificationsAllowed = false);
    }
  }

  Future<bool> _requestReminderPermission() async {
    final l10n = AppLocalizations.of(context)!;
    if (await _reminderService.notificationsAllowed()) {
      if (mounted) setState(() => _notificationsAllowed = true);
      return true;
    }
    if (!mounted) return false;
    final continueToPermission = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.notifications_active_outlined),
        title: Text(l10n.farmReminderPermissionTitle),
        content: Text(l10n.farmReminderPermissionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.farmReminderLater),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.notifications_active_outlined),
            label: Text(l10n.farmReminderEnable),
          ),
        ],
      ),
    );
    if (continueToPermission != true) return false;
    final requested = await _reminderService.requestPermission();
    final granted = requested || await _reminderService.notificationsAllowed();
    if (mounted) setState(() => _notificationsAllowed = granted);
    return granted;
  }

  Future<void> _enableReminderNotifications() async {
    if (_requestingNotificationPermission) return;
    setState(() => _requestingNotificationPermission = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      final enabled = await _requestReminderPermission();
      if (!mounted) return;
      if (!enabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.farmReminderPermissionDenied),
            action: SnackBarAction(
              label: l10n.locationOpenSettings,
              onPressed: () async {
                final opened = await _deviceLocation.openNotificationSettings();
                if (!opened) await _deviceLocation.openAppSettings();
              },
            ),
          ),
        );
        return;
      }
      var updated = _reminders
          .map(
            (item) => item.completed
                ? item
                : item.copyWith(notificationsEnabled: true),
          )
          .toList();
      await _reminderService.saveReminders(updated);
      var scheduleFailed = false;
      for (final item in updated.where((item) => !item.completed)) {
        try {
          await _reminderService.schedule(
            reminder: item,
            notificationTitle: l10n.farmReminderNotificationTitle(
              item.crop.isEmpty ? l10n.farmReminderYourFarm : item.crop,
            ),
            notificationBody: l10n.farmReminderNotificationBody(item.title),
            dayBeforeBody: l10n.farmReminderDayBeforeBody(item.title),
          );
        } catch (_) {
          scheduleFailed = true;
          updated = updated
              .map(
                (reminder) => reminder.id == item.id
                    ? reminder.copyWith(notificationsEnabled: false)
                    : reminder,
              )
              .toList();
        }
      }
      await _reminderService.saveReminders(updated);
      setState(() {
        _notificationsAllowed = true;
        _reminders = updated;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            scheduleFailed
                ? l10n.farmReminderScheduleFailed
                : l10n.farmReminderNotificationsOn,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.farmReminderPermissionFailed),
          action: SnackBarAction(
            label: l10n.locationOpenSettings,
            onPressed: () async {
              final opened = await _deviceLocation.openNotificationSettings();
              if (!opened) await _deviceLocation.openAppSettings();
            },
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _requestingNotificationPermission = false);
    }
  }

  String _categoryName(String category, AppLocalizations l10n) =>
      switch (category) {
        'pest_check' => l10n.farmReminderPestCheck,
        'irrigation' => l10n.farmReminderIrrigation,
        'custom' => l10n.farmReminderCustom,
        _ => l10n.farmReminderFieldCheck,
      };

  Future<void> _createReminder({FarmReminder? existing}) async {
    final l10n = AppLocalizations.of(context)!;
    final titleController = TextEditingController(text: existing?.title ?? '');
    var category = existing?.category ?? 'field_check';
    var crop = existing?.crop ?? _selectedCrop ?? '';
    var remindOneDayBefore = existing?.remindOneDayBefore ?? false;
    var titleMissing = false;
    var when =
        existing?.scheduledAt ?? DateTime.now().add(const Duration(days: 1));
    if (existing == null) {
      when = DateTime(when.year, when.month, when.day, 9);
    }
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              _iconBadge(
                context,
                existing == null
                    ? Icons.notifications_active_outlined
                    : Icons.edit_calendar_outlined,
                AppTheme.accentOnSurface(context),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  existing == null
                      ? l10n.farmReminderAdd
                      : l10n.farmReminderEdit,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: titleController,
                  autofocus: true,
                  maxLength: 90,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  onChanged: (value) {
                    if (titleMissing && value.trim().isNotEmpty) {
                      setDialogState(() => titleMissing = false);
                    }
                  },
                  decoration: InputDecoration(
                    labelText: l10n.farmReminderTaskTitle,
                    hintText: l10n.farmReminderTaskHint,
                    prefixIcon: const Icon(Icons.edit_note_rounded),
                    counterText: '',
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    errorText: titleMissing
                        ? l10n.farmReminderTitleRequired
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: InputDecoration(
                    labelText: l10n.farmReminderCategory,
                    prefixIcon: const Icon(Icons.category_outlined),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'field_check',
                      child: Text(l10n.farmReminderFieldCheck),
                    ),
                    DropdownMenuItem(
                      value: 'pest_check',
                      child: Text(l10n.farmReminderPestCheck),
                    ),
                    DropdownMenuItem(
                      value: 'irrigation',
                      child: Text(l10n.farmReminderIrrigation),
                    ),
                    DropdownMenuItem(
                      value: 'custom',
                      child: Text(l10n.farmReminderCustom),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => category = value);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: crop,
                  decoration: InputDecoration(
                    labelText: l10n.farmReminderCrop,
                    prefixIcon: const Icon(Icons.grass_outlined),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                  ),
                  onChanged: (value) => crop = value.trim(),
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  value: remindOneDayBefore,
                  onChanged: (value) =>
                      setDialogState(() => remindOneDayBefore = value),
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: Text(l10n.farmReminderOneDayBefore),
                  subtitle: Text(l10n.farmReminderOneDayBeforeHint),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: when.isBefore(DateTime.now())
                                ? DateTime.now()
                                : when,
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 730),
                            ),
                          );
                          if (pickedDate == null || !context.mounted) return;
                          setDialogState(
                            () => when = DateTime(
                              pickedDate.year,
                              pickedDate.month,
                              pickedDate.day,
                              when.hour,
                              when.minute,
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 17,
                        ),
                        label: Text(
                          DateFormat(
                            'd MMM',
                            Localizations.localeOf(context).toLanguageTag(),
                          ).format(when),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final pickedTime = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(when),
                          );
                          if (pickedTime == null) return;
                          setDialogState(
                            () => when = DateTime(
                              when.year,
                              when.month,
                              when.day,
                              pickedTime.hour,
                              pickedTime.minute,
                            ),
                          );
                        },
                        icon: const Icon(Icons.access_time_rounded, size: 18),
                        label: Text(
                          TimeOfDay.fromDateTime(when).format(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          alignment: Alignment.centerLeft,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.farmReminderLocalOnly,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton.icon(
              onPressed: () {
                if (titleController.text.trim().isEmpty) {
                  setDialogState(() => titleMissing = true);
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.commonSave),
            ),
          ],
        ),
      ),
    );
    final title = titleController.text.trim();
    titleController.dispose();
    if (saved != true || !mounted) return;
    if (!when.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.farmReminderChooseFuture)));
      return;
    }

    // Saving a reminder is independent from notification permission. Keep the
    // reminder even when Android notifications are disabled or declined.
    var notificationsEnabled =
        existing?.notificationsEnabled ?? _notificationsAllowed;
    if (!_notificationsAllowed) notificationsEnabled = false;
    var reminder = FarmReminder(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      crop: crop,
      category: category,
      scheduledAt: when,
      notes: existing?.notes ?? '',
      notificationsEnabled: notificationsEnabled,
      remindOneDayBefore: remindOneDayBefore,
    );
    var updated = [
      ..._reminders.where((item) => item.id != reminder.id),
      reminder,
    ]..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    await _reminderService.saveReminders(updated);
    if (!mounted) return;
    setState(() => _reminders = updated);
    var notificationScheduled = false;
    if (notificationsEnabled) {
      try {
        await _reminderService.schedule(
          reminder: reminder,
          notificationTitle: l10n.farmReminderNotificationTitle(
            reminder.crop.isEmpty ? l10n.farmReminderYourFarm : reminder.crop,
          ),
          notificationBody: l10n.farmReminderNotificationBody(reminder.title),
          dayBeforeBody: l10n.farmReminderDayBeforeBody(reminder.title),
        );
        notificationScheduled = true;
      } catch (_) {
        notificationScheduled = false;
        reminder = reminder.copyWith(notificationsEnabled: false);
        updated = updated
            .map((item) => item.id == reminder.id ? reminder : item)
            .toList();
        await _reminderService.saveReminders(updated);
        if (mounted) setState(() => _reminders = updated);
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          notificationScheduled
              ? l10n.farmReminderSaved
              : notificationsEnabled
              ? l10n.farmReminderScheduleFailed
              : l10n.farmReminderSavedWithoutNotification,
        ),
      ),
    );
  }

  Future<void> _completeReminder(FarmReminder reminder, bool complete) async {
    final allowed = complete
        ? false
        : await _reminderService.notificationsAllowed();
    final updatedReminder = reminder.copyWith(
      completed: complete,
      notificationsEnabled: complete
          ? reminder.notificationsEnabled
          : reminder.notificationsEnabled && allowed,
    );
    final updated = _reminders
        .map((item) => item.id == reminder.id ? updatedReminder : item)
        .toList();
    if (mounted) setState(() => _reminders = updated);
    await _reminderService.cancel(reminder.id);
    if (!complete && updatedReminder.notificationsEnabled && mounted) {
      final l10n = AppLocalizations.of(context)!;
      await _reminderService.schedule(
        reminder: updatedReminder,
        notificationTitle: l10n.farmReminderNotificationTitle(
          updatedReminder.crop.isEmpty
              ? l10n.farmReminderYourFarm
              : updatedReminder.crop,
        ),
        notificationBody: l10n.farmReminderNotificationBody(
          updatedReminder.title,
        ),
        dayBeforeBody: l10n.farmReminderDayBeforeBody(updatedReminder.title),
      );
    }
    await _reminderService.saveReminders(updated);
  }

  Future<void> _deleteReminder(FarmReminder reminder) async {
    final l10n = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.farmReminderDeleteTitle),
        content: Text(l10n.farmReminderDeleteMessage(reminder.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await _reminderService.cancel(reminder.id);
    final updated = _reminders.where((item) => item.id != reminder.id).toList();
    await _reminderService.saveReminders(updated);
    if (mounted) setState(() => _reminders = updated);
  }

  Future<void> _loadPlanner({String? crop, String? languageCode}) async {
    if (!mounted) return;
    final requestedLanguage =
        languageCode ?? context.read<AppProvider>().currentLocale.languageCode;
    setState(() {
      _requestedPlannerLanguage = requestedLanguage;
      if (_planner != null && _plannerLanguage != requestedLanguage) {
        _planner = null;
      }
      _isLoading = true;
      _error = null;
      _locationBlocked = false;
      _needsGpsSettings = false;
      _needsAppSettings = false;
    });
    try {
      final location = await _getLocationForPlanner();
      if (!mounted) return;
      if (location == null) {
        setState(() => _locationBlocked = true);
        return;
      }
      final apiService = context.read<AppProvider>().apiService;
      final result = await apiService.getFarmPlanner(
        crop: crop ?? _selectedCrop,
        latitude: location.latitude,
        longitude: location.longitude,
        locationLabel: location.city,
        language: requestedLanguage,
      );
      if (!mounted) return;
      try {
        final preferences = await SharedPreferences.getInstance();
        await preferences.setString(
          _plannerCacheKey,
          jsonEncode({'language': requestedLanguage, 'planner': result}),
        );
      } catch (_) {
        // A cache write failure should not hide a successfully fetched plan.
      }
      if (!mounted) return;
      setState(() {
        _planner = result;
        _plannerLanguage = requestedLanguage;
        _selectedCrop = result['selected_crop']?.toString();
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      if (error.code == 'location_services_disabled' ||
          error.code == 'location_permission_denied') {
        setState(() {
          _locationBlocked = true;
          _needsGpsSettings = error.code == 'location_services_disabled';
          _needsAppSettings = error.code == 'location_permission_denied';
        });
      } else {
        setState(
          () =>
              _error = AppLocalizations.of(context)!
                  .farmPlannerLocationUnavailable,
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = AppLocalizations.of(context)!.farmPlannerLoadError,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<DeviceLocation?> _getLocationForPlanner() async {
    final l10n = AppLocalizations.of(context)!;
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return null;
    const consentKey = 'agriai_approximate_location_weather_consent_v1';
    if (!(preferences.getBool(consentKey) ?? false)) {
      final consent = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.location_on_outlined),
          title: Text(l10n.locationAccessTitle),
          content: Text(l10n.locationAccessMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.locationCancel),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.my_location_rounded),
              label: Text(l10n.locationContinue),
            ),
          ],
        ),
      );
      if (consent != true) return null;
      await preferences.setBool(consentKey, true);
    }

    var permission = await _deviceLocation.permissionStatus();
    if (permission != 'granted') {
      if (permission == 'denied_permanently') {
        setState(() => _needsAppSettings = true);
        return null;
      }
      permission = await _deviceLocation.requestPermission();
      if (permission != 'granted') return null;
    }

    if (!await _deviceLocation.isLocationEnabled()) {
      if (!mounted) return null;
      setState(() => _needsGpsSettings = true);
      final enableGps = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.gps_off_rounded),
          title: Text(l10n.locationServicesTitle),
          content: Text(l10n.locationServicesMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.locationCancel),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.location_searching_rounded),
              label: Text(l10n.locationEnableGps),
            ),
          ],
        ),
      );
      if (enableGps == true) await _deviceLocation.openLocationSettings();
      return null;
    }
    return _deviceLocation.currentPosition();
  }

  Future<void> _openRequiredSettings() async {
    if (_needsAppSettings) {
      await _deviceLocation.openAppSettings();
    } else if (_needsGpsSettings) {
      await _deviceLocation.openLocationSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeLanguage = context.select<AppProvider, String>(
      (provider) => provider.currentLocale.languageCode,
    );
    if (_planner != null &&
        _plannerLanguage != activeLanguage &&
        _requestedPlannerLanguage != activeLanguage) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _requestedPlannerLanguage != activeLanguage) {
          _loadPlanner(languageCode: activeLanguage);
        }
      });
    }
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
    final location = planner?['location']?.toString().trim() ?? '';

    return Scaffold(
      appBar: AppBar(
        leading: const AgriHeaderBackButton(),
        backgroundColor: AppTheme.isDark(context)
            ? AppTheme.darkSurface
            : AppTheme.forestGreen,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        title: Text(
          l10n.farmPlannerTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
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
                    else if (_locationBlocked && planner == null)
                      _buildLocationRequired(context, l10n)
                    else if (_error != null && planner == null)
                      _buildError(context, l10n)
                    else ...[
                      if (planner != null &&
                          (_locationBlocked || _error != null)) ...[
                        _noticeLine(
                          context,
                          Icons.cloud_done_outlined,
                          l10n.farmPlannerSavedDataNotice,
                        ),
                        const SizedBox(height: 12),
                      ],
                      AnimatedPageContent(
                        delay: const Duration(milliseconds: 80),
                        child: _buildWeatherCard(
                          context,
                          l10n,
                          planner ?? const <String, dynamic>{},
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
                    const SizedBox(height: 16),
                    AnimatedPageContent(
                      delay: const Duration(milliseconds: 360),
                      child: _buildReminderCard(context, l10n),
                    ),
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

  Widget _buildReminderCard(BuildContext context, AppLocalizations l10n) {
    final upcoming = _reminders.where((item) => !item.completed).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    final completed = _reminders.where((item) => item.completed).toList();
    return _surfaceCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 500;
              final title = Text(
                l10n.farmReminderCalendarTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _sectionTitle(context)
                    .copyWith(fontSize: compact ? 16 : 17, height: 1.2),
              );
              return Row(
                children: [
                  _iconBadge(
                    context,
                    Icons.notifications_active_outlined,
                    AppTheme.forestGreen,
                  ),
                  const SizedBox(width: 11),
                  Expanded(child: title),
                  const SizedBox(width: 8),
                  if (compact)
                    IconButton.filledTonal(
                      tooltip: l10n.farmReminderAdd,
                      onPressed: () => _createReminder(),
                      icon: const Icon(Icons.add_rounded),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    )
                  else
                    FilledButton.tonalIcon(
                      onPressed: () => _createReminder(),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: Text(l10n.farmReminderAdd),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: _notificationsAllowed
                  ? AppTheme.accentLeaf.withValues(alpha: 0.08)
                  : AppTheme.soilGold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color:
                    (_notificationsAllowed
                            ? AppTheme.accentLeaf
                            : AppTheme.soilGold)
                        .withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _notificationsAllowed
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_off_outlined,
                  size: 18,
                  color: _notificationsAllowed
                      ? AppTheme.accentOnSurface(context)
                      : AppTheme.soilGold,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _notificationsAllowed
                        ? l10n.farmReminderNotificationsOn
                        : l10n.farmReminderNotificationsOff,
                    style: TextStyle(
                      color: AppTheme.textPrimary(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (!_notificationsAllowed)
                  TextButton(
                    onPressed: _requestingNotificationPermission
                        ? null
                        : _enableReminderNotifications,
                    child: _requestingNotificationPermission
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(l10n.farmReminderEnable),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 420),
            reverseDuration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.025),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Column(
              key: ValueKey(
                _reminders
                    .map((item) => '${item.id}:${item.completed}')
                    .join('|'),
              ),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (upcoming.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_available_outlined,
                            size: 34,
                            color: AppTheme.textSecondary(context),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.farmReminderEmptyTitle,
                            style: TextStyle(
                              color: AppTheme.textPrimary(context),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.farmReminderEmptyBody,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.textSecondary(context),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  for (final reminder in upcoming.take(
                    _showAllReminders ? upcoming.length : 2,
                  ))
                    _reminderTile(context, l10n, reminder),
                if (upcoming.length > 2)
                  Align(
                    alignment: AlignmentDirectional.center,
                    child: TextButton.icon(
                      onPressed: () => setState(
                        () => _showAllReminders = !_showAllReminders,
                      ),
                      icon: Icon(
                        _showAllReminders
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                      ),
                      label: Text(
                        _showAllReminders
                            ? l10n.commonCancel
                            : '${l10n.commonMore} (${upcoming.length - 2})',
                      ),
                    ),
                  ),
                if (completed.isNotEmpty)
                  ExpansionTile(
                    initiallyExpanded: false,
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      '${l10n.farmReminderCompleted} (${completed.length})',
                      style: TextStyle(
                        color: AppTheme.textSecondary(context),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    children: completed
                        .map((item) => _reminderTile(context, l10n, item))
                        .toList(),
                  ),
              ],
            ),
          ),
          if (_reminders.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.farmReminderLocalOnly,
              style: TextStyle(
                color: AppTheme.textSecondary(context),
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _reminderTile(
    BuildContext context,
    AppLocalizations l10n,
    FarmReminder reminder,
  ) {
    final now = DateTime.now();
    final overdue = !reminder.completed && reminder.scheduledAt.isBefore(now);
    final due = DateFormat(
      'EEE, d MMM · h:mm a',
      Localizations.localeOf(context).toLanguageTag(),
    ).format(reminder.scheduledAt);
    final color = overdue
        ? AppTheme.alertRed
        : AppTheme.accentOnSurface(context);
    return Container(
      margin: const EdgeInsets.only(top: 7),
      padding: const EdgeInsets.fromLTRB(10, 9, 7, 9),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated(context),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Checkbox(
            value: reminder.completed,
            onChanged: (value) => _completeReminder(reminder, value ?? false),
            activeColor: AppTheme.accentOnSurface(context),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppTheme.textPrimary(context),
                    fontWeight: FontWeight.w700,
                    decoration: reminder.completed
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${reminder.crop.isEmpty ? l10n.farmReminderYourFarm : reminder.crop} · ${_categoryName(reminder.category, l10n)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppTheme.textSecondary(context),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      overdue
                          ? Icons.error_outline_rounded
                          : Icons.schedule_rounded,
                      size: 13,
                      color: color,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        overdue ? '${l10n.farmReminderOverdue} · $due' : due,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(
                      reminder.notificationsEnabled
                          ? Icons.notifications_active_outlined
                          : Icons.notifications_off_outlined,
                      size: 14,
                      color: AppTheme.textSecondary(context),
                    ),
                  ],
                ),
                if (reminder.remindOneDayBefore) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(
                        Icons.notifications_outlined,
                        size: 13,
                        color: AppTheme.textSecondary(context),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          l10n.farmReminderOneDayBefore,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppTheme.textSecondary(context),
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!reminder.completed)
                IconButton(
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 40,
                  ),
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.farmReminderEdit,
                  onPressed: () => _createReminder(existing: reminder),
                  icon: const Icon(Icons.edit_outlined, size: 19),
                ),
              IconButton(
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                visualDensity: VisualDensity.compact,
                tooltip: l10n.commonDelete,
                onPressed: () => _deleteReminder(reminder),
                icon: const Icon(Icons.delete_outline_rounded, size: 19),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLocationRequired(BuildContext context, AppLocalizations l10n) {
    final title = _needsAppSettings
        ? l10n.locationPermissionSettingsTitle
        : _needsGpsSettings
        ? l10n.locationServicesTitle
        : l10n.locationPermissionTitle;
    final message = _needsAppSettings
        ? l10n.locationPermissionSettingsMessage
        : _needsGpsSettings
        ? l10n.locationServicesMessage
        : l10n.locationPermissionMessage;
    return _surfaceCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.location_disabled_outlined,
            size: 34,
            color: AppTheme.soilGold,
          ),
          const SizedBox(height: 12),
          Text(title, style: _sectionTitle(context)),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(color: AppTheme.textSecondary(context)),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _isLoading ? null : () => _loadPlanner(),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l10n.locationTryAgain),
              ),
              if (_needsAppSettings || _needsGpsSettings)
                OutlinedButton.icon(
                  onPressed: _openRequiredSettings,
                  icon: const Icon(Icons.settings_outlined),
                  label: Text(
                    _needsGpsSettings
                        ? l10n.locationEnableGps
                        : l10n.locationOpenSettings,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHero(
    BuildContext context,
    AppLocalizations l10n,
    String location,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.deepGreen,
            AppTheme.forestGreen,
            AppTheme.tealAccent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.forestGreen.withValues(alpha: 0.20),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
            child: const Icon(
              Icons.agriculture_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.farmPlannerSubtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                    height: 1.25,
                  ),
                ),
                if (location.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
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
    AppLocalizations l10n,
    Map<String, dynamic> planner,
  ) {
    final weather = planner['weather'] is Map
        ? Map<String, dynamic>.from(planner['weather'] as Map)
        : const <String, dynamic>{};
    final current = weather['current'] is Map
        ? Map<String, dynamic>.from(weather['current'] as Map)
        : const <String, dynamic>{};
    final available = planner['weather_status'] == 'available';
    final temperature = current['temperature_c'];
    final condition = current['condition']?.toString() ?? '';
    final code = current['weather_code'] is num
        ? (current['weather_code'] as num).toInt()
        : int.tryParse(current['weather_code']?.toString() ?? '');
    final icon = code == null
        ? Icons.cloud_outlined
        : code >= 95
        ? Icons.thunderstorm_outlined
        : code >= 80
        ? Icons.cloudy_snowing
        : code >= 61
        ? Icons.water_drop_outlined
        : code >= 45
        ? Icons.cloud_outlined
        : Icons.wb_sunny_outlined;

    return _surfaceCard(
      context,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        children: [
          _iconBadge(
            context,
            available ? icon : Icons.cloud_outlined,
            AppTheme.accentOnSurface(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  weather['location']?.toString() ??
                      l10n.farmPlannerWeatherTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _sectionTitle(context),
                ),
                Text(
                  available && condition.isNotEmpty
                      ? condition
                      : l10n.dashboardWeatherSetup,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: AppTheme.textSecondary(context)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            available && temperature is num
                ? '${temperature.toStringAsFixed(0)}°C'
                : '—°C',
            style: TextStyle(
              color: AppTheme.textPrimary(context),
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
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
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.farmPlannerSelectCrop, style: _sectionTitle(context)),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: selected,
            isExpanded: true,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.eco_outlined),
            ),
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
              _iconBadge(
                context,
                Icons.calendar_month_rounded,
                AppTheme.tealAccent,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  l10n.farmPlannerCalendarTitle,
                  style: _sectionTitle(context),
                ),
              ),
              if (calendar['current_month_name'] != null)
                _smallPill(
                  context,
                  '${l10n.farmPlannerCurrentMonth}: ${calendar['current_month_name']}',
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            calendar['current_note']?.toString() ?? '',
            style: TextStyle(
              color: AppTheme.textPrimary(context),
              height: 1.48,
            ),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 380 ? 3 : 4;
              final gap = 8.0;
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppTheme.accentOnSurface(context)
                                .withValues(alpha: 0.11)
                          : AppTheme.surfaceElevated(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isCurrent
                            ? AppTheme.accentOnSurface(context)
                            : AppTheme.borderColor(context),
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
                          style: TextStyle(
                            color: AppTheme.textSecondary(context),
                            fontSize: 10,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 14),
          _noticeLine(
            context,
            Icons.info_outline_rounded,
            calendar['region_note']?.toString() ?? l10n.farmPlannerSeasonNote,
          ),
          const SizedBox(height: 12),
          _sourceLink(
            context,
            l10n,
            calendar['source_label']?.toString(),
            calendar['source_url']?.toString(),
          ),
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
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconBadge(context, Icons.search_rounded, AppTheme.soilGold),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  l10n.farmPlannerPestTitle,
                  style: _sectionTitle(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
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
                Text(
                  l10n.farmPlannerWeeklyCheck,
                  style: TextStyle(
                    color: AppTheme.textPrimary(context),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  guidance['weekly_check']?.toString() ?? '',
                  style: TextStyle(
                    color: AppTheme.textSecondary(context),
                    height: 1.4,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          for (final item in items) ...[
            const SizedBox(height: 14),
            Text(
              item['name']?.toString() ?? '',
              style: TextStyle(
                color: AppTheme.textPrimary(context),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            _pestDetail(
              context,
              l10n.farmPlannerSigns,
              item['signs']?.toString() ?? '',
              Icons.visibility_outlined,
            ),
            const SizedBox(height: 8),
            _pestDetail(
              context,
              l10n.farmPlannerWhatToDo,
              item['action']?.toString() ?? '',
              Icons.check_circle_outline_rounded,
            ),
          ],
          if (guidance['source_label'] != null) ...[
            const SizedBox(height: 14),
            _sourceLink(
              context,
              l10n,
              guidance['source_label']?.toString(),
              guidance['source_url']?.toString(),
            ),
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
          leading: _iconBadge(
            context,
            Icons.biotech_outlined,
            AppTheme.forestGreen,
          ),
          title: Text(
            l10n.farmPlannerLatestDiagnosis,
            style: _sectionTitle(context),
          ),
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
            MaterialPageRoute(
              builder: (_) => HistoryDetailsScreen(record: record!),
            ),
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
            Text(
              l10n.farmPlannerLoading,
              style: TextStyle(color: AppTheme.textSecondary(context)),
            ),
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
          Icon(
            Icons.eco_outlined,
            size: 34,
            color: AppTheme.accentOnSurface(context),
          ),
          const SizedBox(height: 10),
          Text(
            _planner?['notice']?.toString() ?? l10n.farmPlannerNoCrop,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _surfaceCard(
    BuildContext context, {
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
  }) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: AppTheme.surfaceCard(context),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppTheme.borderColor(context)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(
            alpha: AppTheme.isDark(context) ? 0.08 : 0.035,
          ),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: child,
  );

  Widget _iconBadge(BuildContext context, IconData icon, Color color) =>
      Container(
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
      style: TextStyle(
        color: AppTheme.accentOnSurface(context),
        fontSize: 10,
        fontWeight: FontWeight.w800,
      ),
    ),
  );

  Widget _noticeLine(BuildContext context, IconData icon, String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 17, color: AppTheme.textSecondary(context)),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          text,
          style: TextStyle(
            color: AppTheme.textSecondary(context),
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ),
    ],
  );

  Widget _sourceLink(
    BuildContext context,
    AppLocalizations l10n,
    String? label,
    String? url,
  ) {
    if (label == null || url == null) return const SizedBox.shrink();
    return Row(
      children: [
        Icon(
          Icons.menu_book_outlined,
          size: 16,
          color: AppTheme.accentOnSurface(context),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            '${l10n.farmPlannerSources}: $label',
            style: TextStyle(
              color: AppTheme.accentOnSurface(context),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _pestDetail(
    BuildContext context,
    String title,
    String body,
    IconData icon,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: AppTheme.accentOnSurface(context)),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: AppTheme.textPrimary(context),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              body,
              style: TextStyle(
                color: AppTheme.textSecondary(context),
                fontSize: 13,
                height: 1.4,
              ),
            ),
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
