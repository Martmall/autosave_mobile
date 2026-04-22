import 'package:cached_network_image/cached_network_image.dart';
import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/api_providers.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_states.dart';

final carDetailProvider =
    FutureProvider.family.autoDispose<Car, int>((ref, id) async {
  return ref.read(carApiProvider).get(id);
});

/// Car detail — hybrid design.
///
///   - Hero image at top with back + favorite overlay.
///   - Large car name, rating chip, location.
///   - 2x2 Technical Specifications tiles.
///   - Car Info list (seats, fuel, transmission, etc).
///   - Description paragraph.
///   - Sticky bottom bar with price and gold "Book Now" CTA.
class CarDetailPage extends ConsumerStatefulWidget {
  const CarDetailPage({super.key, required this.carId});
  final int carId;

  @override
  ConsumerState<CarDetailPage> createState() => _CarDetailPageState();
}

class _CarDetailPageState extends ConsumerState<CarDetailPage> {
  bool _favorited = false;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    final async = ref.watch(carDetailProvider(widget.carId));

    return Scaffold(
      body: async.when(
        loading: () => const Center(child: AppLoadingView()),
        error: (e, _) => AppErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(carDetailProvider(widget.carId)),
        ),
        data: (car) => _body(context, car, s),
      ),
    );
  }

  Widget _body(BuildContext context, Car car, SemanticColors s) {
    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            // Hero image with navigation + action overlays.
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 1.15,
                    child: Container(
                      color: s.surfaceMuted,
                      child: car.primaryPhotoUrl != null
                          ? CachedNetworkImage(
                              imageUrl: car.primaryPhotoUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) =>
                                  _heroPlaceholder(s),
                            )
                          : _heroPlaceholder(s),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _IconButton(
                            icon: Icons.arrow_back_ios_new_rounded,
                            onTap: () => context.pop(),
                          ),
                          Text(
                            'Car Details',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: s.textPrimary,
                            ),
                          ),
                          _IconButton(
                            icon: _favorited
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color:
                                _favorited ? AppColors.red600 : s.textPrimary,
                            onTap: () =>
                                setState(() => _favorited = !_favorited),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Page indicator dots — we only have one image for now,
                  // but this is where a carousel indicator would live.
                  Positioned(
                    bottom: 12, left: 0, right: 0,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _dot(active: true, s: s),
                        const SizedBox(width: 5),
                        _dot(active: false, s: s),
                        const SizedBox(width: 5),
                        _dot(active: false, s: s),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Content card — floats up into the hero image with rounded top.
            SliverToBoxAdapter(
              child: Transform.translate(
                offset: const Offset(0, -24),
                child: Container(
                  decoration: BoxDecoration(
                    color: s.background,
                    borderRadius: const BorderRadius.only(
                      topLeft: AppRadius.xxl,
                      topRight: AppRadius.xxl,
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title row — rating chip on the right.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _PillTag(
                                  label: 'Verified partner',
                                  color: s.brandPrimarySoft,
                                  fg: s.brandPrimary,
                                  icon: Icons.verified_rounded,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '${car.year} ${car.displayName}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: s.surface,
                              borderRadius: AppRadius.pillAll,
                              border:
                                  Border.all(color: s.border, width: 0.5),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded,
                                    size: 16, color: AppColors.amber500),
                                const SizedBox(width: 4),
                                Text(
                                  car.averageRating?.toStringAsFixed(1) ?? '—',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: s.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _InlineStat(
                              icon: Icons.location_on_rounded,
                              label: car.baseAddress),
                          _InlineStat(
                              icon: Icons.route_rounded,
                              label: '${car.tripCount} trips'),
                        ],
                      ),

                      const SizedBox(height: 28),

                      Text('Technical Specifications',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),

                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.15,
                        children: [
                          _SpecTile(
                            label: 'Transmission',
                            value: _capitalize(car.transmission),
                          ),
                          _SpecTile(
                            label: 'Fuel Type',
                            value: _capitalize(car.fuelType),
                          ),
                          _SpecTile(
                            label: 'Seats',
                            value: '${car.seats}',
                          ),
                        ],
                      ),

                      const SizedBox(height: 28),

                      Text('Car Info',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      _InfoRow(
                          icon: Icons.speed_rounded,
                          label: 'Unlimited mileage included'),
                      _InfoRow(
                          icon: Icons.ac_unit_rounded,
                          label: 'Air conditioning'),
                      _InfoRow(
                          icon: Icons.settings_rounded,
                          label: '${_capitalize(car.transmission)} transmission'),
                      _InfoRow(
                          icon: Icons.local_gas_station_rounded,
                          label: '${_capitalize(car.fuelType)} engine'),
                      _InfoRow(
                          icon: Icons.airline_seat_recline_normal_rounded,
                          label: '${car.seats} passenger seats'),

                      if (car.description != null &&
                          car.description!.isNotEmpty) ...[
                        const SizedBox(height: 28),
                        Text('About this car',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(
                          car.description!,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(color: s.textSecondary, height: 1.6),
                        ),
                      ],

                      const SizedBox(height: 140),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        // Sticky bottom bar.
        Positioned(
          left: 0, right: 0, bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: s.surface,
              border: Border(
                top: BorderSide(color: s.border, width: 0.5),
              ),
              boxShadow: AppElevation.floating(context),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding:
                    const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              Formatters.minor(car.dailyRateKobo, car.currency),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: s.textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              '/day',
                              style: TextStyle(
                                fontSize: 13,
                                color: s.textTertiary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Excl. taxes & fees',
                          style: TextStyle(
                            fontSize: 11,
                            color: s.textTertiary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: AppButton.accent(
                        label: 'Book Now',
                        onPressed: () => context.push('/book/${car.id}'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dot({required bool active, required SemanticColors s}) => Container(
        width: active ? 18 : 6,
        height: 6,
        decoration: BoxDecoration(
          color: active ? s.surfaceInverted : s.surfaceInverted.withOpacity(0.3),
          borderRadius: BorderRadius.circular(3),
        ),
      );

  Widget _heroPlaceholder(SemanticColors s) => Container(
        color: s.brandPrimarySoft,
        child: Center(
          child: Icon(Icons.directions_car_rounded,
              size: 96, color: s.brandPrimary.withOpacity(0.4)),
        ),
      );
}

String _capitalize(String v) =>
    v.isEmpty ? v : '${v[0].toUpperCase()}${v.substring(1).toLowerCase()}';

class _IconButton extends StatelessWidget {
  const _IconButton({required this.icon, required this.onTap, this.color});
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(
          color: s.surface,
          shape: BoxShape.circle,
          border: Border.all(color: s.border, width: 0.5),
        ),
        child: Icon(icon, size: 18, color: color ?? s.textPrimary),
      ),
    );
  }
}

class _PillTag extends StatelessWidget {
  const _PillTag({
    required this.label,
    required this.color,
    required this.fg,
    required this.icon,
  });
  final String label;
  final Color color;
  final Color fg;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color, borderRadius: AppRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700, color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineStat extends StatelessWidget {
  const _InlineStat({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: s.border, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: s.textSecondary),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w500, color: s.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecTile extends StatelessWidget {
  const _SpecTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: s.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: s.border, width: 0.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10, color: s.textTertiary, fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700, color: s.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(icon, size: 16, color: s.brandPrimary),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 13, color: s.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
