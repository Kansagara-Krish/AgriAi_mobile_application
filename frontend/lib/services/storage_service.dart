import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/diagnostic_models.dart';

class StorageService {
  static const String keyLanguage = 'pref_lang';
  static const String keyDarkMode = 'pref_dark_mode';
  static const String keyBaseUrl = 'pref_base_url';
  static const String keyProfile = 'pref_farmer_profile';
  static const String keyCachedHistory = 'cache_diagnoses';
  static const String keyOfflineDemoUser = 'offline_demo_user';
  static const String keyViewedHistoryIds = 'pref_viewed_history_ids';

  static String get defaultBaseUrl =>
      kIsWeb ? 'http://127.0.0.1:8000/api' : 'http://10.0.2.2:8000/api';

  SharedPreferences? _prefs;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      // In-memory fallback if platform channel unavailable
      _prefs = null;
    }
  }

  String getLanguage() {
    return _prefs?.getString(keyLanguage) ?? 'en';
  }

  Future<void> setLanguage(String lang) async {
    await _prefs?.setString(keyLanguage, lang);
  }

  bool isDarkMode() {
    return _prefs?.getBool(keyDarkMode) ?? false;
  }

  Future<void> setDarkMode(bool isDark) async {
    await _prefs?.setBool(keyDarkMode, isDark);
  }

  String getBaseUrl() {
    final raw = _prefs?.getString(keyBaseUrl);
    if (raw == null || raw.trim().isEmpty) {
      return defaultBaseUrl;
    }
    // On web, 10.0.2.2 is an unroutable Android emulator IP that causes a TimeoutException
    if (kIsWeb && raw.contains('10.0.2.2')) {
      final sanitized = raw.replaceAll('10.0.2.2', '127.0.0.1');
      _prefs?.setString(keyBaseUrl, sanitized);
      return sanitized;
    }
    return raw;
  }

  Future<void> setBaseUrl(String url) async {
    await _prefs?.setString(keyBaseUrl, url);
  }

  Map<String, String> getProfile() {
    final raw = _prefs?.getString(keyProfile);
    if (raw != null) {
      try {
        final map = json.decode(raw) as Map<String, dynamic>;
        return map.map((k, v) => MapEntry(k, v.toString()));
      } catch (_) {}
    }
    return {
      'name': 'Rameshbhai Patel',
      'location': 'Anand, Gujarat',
      'acreage': '12.5',
      'primary_crop': 'Guava',
    };
  }

  Future<void> saveProfile(Map<String, String> profile) async {
    await _prefs?.setString(keyProfile, json.encode(profile));
  }

  Map<String, dynamic>? getOfflineDemoUser() {
    final raw = _prefs?.getString(keyOfflineDemoUser);
    if (raw == null) return null;
    try {
      return json.decode(raw) as Map<String, dynamic>;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> saveOfflineDemoUser(Map<String, dynamic> user) async {
    await _prefs?.setString(keyOfflineDemoUser, json.encode(user));
  }

  Future<void> clearOfflineDemoUser() async {
    await _prefs?.remove(keyOfflineDemoUser);
  }

  Set<String> getViewedHistoryIds() {
    final list = _prefs?.getStringList(keyViewedHistoryIds);
    return list?.toSet() ?? <String>{};
  }

  Future<void> markRecordIdsAsViewed(Iterable<String> ids) async {
    final set = getViewedHistoryIds();
    set.addAll(ids);
    await _prefs?.setStringList(keyViewedHistoryIds, set.toList());
  }

  Future<void> markRecordIdAsViewed(String id) async {
    await markRecordIdsAsViewed([id]);
  }

  bool isRecordViewed(String id) {
    return getViewedHistoryIds().contains(id);
  }

  List<DiagnosisRecordModel> getCachedHistory() {
    final raw = _prefs?.getString(keyCachedHistory);
    final viewedIds = getViewedHistoryIds();
    if (raw != null) {
      try {
        final list = json.decode(raw) as List<dynamic>;
        return list
            .map(
              (e) {
                final model = DiagnosisRecordModel.fromJson(e as Map<String, dynamic>);
                final isViewed = model.isViewed ||
                    viewedIds.contains(model.sampleId) ||
                    viewedIds.contains(model.id.toString());
                return model.copyWith(isViewed: isViewed);
              },
            )
            .toList();
      } catch (_) {}
    }
    return [];
  }

  Future<void> cacheHistory(List<DiagnosisRecordModel> records) async {
    try {
      final list = records
          .take(30)
          .map(
            (r) => {
              'id': r.id,
              'sample_id': r.sampleId,
              'timestamp': r.timestamp,
              'crop': r.crop,
              'diagnosis_type': r.diagnosisType,
              'is_paired_sample': r.isPairedSample,
              'leaf_disease': r.leafDisease,
              'leaf_confidence': r.leafConfidence,
              'gradcam_filename': r.gradcamFilename,
              'soil_status': r.soilStatus,
              'soil_confidence': r.soilConfidence,
              'overall_risk_level': r.overallRiskLevel,
              'agronomic_summary': r.agronomicSummary,
              'report_pdf_filename': r.reportPdfFilename,
              'is_viewed': r.isViewed,
            },
          )
          .toList();
      await _prefs?.setString(keyCachedHistory, json.encode(list));
    } catch (_) {}
  }
}
