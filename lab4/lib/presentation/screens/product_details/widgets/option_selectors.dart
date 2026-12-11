import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../domain/entities/product_details.dart';

class ColorSelector extends StatelessWidget {
  const ColorSelector({
    super.key,
    required this.colors,
    required this.selectedId,
    required this.onSelected,
  });

  final List<ColorOption> colors;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      children: [
        for (final option in colors)
          Tooltip(
            message: option.name,
            child: Semantics(
              button: true,
              selected: option.id == selectedId,
              label: option.name,
              child: GestureDetector(
                onTap: () => onSelected(option.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 2,
                      color: option.id == selectedId
                          ? AppColors.primary
                          : Colors.transparent,
                    ),
                  ),
                  child: CircleAvatar(radius: 14, backgroundColor: parseHexColor(option.hex)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SizeSelector extends StatelessWidget {
  const SizeSelector({
    super.key,
    required this.sizes,
    required this.selected,
    required this.isAvailable,
    required this.onSelected,
  });

  final List<String> sizes;
  final String? selected;
  final bool Function(String size) isAvailable;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      children: [
        for (final size in sizes)
          _SizeChip(
            size: size,
            isSelected: size == selected,
            isAvailable: isAvailable(size),
            onTap: () => onSelected(size),
          ),
      ],
    );
  }
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.size,
    required this.isSelected,
    required this.isAvailable,
    required this.onTap,
  });

  final String size;
  final bool isSelected;
  final bool isAvailable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color background =
        isSelected ? AppColors.primary : AppColors.surface;
    final Color foreground = isSelected
        ? Colors.white
        : (isAvailable ? AppColors.primary : AppColors.grey);

    return Tooltip(
      message: isAvailable ? 'Size $size' : 'Size $size is out of stock',
      child: GestureDetector(
        onTap: isAvailable ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: Text(
            size,
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.w600,
              decoration: isAvailable ? null : TextDecoration.lineThrough,
            ),
          ),
        ),
      ),
    );
  }
}
