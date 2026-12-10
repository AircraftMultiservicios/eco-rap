import 'package:shared_preferences/shared_preferences.dart';

class PreferencesStorage {
  PreferencesStorage._();
  static final PreferencesStorage instance = PreferencesStorage._();

  static const _kOnboardingSeen = 'onboarding_seen';
  static const _kLastLat = 'last_lat';
  static const _kLastLng = 'last_lng';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<bool> hasSeenOnboarding() async =>
      (await _prefs).getBool(_kOnboardingSeen) ?? false;

  Future<void> setOnboardingSeen() async =>
      (await _prefs).setBool(_kOnboardingSeen, true);

  Future<void> saveLastLocation(double lat, double lng) async {
    final p = await _prefs;
    await p.setDouble(_kLastLat, lat);
    await p.setDouble(_kLastLng, lng);
  }

  Future<(double, double)?> getLastLocation() async {
    final p = await _prefs;
    final lat = p.getDouble(_kLastLat);
    final lng = p.getDouble(_kLastLng);
    if (lat == null || lng == null) return null;
    return (lat, lng);
  }

  Future<void> clearAll() async => (await _prefs).clear();
}