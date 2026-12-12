import 'package:flutter/material.dart';

import '../services/api_exception.dart';

/// Full-screen error with a clear message and a Retry button (DH-03).
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  IconData get _icon => switch (error.type) {
        ApiErrorType.noInternet || ApiErrorType.timeout => Icons.wifi_off,
        ApiErrorType.invalidKey => Icons.key_off,
        ApiErrorType.quotaReached => Icons.hourglass_bottom,
        ApiErrorType.emptyResult => Icons.search_off,
        _ => Icons.cloud_off,
      };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_icon, size: 64, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(error.message, textAlign: TextAlign.center),
            if (error.canRetry) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
