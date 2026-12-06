import 'package:shared_preferences/shared_preferences.dart';

enum AppStartDestination { welcome, accountSetup, home }

class LocalSessionStorage {
  LocalSessionStorage._();

  static final instance = LocalSessionStorage._();

  static const _loggedInKey = 'loggedIn';
  static const _setupCompletedKey = 'setupCompleted';
  static const _emailKey = 'email';
  static const _nameKey = 'name';

  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  Future<AppStartDestination> getStartDestination() async {
    if (await _preferences.getBool(_setupCompletedKey) ?? false) {
      return AppStartDestination.home;
    }
    if (await _preferences.getBool(_loggedInKey) ?? false) {
      return AppStartDestination.accountSetup;
    }
    return AppStartDestination.welcome;
  }

  Future<void> markLoggedIn(String email) async {
    await _preferences.setString(_emailKey, email);
    await _preferences.setBool(_loggedInKey, true);
  }

  Future<void> saveName(String name) => _preferences.setString(_nameKey, name);

  Future<void> completeSetup(String name) async {
    await saveName(name);
    await _preferences.setBool(_loggedInKey, true);
    await _preferences.setBool(_setupCompletedKey, true);
  }
}
