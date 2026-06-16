import 'package:flutter/material.dart';
import '../models/task.dart';

class CategoryFilterBar extends StatelessWidget {
  final TaskCategory? selected;
  final ValueChanged<TaskCategory?> onChanged;

  const CategoryFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _chip(context, null, 'Todas'),
          ...TaskCategory.values
              .map((c) => _chip(context, c, '${c.emoji} ${c.label}')),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, TaskCategory? cat, String label) {
    final isSelected = selected == cat;
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? cs.onInverseSurface : cs.onSurface,
          ),
        ),
        selected: isSelected,
        onSelected: (_) => onChanged(cat),
        backgroundColor: cs.surfaceContainerHighest,
        selectedColor: cs.inverseSurface,
        checkmarkColor: cs.onInverseSurface,
        showCheckmark: false,
        side: BorderSide(color: cs.outlineVariant),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
