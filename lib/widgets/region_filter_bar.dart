import 'package:flutter/material.dart';

/// A horizontal row of chips: "All" + one chip per region (MS-03).
class RegionFilterBar extends StatelessWidget {
  const RegionFilterBar({
    super.key,
    required this.regions,
    required this.selected,
    required this.onSelected,
  });

  final List<String> regions;
  final String? selected; // null = All
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _chip('All', selected == null, () => onSelected(null)),
          for (final region in regions)
            _chip(region, selected == region, () => onSelected(region)),
        ],
      ),
    );
  }

  Widget _chip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
