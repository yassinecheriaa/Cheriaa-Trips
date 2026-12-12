import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// A flag image with a placeholder while loading and an icon if it fails.
///
/// On Flutter web, flags.restcountries.com sends no CORS header, so the
/// image can't be downloaded by Flutter. On web we load the same flag from
/// flagcdn.com, which allows CORS. On mobile/desktop we keep the API's URL.
class CountryFlag extends StatelessWidget {
  const CountryFlag({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  /// ".../tn.png" -> "tn"
  static final _codeInUrl = RegExp(r'/([a-zA-Z]{2})\.png$');

  String get _displayUrl {
    if (!kIsWeb) return url;
    final match = _codeInUrl.firstMatch(url);
    if (match == null) return url;
    return 'https://flagcdn.com/w320/${match.group(1)!.toLowerCase()}.png';
  }

  @override
  Widget build(BuildContext context) {
    final background = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Image.network(
      _displayUrl,
      fit: fit,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : ColoredBox(color: background),
      errorBuilder: (context, error, stack) => ColoredBox(
        color: background,
        child: const Center(child: Icon(Icons.flag_outlined)),
      ),
    );
  }
}