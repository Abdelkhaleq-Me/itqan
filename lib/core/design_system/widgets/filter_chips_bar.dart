import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';

class FilterChipItem {
  final String id;
  final String label;
  final int? count;
  final IconData? icon;

  const FilterChipItem({
    required this.id,
    required this.label,
    this.count,
    this.icon,
  });
}

/// Horizontal scrollable bar of single-selection filter chips.
class FilterChipsBar extends StatelessWidget {
  final List<FilterChipItem> items;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final EdgeInsetsGeometry padding;

  const FilterChipsBar({
    super.key,
    required this.items,
    required this.selectedId,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: items.map((item) {
          final isSelected = item.id == selectedId;
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
            child: FilterChip(
              selected: isSelected,
              showCheckmark: false,
              avatar: item.icon != null
                  ? Icon(
                      item.icon,
                      size: 16,
                      color: isSelected
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                    )
                  : null,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(item.label),
                  if (item.count != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.surfaceContainerHighest,
                        borderRadius: AppRadii.pill,
                      ),
                      child: Text(
                        '${item.count}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              onSelected: (_) => onSelected(item.id),
              backgroundColor: theme.colorScheme.surface,
              selectedColor: theme.colorScheme.primaryContainer,
              side: BorderSide(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
