import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/trips_provider.dart';
import '../utils/format.dart';
import '../widgets/country_flag.dart';

/// Create a trip (from a Country) or edit an existing one (from a Trip).
class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.country, this.existing})
      : assert(country != null || existing != null);

  final Country? country;
  final Trip? existing;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  late final TextEditingController _notesController;
  DateTimeRange? _dates;

  bool get _isEditing => widget.existing != null;
  String get _countryName => widget.existing?.countryName ?? widget.country!.name;
  String get _flagUrl => widget.existing?.flagUrl ?? widget.country!.flagUrl;

  @override
  void initState() {
    super.initState();
    final trip = widget.existing;
    _notesController = TextEditingController(text: trip?.notes ?? '');
    if (trip != null) {
      _dates = DateTimeRange(start: trip.startDate, end: trip.endDate);
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: _dates != null && _dates!.start.isBefore(today) ? _dates!.start : today,
      lastDate: DateTime(now.year + 3),
      initialDateRange: _dates,
    );
    if (picked != null) setState(() => _dates = picked);
  }

  Future<void> _save() async {
    final dates = _dates;
    if (dates == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose the dates of your trip.')),
      );
      return;
    }
    final trips = context.read<TripsProvider>();
    final notes = _notesController.text.trim();

    if (_isEditing) {
      await trips.updateTrip(widget.existing!
          .copyWith(startDate: dates.start, endDate: dates.end, notes: notes));
    } else {
      final c = widget.country!;
      await trips.addTrip(Trip(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        countryCode: c.code,
        countryName: c.name,
        flagUrl: c.flagUrl,
        startDate: dates.start,
        endDate: dates.end,
        notes: notes,
      ));
    }
    if (!mounted) return; // the screen may have been closed during the await
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Trip to $_countryName saved.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final dates = _dates;
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit trip' : 'Plan a trip')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: SizedBox(
              width: 56,
              height: 38,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: CountryFlag(url: _flagUrl),
              ),
            ),
            title: const Text('Destination'),
            subtitle: Text(_countryName,
                style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickDates,
            icon: const Icon(Icons.date_range),
            label: Text(dates == null
                ? 'Choose dates'
                : '${formatDate(dates.start)} → ${formatDate(dates.end)}'
                    '  (${dates.duration.inDays + 1} days)'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Notes',
              hintText: 'Places to visit, hotel, things to pack...',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: Text(_isEditing ? 'Save changes' : 'Save trip'),
          ),
        ],
      ),
    );
  }
}
