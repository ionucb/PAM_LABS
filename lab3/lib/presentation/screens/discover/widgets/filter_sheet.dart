import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../logic/catalog/catalog_filters.dart';

typedef FilterSheetResult = ({PriceRange priceRange, SortOption sort});

/// Bottom sheet pentru filtrare dupa pret si sortare.
class FilterSheet extends StatefulWidget {
  const FilterSheet({
    super.key,
    required this.initialPriceRange,
    required this.initialSort,
  });

  final PriceRange initialPriceRange;
  final SortOption initialSort;

  static Future<FilterSheetResult?> show(
    BuildContext context, {
    required PriceRange priceRange,
    required SortOption sort,
  }) {
    return showModalBottomSheet<FilterSheetResult>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) =>
          FilterSheet(initialPriceRange: priceRange, initialSort: sort),
    );
  }

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late PriceRange _priceRange = widget.initialPriceRange;
  late SortOption _sort = widget.initialSort;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),
            const _Label('Price'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final range in PriceRange.values)
                  ChoiceChip(
                    label: Text(range.label),
                    selected: range == _priceRange,
                    onSelected: (_) => setState(() => _priceRange = range),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const _Label('Sort by'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in SortOption.values)
                  ChoiceChip(
                    label: Text(option.label),
                    selected: option == _sort,
                    onSelected: (_) => setState(() => _sort = option),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() {
                      _priceRange = PriceRange.all;
                      _sort = SortOption.recommended;
                    }),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48)),
                    child: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context)
                        .pop((priceRange: _priceRange, sort: _sort)),
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48)),
                    child: const Text('Apply'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
