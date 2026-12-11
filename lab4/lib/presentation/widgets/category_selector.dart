import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';
import '../../domain/entities/category.dart';

/// Rand orizontal cu categoriile (iconite rotunde) din JSON.
/// Folosit atat pe Home, cat si pe Discover (cu optiunea "All").
class CategorySelector extends StatelessWidget {
  const CategorySelector({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
    this.showAllOption = false,
  });

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String?> onSelected;
  final bool showAllOption;

  @override
  Widget build(BuildContext context) {
    final items = <_CategoryItemData>[
      if (showAllOption) const _CategoryItemData(id: null, name: 'All'),
      for (final c in categories)
        _CategoryItemData(id: c.id, name: c.name, iconUrl: c.iconUrl),
    ];

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 18),
        itemBuilder: (context, index) {
          final item = items[index];
          return _CategoryItem(
            data: item,
            isSelected: item.id == selectedId,
            onTap: () => onSelected(item.id),
          );
        },
      ),
    );
  }
}

class _CategoryItemData {
  const _CategoryItemData({required this.id, required this.name, this.iconUrl});

  final String? id;
  final String name;
  final String? iconUrl;
}

class _CategoryItem extends StatelessWidget {
  const _CategoryItem({
    required this.data,
    required this.isSelected,
    required this.onTap,
  });

  final _CategoryItemData data;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final iconColor = isSelected ? Colors.white : AppColors.grey;
    final url = data.iconUrl;
    final Widget icon = url == null || url.isEmpty
        ? Icon(Icons.apps_rounded, color: iconColor)
        : SvgPicture.network(
            url,
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            placeholderBuilder: (_) =>
                Icon(Icons.category_outlined, color: iconColor, size: 22),
          );

    return Semantics(
      button: true,
      selected: isSelected,
      label: data.name,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.primary : AppColors.surface,
              ),
              alignment: Alignment.center,
              child: icon,
            ),
            const SizedBox(height: 8),
            Text(
              data.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected ? AppColors.primary : AppColors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
