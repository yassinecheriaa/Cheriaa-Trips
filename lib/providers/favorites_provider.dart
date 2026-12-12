import 'package:flutter/foundation.dart';

import '../services/storage_service.dart';

/// Favorite countries, stored as alpha-2 codes.
/// Explore, Detail and My Trips all listen to this ONE provider, so a toggle
/// anywhere is visible everywhere instantly (SM-03).
class FavoritesProvider extends ChangeNotifier {
  FavoritesProvider(this._storage);

  final StorageService _storage;
  Set<String> _codes = {};

  Set<String> get codes => Set.unmodifiable(_codes);
  bool isFavorite(String code) => _codes.contains(code);

  Future<void> load() async {
    _codes = await _storage.loadFavorites();
    notifyListeners();
  }

  Future<void> toggle(String code) async {
    if (!_codes.remove(code)) _codes.add(code);
    notifyListeners(); // UI updates first...
    await _storage.saveFavorites(_codes); // ...then we save
  }
}
