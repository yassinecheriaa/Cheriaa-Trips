import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/country.dart';
import '../models/trip.dart';

/// Everything saved on the device goes through this class
/// (favorites, trips, theme, and a cache of the country list).
class StorageService {
  static const _favoritesKey = 'favorites';
  static const _tripsKey = 'trips';
  static const _darkModeKey = 'dark_mode';
  static const _countriesCacheKey = 'countries_cache';
  static const _countriesCacheTimeKey = 'countries_cache_time';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // ---------- Favorites: a list of alpha-2 codes ----------
  Future<Set<String>> loadFavorites() async {
    final prefs = await _prefs;
    return (prefs.getStringList(_favoritesKey) ?? []).toSet();
  }

  Future<void> saveFavorites(Set<String> codes) async {
    final prefs = await _prefs;
    await prefs.setStringList(_favoritesKey, codes.toList());
  }

  // ---------- Trips: one JSON string ----------
  Future<List<Trip>> loadTrips() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_tripsKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => Trip.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return []; // corrupted data: start again rather than crash
    }
  }

  Future<void> saveTrips(List<Trip> trips) async {
    final prefs = await _prefs;
    await prefs.setString(
        _tripsKey, jsonEncode(trips.map((t) => t.toJson()).toList()));
  }

  // ---------- Theme ----------
  Future<bool?> loadDarkMode() async => (await _prefs).getBool(_darkModeKey);

  Future<void> saveDarkMode(bool isDark) async =>
      (await _prefs).setBool(_darkModeKey, isDark);

  // ---------- Country list cache (saves our 1,000 requests/month) ----------
  /// Returns the cached list if it is younger than [maxAge], otherwise null.
  Future<List<Country>?> loadCachedCountries({required Duration maxAge}) async {
    final prefs = await _prefs;
    final raw = prefs.getString(_countriesCacheKey);
    final savedAt = prefs.getInt(_countriesCacheTimeKey);
    if (raw == null || savedAt == null) return null;

    final age = DateTime.now()
        .difference(DateTime.fromMillisecondsSinceEpoch(savedAt));
    if (age > maxAge) return null;

    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => Country.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCachedCountries(List<Country> countries) async {
    final prefs = await _prefs;
    await prefs.setString(_countriesCacheKey,
        jsonEncode(countries.map((c) => c.toJson()).toList()));
    await prefs.setInt(
        _countriesCacheTimeKey, DateTime.now().millisecondsSinceEpoch);
  }
}
