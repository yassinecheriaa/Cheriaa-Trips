import 'package:flutter/foundation.dart';

import '../models/trip.dart';
import '../services/storage_service.dart';

class TripsProvider extends ChangeNotifier {
  TripsProvider(this._storage);

  final StorageService _storage;
  List<Trip> _trips = [];

  /// Trips sorted by start date (next trip first).
  List<Trip> get trips {
    final sorted = [..._trips]..sort((a, b) => a.startDate.compareTo(b.startDate));
    return sorted;
  }

  Future<void> load() async {
    _trips = await _storage.loadTrips();
    notifyListeners();
  }

  Future<void> addTrip(Trip trip) async {
    _trips.add(trip);
    await _saveAndNotify();
  }

  Future<void> updateTrip(Trip trip) async {
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index == -1) return;
    _trips[index] = trip;
    await _saveAndNotify();
  }

  Future<void> removeTrip(String id) async {
    _trips.removeWhere((t) => t.id == id);
    await _saveAndNotify();
  }

  Future<void> _saveAndNotify() async {
    notifyListeners();
    await _storage.saveTrips(_trips);
  }
}
