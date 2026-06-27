// App-wide state: session (auth), theme, and a data-refresh bus that mirrors
// react-query's invalidateQueries — screens listen and reload when it ticks.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  final ApiClient api;
  final SharedPreferences prefs;

  AppState(this.api, this.prefs) {
    final stored = prefs.getString(_themeKey);
    _theme = stored == 'dark'
        ? ThemeMode.dark
        : stored == 'light'
            ? ThemeMode.light
            : ThemeMode.system;
  }

  static const _themeKey = 'finance-theme';

  // ---- session ----
  Me? me;
  bool sessionLoading = true;

  bool get isAuthenticated => me != null;

  Future<void> loadSession() async {
    sessionLoading = true;
    notifyListeners();
    try {
      me = await api.getSession();
    } catch (_) {
      me = null;
    }
    sessionLoading = false;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    await api.signInEmail(email, password);
    me = await api.getSession();
    bumpData();
    notifyListeners();
  }

  Future<void> signUp(String name, String email, String password) async {
    await api.signUpEmail(name, email, password);
    me = await api.getSession();
    bumpData();
    notifyListeners();
  }

  Future<void> signOut() async {
    await api.signOut();
    await api.clearCookies();
    me = null;
    bumpData();
    notifyListeners();
  }

  /// Refresh the cached profile (after settings save).
  Future<void> refreshMe() async {
    me = await api.meGet();
    notifyListeners();
  }

  // ---- theme ----
  ThemeMode _theme = ThemeMode.system;
  ThemeMode get themeMode => _theme;

  /// Resolve to a concrete light/dark for the toggle button label.
  bool isDark(BuildContext context) {
    if (_theme == ThemeMode.system) {
      return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    }
    return _theme == ThemeMode.dark;
  }

  void toggleTheme(BuildContext context) {
    final next = isDark(context) ? ThemeMode.light : ThemeMode.dark;
    _theme = next;
    prefs.setString(_themeKey, next == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  // ---- bottom-nav / sidebar selected tab (shared so screens can navigate) ----
  int _tab = 0;
  int get tab => _tab;
  void goToTab(int i) {
    if (i == _tab) return;
    _tab = i;
    notifyListeners();
  }

  // ---- data refresh bus (≈ queryClient.invalidateQueries) ----
  int _dataVersion = 0;
  int get dataVersion => _dataVersion;
  void bumpData() {
    _dataVersion++;
    notifyListeners();
  }

  /// For pull-to-refresh: invalidate all loaders and keep the spinner up
  /// briefly so the refetch is visible.
  Future<void> pullRefresh() async {
    bumpData();
    await Future.delayed(const Duration(milliseconds: 600));
  }
}
