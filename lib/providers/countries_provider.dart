import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/country_service.dart';
import '../services/storage_service.dart';

enum SortOption { nameAsc, nameDesc, populationDesc, populationAsc }

extension SortOptionLabel on SortOption {
  String get label => switch (this) {
        SortOption.nameAsc => 'Name (A → Z)',
        SortOption.nameDesc => 'Name (Z → A)',
        SortOption.populationDesc => 'Population (high → low)',
        SortOption.populationAsc => 'Population (low → high)',
      };
}

/// Holds the country list and the Explore screen state (search, region, sort).
class CountriesProvider extends ChangeNotifier {
  CountriesProvider({required CountryService service, required StorageService storage})
      : _service = service,
        _storage = storage;

  final CountryService _service;
  final StorageService _storage;

  /// A list younger than this is read from the cache instead of the API.
  static const Duration cacheDuration = Duration(hours: 24);

  List<Country> _countries = [];
  bool _isLoading = false;
  ApiException? _error;
  bool _fromCache = false;

  String _query = '';
  String? _region; // null = all regions
  SortOption _sort = SortOption.nameAsc;

  // ---------- Getters read by the UI ----------
  List<Country> get allCountries => List.unmodifiable(_countries);
  bool get isLoading => _isLoading;
  ApiException? get error => _error;
  bool get isFromCache => _fromCache;
  String get query => _query;
  String? get selectedRegion => _region;
  SortOption get sort => _sort;

  List<String> get regions {
    final set = _countries.map((c) => c.region).toSet().toList()..sort();
    return set;
  }

  /// The list actually shown: search + region filter + sort.
  List<Country> get visibleCountries {
    final q = _query.trim().toLowerCase();
    final result = _countries.where((c) {
      final matchesRegion = _region == null || c.region == _region;
      final matchesQuery = q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          (c.capital?.toLowerCase().contains(q) ?? false);
      return matchesRegion && matchesQuery;
    }).toList();

    switch (_sort) {
      case SortOption.nameAsc:
        result.sort((a, b) => a.name.compareTo(b.name));
      case SortOption.nameDesc:
        result.sort((a, b) => b.name.compareTo(a.name));
      case SortOption.populationDesc:
        result.sort((a, b) => b.population.compareTo(a.population));
      case SortOption.populationAsc:
        result.sort((a, b) => a.population.compareTo(b.population));
    }
    return result;
  }

  Country? countryByCode(String code) {
    for (final c in _countries) {
      if (c.code == code) return c;
    }
    return null;
  }

  // ---------- Actions ----------
  /// Called ONCE from main.dart when the provider is created, and by
  /// Retry / pull-to-refresh. [forceRefresh] skips the cache.
  Future<void> loadCountries({bool forceRefresh = false}) async {
    if (_isLoading) return; // avoid two loads at the same time
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (!forceRefresh) {
        final cached = await _storage.loadCachedCountries(maxAge: cacheDuration);
        if (cached != null && cached.isNotEmpty) {
          _countries = cached;
          _fromCache = true;
          return; // the finally block still runs
        }
      }
      _countries = await _service.fetchAllCountries();
      _fromCache = false;
      await _storage.saveCachedCountries(_countries);
    } on ApiException catch (e) {
      _error = e; // if we already had a list, we keep showing it
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setRegion(String? region) {
    _region = region;
    notifyListeners();
  }

  void setSort(SortOption option) {
    _sort = option;
    notifyListeners();
  }
}
