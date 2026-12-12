import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/countries_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';
import '../widgets/region_filter_bar.dart';
import 'detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(Country country) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CountriesProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
                title: Row(
          children: [
            Image.asset('assets/logo.png', height: 32),
            const SizedBox(width: 10),
            const Text('Cheriaa Trips'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle dark mode',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () =>
                context.read<ThemeProvider>().toggle(currentlyDark: isDark),
          ),
          PopupMenuButton<SortOption>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort),
            initialValue: provider.sort,
            onSelected: provider.setSort,
            itemBuilder: (_) => [
              for (final option in SortOption.values)
                PopupMenuItem(value: option, child: Text(option.label)),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // ---- Search bar (MS-02): filters on every keystroke ----
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _searchController,
              onChanged: provider.setQuery,
              decoration: InputDecoration(
                hintText: 'Search a country or a capital',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: provider.query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          provider.setQuery('');
                        },
                      ),
              ),
            ),
          ),
          // ---- Region filter (MS-03) ----
          if (provider.regions.isNotEmpty)
            RegionFilterBar(
              regions: provider.regions,
              selected: provider.selectedRegion,
              onSelected: provider.setRegion,
            ),
          // ---- Refresh failed but we still have a list: small banner ----
          if (provider.error != null && provider.allCountries.isNotEmpty)
            MaterialBanner(
              content: Text(provider.error!.message),
              actions: [
                TextButton(
                  onPressed: () => provider.loadCountries(forceRefresh: true),
                  child: const Text('Retry'),
                ),
              ],
            ),
          Expanded(child: _buildContent(provider)),
        ],
      ),
    );
  }

  Widget _buildContent(CountriesProvider provider) {
    // 1. First load: spinner (DH-04)
    if (provider.isLoading && provider.allCountries.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    // 2. First load failed: error + Retry (DH-03)
    if (provider.error != null && provider.allCountries.isEmpty) {
      return ErrorView(
        error: provider.error!,
        onRetry: () => provider.loadCountries(forceRefresh: true),
      );
    }

    final countries = provider.visibleCountries;

    // 3. Pull to refresh (MS-04). The child must always be scrollable,
    //    even when empty, otherwise you can't pull.
    return RefreshIndicator(
      onRefresh: () => provider.loadCountries(forceRefresh: true),
      child: countries.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                Icon(Icons.search_off, size: 56),
                SizedBox(height: 12),
                Center(child: Text('No country matches your search.')),
              ],
            )
          : GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220, // 2 columns on a phone, more on web
                childAspectRatio: 0.95,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: countries.length,
              itemBuilder: (context, i) => CountryCard(
                key: ValueKey(countries[i].code),
                country: countries[i],
                onTap: () => _openDetail(countries[i]),
              ),
            ),
    );
  }
}
