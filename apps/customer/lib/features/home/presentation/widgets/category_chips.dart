import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';

class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final CarCategory? selected;
  final ValueChanged<CarCategory?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        children: [
          _Chip(label: 'All',     active: selected == null,
                onTap: () => onSelect(null)),
          const SizedBox(width: 8),
          _Chip(label: 'Economy', active: selected == CarCategory.economy,
                onTap: () => onSelect(CarCategory.economy)),
          const SizedBox(width: 8),
          _Chip(label: 'SUV',     active: selected == CarCategory.suv,
                onTap: () => onSelect(CarCategory.suv)),
          const SizedBox(width: 8),
          _Chip(label: 'Luxury',  active: selected == CarCategory.luxury,
                onTap: () => onSelect(CarCategory.luxury)),
          const SizedBox(width: 8),
          _Chip(label: 'Van',     active: selected == CarCategory.van,
                onTap: () => onSelect(CarCategory.van)),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.active, required this.onTap});
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.pillAll,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: active ? s.surfaceInverted : s.surface,
          borderRadius: AppRadius.pillAll,
          border: Border.all(
            color: active ? Colors.transparent : s.border,
            width: 0.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: active ? s.textInverted : s.textPrimary,
          ),
        ),
      ),
    );
  }
}
