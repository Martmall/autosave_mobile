import 'package:cached_network_image/cached_network_image.dart';
import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';

/// Horizontal car card — used in the "Top Trends" carousel.
/// Fixed 240px wide, tall hero image on top, price pill overlay.
class CarCardHorizontal extends StatelessWidget {
  const CarCardHorizontal({
    super.key,
    required this.car,
    required this.onTap,
  });

  final Car car;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 240,
        decoration: BoxDecoration(
          color: s.surface,
          borderRadius: AppRadius.cardLarge,
          boxShadow: AppElevation.subtle(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero image with price pill overlay.
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: AppRadius.md),
                  child: Container(
                    width: double.infinity,
                    height: 140,
                    color: s.surfaceMuted,
                    child: _carImage(context, car),
                  ),
                ),
                Positioned(
                  top: 12, right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: s.surfaceInverted,
                      borderRadius: AppRadius.pillAll,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          Formatters.minor(car.dailyRateKobo, car.currency,
                              compact: true),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: s.textInverted,
                          ),
                        ),
                        Text(
                          ' /day',
                          style: TextStyle(
                            fontSize: 10,
                            color: s.textInverted.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12, left: 12,
                  child: Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      color: s.surface.withOpacity(0.9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.favorite_border_rounded,
                      size: 16, color: s.textPrimary,
                    ),
                  ),
                ),
              ],
            ),

            // Info block.
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    car.displayName,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: s.textPrimary,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined,
                          size: 12, color: s.textTertiary),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          car.baseAddress,
                          style: TextStyle(
                            fontSize: 11, color: s.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded,
                          size: 14, color: AppColors.amber500),
                      const SizedBox(width: 3),
                      Text(
                        '${car.averageRating?.toStringAsFixed(1) ?? '—'}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: s.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '(${car.tripCount} trips)',
                        style: TextStyle(
                          fontSize: 11, color: s.textTertiary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${car.year} · ${car.transmission}',
                        style: TextStyle(
                          fontSize: 11, color: s.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full-width car card — used in the "Popular vehicles" vertical list.
class CarCardVertical extends StatelessWidget {
  const CarCardVertical({
    super.key,
    required this.car,
    required this.onTap,
  });

  final Car car;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: s.surface,
          borderRadius: AppRadius.cardLarge,
          boxShadow: AppElevation.subtle(context),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: AppRadius.card,
                child: Container(
                  width: 96, height: 78,
                  color: s.surfaceMuted,
                  child: _carImage(context, car),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      car.displayName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: s.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 12, color: AppColors.amber500),
                        const SizedBox(width: 2),
                        Text(
                          car.averageRating?.toStringAsFixed(1) ?? '—',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: s.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.location_on_outlined,
                            size: 11, color: s.textTertiary),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            car.baseAddress,
                            style: TextStyle(
                              fontSize: 10, color: s.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Formatters.minor(
                              car.dailyRateKobo, car.currency,
                              compact: true),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: s.textPrimary,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          ' /day',
                          style: TextStyle(
                            fontSize: 11, color: s.textTertiary,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: s.surfaceInverted,
                            borderRadius: AppRadius.pillAll,
                          ),
                          child: Text(
                            'Book',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: s.textInverted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _carImage(BuildContext context, Car car) {
  final s = AppColors.of(context);
  final url = car.primaryPhotoUrl;
  if (url != null) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (_, __) => ColoredBox(color: s.surfaceMuted),
      errorWidget: (_, __, ___) =>
          Icon(Icons.directions_car_rounded,
              size: 36, color: s.textTertiary),
    );
  }
  return Center(
    child: Icon(Icons.directions_car_rounded,
        size: 36, color: s.textTertiary),
  );
}
