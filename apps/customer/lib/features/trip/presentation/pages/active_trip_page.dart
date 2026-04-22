import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../booking/presentation/pages/booking_status_page.dart'
    show bookingDetailProvider;

/// Active trip view — shows a map with the car's position and trip stats.
///
/// For this MVP, we stub the map with a decorative placeholder. Wiring
/// google_maps_flutter + the /bookings/{id}/position endpoint happens in a
/// follow-up pass — it requires an API key, platform permission setup, and
/// a polling/WebSocket loop, each of which is its own focused session.
class ActiveTripPage extends ConsumerWidget {
  const ActiveTripPage({super.key, required this.bookingId});
  final int bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bookingDetailProvider(bookingId));

    return Scaffold(
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (booking) => Stack(
          children: [
            // Map placeholder.
            const _MapStub(),

            // Top trip-active pill.
            Positioned(
              top: 0, left: 0, right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      _RoundedIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: () => context.pop(),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Row(
                          children: const [
                            SizedBox(
                              width: 8, height: 8,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.green600,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Trip active',
                              style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom sheet — trip stats + end button.
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36, height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.borderStrong,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 18),

                        Row(
                          children: const [
                            Expanded(
                              child: _Stat(
                                value: '62', unit: 'km/h', label: 'Speed',
                              ),
                            ),
                            _StatDivider(),
                            Expanded(
                              child: _Stat(
                                value: '24.8', unit: 'km', label: 'Distance',
                              ),
                            ),
                            _StatDivider(),
                            Expanded(
                              child: _Stat(
                                value: '1h 12m', unit: '', label: 'Time',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.red50,
                              foregroundColor: AppColors.red800,
                              minimumSize: const Size.fromHeight(50),
                              shape: RoundedRectangleBorder(
                                borderRadius: AppRadius.card,
                              ),
                            ),
                            onPressed: () =>
                                context.push('/bookings/$bookingId/end-trip'),
                            child: const Text(
                              'End trip',
                              style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapStub extends StatelessWidget {
  const _MapStub();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8ECD7),
      child: CustomPaint(
        painter: _MapPainter(),
        child: Container(),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Subtle decorative roads.
    final roadPaint = Paint()..color = Colors.white..strokeWidth = 18;
    canvas.drawLine(
      Offset(-20, size.height * 0.35),
      Offset(size.width + 20, size.height * 0.3),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.25, -20),
      Offset(size.width * 0.35, size.height + 20),
      roadPaint..strokeWidth = 14,
    );
    canvas.drawLine(
      Offset(-20, size.height * 0.6),
      Offset(size.width + 20, size.height * 0.65),
      roadPaint..strokeWidth = 20,
    );

    // Car marker.
    final markerCenter = Offset(size.width * 0.55, size.height * 0.4);
    canvas.drawCircle(
      markerCenter, 24,
      Paint()..color = AppColors.gold400.withOpacity(0.25),
    );
    canvas.drawCircle(markerCenter, 14, Paint()..color = AppColors.gold600);

    // Route line.
    final routePath = Path()
      ..moveTo(size.width * 0.18, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.3, size.height * 0.55,
        markerCenter.dx, markerCenter.dy,
      );
    canvas.drawPath(
      routePath,
      Paint()
        ..color = AppColors.navy900
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class _RoundedIconButton extends StatelessWidget {
  const _RoundedIconButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Container(
        width: 42, height: 42,
        decoration: const BoxDecoration(
          color: Colors.white, shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.unit, required this.label});
  final String value;
  final String unit;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RichText(
          text: TextSpan(
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
            children: [
              TextSpan(text: value),
              if (unit.isNotEmpty)
                TextSpan(
                  text: ' $unit',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10, color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();
  @override
  Widget build(BuildContext context) => Container(
        width: 0.5, height: 30, color: AppColors.border,
      );
}
