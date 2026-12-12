import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/currency_service.dart';

/// Converts an amount from a major currency into the country's currency
/// with Frankfurter (second API, DH-05).
class CurrencyConverter extends StatefulWidget {
  const CurrencyConverter({super.key, required this.country});

  final Country country;

  @override
  State<CurrencyConverter> createState() => _CurrencyConverterState();
}

class _CurrencyConverterState extends State<CurrencyConverter> {
  static const _baseChoices = ['EUR', 'USD', 'GBP'];

  final _amountController = TextEditingController(text: '100');
  late String _base;
  Future<double>? _rateFuture;

  String? get _target => widget.country.currencyCode;

  @override
  void initState() {
    super.initState();
    // If the country already uses EUR, converting EUR -> EUR is useless.
    _base = _target == 'EUR' ? 'USD' : 'EUR';
    _loadRate();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _loadRate() {
    final target = _target;
    if (target == null) return;
    _rateFuture = context.read<CurrencyService>().fetchRate(from: _base, to: target);
  }

  void _reloadRate() => setState(_loadRate);

  @override
  Widget build(BuildContext context) {
    final target = _target;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Currency converter', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            if (target == null)
              const Text('No currency information for this country.')
            else ...[
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        border: OutlineInputBorder(),
                      ),
                      // Only the result text changes: no new HTTP request.
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _base,
                    items: [
                      for (final c in _baseChoices)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (value) {
                      if (value == null || value == _base) return;
                      _base = value;
                      _reloadRate(); // a new base needs a new rate
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FutureBuilder<double>(
                future: _rateFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const LinearProgressIndicator();
                  }
                  if (snapshot.hasError) {
                    final error = snapshot.error;
                    if (error is ApiException && !error.canRetry) {
                      // e.g. TND: a clear message, no crash, no useless retry.
                      return Text(error.message,
                          style: TextStyle(color: Theme.of(context).colorScheme.error));
                    }
                    return Row(
                      children: [
                        Expanded(
                          child: Text(error is ApiException
                              ? error.message
                              : 'Could not load the exchange rate.'),
                        ),
                        TextButton.icon(
                          onPressed: _reloadRate,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    );
                  }
                  final rate = snapshot.data!;
                  final amount = double.tryParse(
                      _amountController.text.replaceAll(',', '.'));
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        amount == null
                            ? 'Enter a valid amount'
                            : '${amount.toStringAsFixed(2)} $_base = '
                                '${(amount * rate).toStringAsFixed(2)} $target',
                        style: textTheme.titleLarge,
                      ),
                      Text('1 $_base = ${rate.toStringAsFixed(4)} $target',
                          style: textTheme.bodySmall),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
