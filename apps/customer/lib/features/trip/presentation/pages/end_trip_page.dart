import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/api_providers.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../booking/presentation/pages/booking_status_page.dart'
    show bookingDetailProvider;

class EndTripPage extends ConsumerStatefulWidget {
  const EndTripPage({super.key, required this.bookingId});
  final int bookingId;

  @override
  ConsumerState<EndTripPage> createState() => _EndTripPageState();
}

class _EndTripPageState extends ConsumerState<EndTripPage> {
  bool _submitting = false;
  bool _submitted = false;
  String? _error;

  Future<void> _endTrip() async {
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await ref.read(bookingApiProvider).endTrip(widget.bookingId);
      ref.invalidate(bookingDetailProvider(widget.bookingId));
      setState(() => _submitted = true);
    } on ApiError catch (e) {
      setState(() => _error = e.userFacingMessage);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('End trip'),
      ),
      body: _submitted ? _submittedView() : _confirmView(),
    );
  }

  Widget _confirmView() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            width: 72, height: 72,
            decoration: const BoxDecoration(
              color: AppColors.amber50, shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.stop_circle_outlined,
              size: 36,
              color: AppColors.gold600,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Return the vehicle?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Make sure you\'ve arrived at the return location and have the keys ready to hand over.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13, color: AppColors.textSecondary, height: 1.5,
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.red50,
                borderRadius: AppRadius.cardSmall,
              ),
              child: Text(
                _error!,
                style: const TextStyle(
                  fontSize: 13, color: AppColors.red800,
                ),
              ),
            ),
          ],
          const Spacer(),
          AppButton.primary(
            label: 'End trip & return car',
            loading: _submitting,
            onPressed: _submitting ? null : _endTrip,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _submittedView() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Container(
            width: 72, height: 72,
            decoration: const BoxDecoration(
              color: AppColors.amber50, shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.timelapse_rounded,
              size: 36, color: AppColors.gold600,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Returning vehicle',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'The vendor is inspecting the car. Once confirmed, your trip will close automatically.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13, color: AppColors.textSecondary, height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.navy50,
              borderRadius: AppRadius.card,
            ),
            child: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock_outline, size: 16, color: AppColors.navy900,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Share the return code from the booking screen with the vendor.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.navy900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          AppButton.primary(
            label: 'Back to booking',
            onPressed: () => context.go('/bookings/${widget.bookingId}'),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
