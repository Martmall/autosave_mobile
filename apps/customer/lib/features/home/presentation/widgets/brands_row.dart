import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import 'car_brand.dart';

class BrandsRow extends StatelessWidget {
  const BrandsRow({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  /// CarBrand.id of the selected brand, or null for "All".
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        itemCount: CarBrand.all.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          if (i == 0) {
            return _BrandBubble(
              label: 'All',
              emoji: '🌐',
              active: selected == null,
              onTap: () => onSelect(null),
            );
          }
          final brand = CarBrand.all[i - 1];
          return _BrandBubble(
            label: brand.displayName,
            emoji: brand.emoji,
            active: selected == brand.id,
            onTap: () => onSelect(brand.id),
          );
        },
      ),
    );
  }
}

class _BrandBubble extends StatelessWidget {
  const _BrandBubble({
    required this.label,
    required this.emoji,
    required this.active,
    required this.onTap,
  });

  final String label;
  final String emoji;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: SizedBox(
        width: 64,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 58, height: 58,
              decoration: BoxDecoration(
                color: s.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: active ? s.brandPrimary : s.border,
                  width: active ? 2 : 0.5,
                ),
                boxShadow: active ? null : AppElevation.subtle(context),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 24)),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active ? s.textPrimary : s.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
