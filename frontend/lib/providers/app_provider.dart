import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../models/diagnostic_models.dart';

class AppProvider extends ChangeNotifier {
  final StorageService storageService;
  late final ApiService apiService;
  late final AuthService authService;

  Locale _currentLocale = const Locale('en');
  bool _isDarkMode = false;
  bool _isServerOnline = false;
  bool _isLoadingHistory = false;
  List<DiagnosisRecordModel> _history = [];
  Map<String, String> _profile = {};
  Map<String, dynamic>? _currentUser;
  bool _isAuthenticated = false;
  bool _isAuthenticating = false;
  bool _isDisposed = false;
  int _currentNavIndex = 0;

  AppProvider({
    required this.storageService,
    ApiService? apiService,
    AuthService? authService,
  }) {
    this.apiService =
        apiService ??
        authService?.apiService ??
        ApiService(baseUrl: storageService.getBaseUrl());
    this.authService = authService ?? AuthService(apiService: this.apiService);
    _currentLocale = Locale(storageService.getLanguage());
    _isDarkMode = storageService.isDarkMode();
    _profile = storageService.getProfile();
    _history = storageService.getCachedHistory();
    checkConnection();
  }

  Locale get currentLocale => _currentLocale;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  bool get isServerOnline => _isServerOnline;
  bool get isLoadingHistory => _isLoadingHistory;
  List<DiagnosisRecordModel> get history => _history;
  int get unseenHistoryCount => _history.where((item) => !item.isViewed).length;
  bool get hasUnseenHistory => unseenHistoryCount > 0;
  Map<String, String> get profile => _profile;
  String get baseUrl => apiService.baseUrl;
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  bool get isAuthenticating => _isAuthenticating;
  int get currentNavIndex => _currentNavIndex;

  void setNavIndex(int index) {
    if (_currentNavIndex != index) {
      _currentNavIndex = index;
      if (index == 3) {
        markHistoryAsViewed();
      }
      notifyListeners();
    }
  }

  Future<void> setLocale(String langCode) async {
    if (_currentLocale.languageCode != langCode) {
      _currentLocale = Locale(langCode);
      await storageService.setLanguage(langCode);
      notifyListeners();
    }
  }

  Future<bool> restoreAuthSession() async {
    final user = await authService.restoreSession();
    _currentUser = user;
    _isAuthenticated = user != null;
    notifyListeners();
    return _isAuthenticated;
  }

  Future<void> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    if (_isAuthenticating) return;
    _isAuthenticating = true;
    notifyListeners();
    try {
      _currentUser = await authService.login(
        email: email.trim(),
        password: password,
        rememberMe: rememberMe,
      );
      _isAuthenticated = true;
    } finally {
      _isAuthenticating = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> register(Map<String, String> values) async {
    if (_isAuthenticating) {
      throw StateError('An authentication request is already in progress.');
    }
    _isAuthenticating = true;
    notifyListeners();
    try {
      return await authService.register(values);
    } finally {
      _isAuthenticating = false;
      notifyListeners();
    }
  }

  Future<void> updateFarmerProfile(Map<String, Object?> values) async {
    final updated = await authService.updateProfile(values);
    _currentUser = updated;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await authService.logout();
    } finally {
      _currentUser = null;
      _isAuthenticated = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    authService.dispose();
    super.dispose();
  }

  void toggleTheme(bool isDark) async {
    _isDarkMode = isDark;
    await storageService.setDarkMode(isDark);
    notifyListeners();
  }

  Future<bool> setBaseUrl(String newUrl) async {
    apiService.updateBaseUrl(newUrl);
    await storageService.setBaseUrl(apiService.baseUrl);
    return checkConnection();
  }

  Future<bool> checkConnection() async {
    final status = await apiService.checkHealth();
    if (_isDisposed) return status;
    _isServerOnline = status;
    notifyListeners();
    return status;
  }

  Future<void> fetchHistory({String? crop}) async {
    _isLoadingHistory = true;
    notifyListeners();

    try {
      final records = await apiService.getHistory(crop: crop);
      final viewedIds = storageService.getViewedHistoryIds();
      _history = records.map((r) {
        final isViewed =
            r.isViewed ||
            viewedIds.contains(r.sampleId) ||
            viewedIds.contains(r.id.toString());
        return r.copyWith(isViewed: isViewed);
      }).toList();
      await storageService.cacheHistory(_history);
    } catch (_) {
      // Keep cached records on network failure
      _history = storageService.getCachedHistory();
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  Future<void> markHistoryAsViewed() async {
    if (!hasUnseenHistory) return;
    final unseenIds = <String>{};
    for (final r in _history) {
      if (!r.isViewed) {
        if (r.sampleId.isNotEmpty) unseenIds.add(r.sampleId);
        if (r.id > 0) unseenIds.add(r.id.toString());
      }
    }
    if (unseenIds.isNotEmpty) {
      await storageService.markRecordIdsAsViewed(unseenIds);
    }
    _history = _history.map((r) => r.copyWith(isViewed: true)).toList();
    await storageService.cacheHistory(_history);
    notifyListeners();

    try {
      await apiService.markAllHistoryViewed();
    } catch (_) {}
  }

  void addDiagnosisRecord(DiagnosisRecordModel record) {
    _history.insert(0, record.copyWith(isViewed: false));
    storageService.cacheHistory(_history);
    notifyListeners();
  }

  Future<bool> deleteRecord(int id) async {
    try {
      final ok = await apiService.deleteHistoryRecord(id);
      if (ok) {
        _history.removeWhere((item) => item.id == id);
        await storageService.cacheHistory(_history);
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<DiagnosisRecordModel?> renameRecord(
    String sampleId,
    String customName,
  ) async {
    try {
      final updated = await apiService.renameHistoryRecord(
        sampleId,
        customName,
      );
      if (updated != null) {
        final idx = _history.indexWhere((item) => item.sampleId == sampleId);
        if (idx != -1) {
          _history[idx] = updated;
        }
        await storageService.cacheHistory(_history);
        notifyListeners();
        return updated;
      }
    } catch (_) {}
    return null;
  }

  Future<void> updateProfile(Map<String, String> newProfile) async {
    _profile = newProfile;
    await storageService.saveProfile(newProfile);
    notifyListeners();
  }
}
