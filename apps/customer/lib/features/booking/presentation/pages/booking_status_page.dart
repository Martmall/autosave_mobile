import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/api_providers.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_states.dart';

final bookingDetailProvider =
    FutureProvider.family.autoDispose<Booking, int>((ref, id) async {
  return ref.read(bookingApiProvider).get(id);
});

class BookingStatusPage extends ConsumerWidget {
  const BookingStatusPage({super.key, required this.bookingId});
  final int bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bookingDetailProvider(bookingId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.go('/home'),
        ),
        title: const Text('Booking status'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 22),
            onPressed: () => ref.invalidate(bookingDetailProvider(bookingId)),
          ),
        ],
      ),
      body: async.when(
        loading: () => const AppLoadingView(),
        error: (e, _) => AppErrorView(
          message: e.toString(),
          onRetry: () => ref.invalidate(bookingDetailProvider(bookingId)),
        ),
        data: (booking) => _StatusBody(booking: booking),
      ),
    );
  }
}

class _StatusBody extends StatelessWidget {
  const _StatusBody({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Code + state.
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppRadius.card,
            boxShadow: const [AppElevation.subtle],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text(
                    'Booking code',
                    style: TextStyle(
                      fontSize: 11, color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  _StatusBadge(state: booking.state),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                booking.bookingCode,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _InfoCol(
                      label: 'Pickup',
                      value: Formatters.dateTime(booking.startAt),
                    ),
                  ),
                  Expanded(
                    child: _InfoCol(
                      label: 'Return',
                      value: Formatters.dateTime(booking.endAt),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  Text(
                    Formatters.naira(booking.pricing.totalNaira),
                    style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Text(
          'Progress',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),

        _ProgressTracker(booking: booking),

        if (booking.rejectionReason != null) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.red50,
              borderRadius: AppRadius.card,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Reason for rejection',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.red800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  booking.rejectionReason!,
                  style: const TextStyle(
                    fontSize: 13, color: AppColors.red800,
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 24),

        if (booking.state == BookingState.approved)
          AppButton.accent(
            label: 'View pickup details',
            onPressed: () => context.push('/bookings/${booking.id}/pickup'),
          ),
        if (booking.state == BookingState.active)
          AppButton.accent(
            label: 'View active trip',
            icon: Icons.map_rounded,
            onPressed: () => context.push('/bookings/${booking.id}/trip'),
          ),
        if (booking.state == BookingState.completed)
          AppButton.primary(
            label: 'Leave a review',
            onPressed: () => context.push('/bookings/${booking.id}/review'),
          ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.state});
  final BookingState state;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (state) {
      BookingState.pendingVendor ||
      BookingState.pendingAdmin =>
        (AppColors.amber50, AppColors.amber600),
      BookingState.approved => (AppColors.navy50, AppColors.navy900),
      BookingState.active || BookingState.returning =>
        (AppColors.green50, AppColors.green800),
      BookingState.completed => (AppColors.green50, AppColors.green800),
      BookingState.disputed => (AppColors.red50, AppColors.red800),
      _ => (AppColors.surfaceLight, AppColors.textSecondary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        state.label,
        style: TextStyle(
          fontSize: 10, fontWeight: FontWeight.w600, color: fg,
        ),
      ),
    );
  }
}

class _InfoCol extends StatelessWidget {
  const _InfoCol({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 9,
            color: AppColors.textTertiary,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _ProgressTracker extends StatelessWidget {
  const _ProgressTracker({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final steps = _buildSteps(booking);

    return Column(
      children: [
        for (int i = 0; i < steps.length; i++)
          _ProgressStep(
            step: steps[i],
            isLast: i == steps.length - 1,
          ),
      ],
    );
  }

  List<_Step> _buildSteps(Booking b) {
    final progress = b.progress;
    return [
      _Step(
        title: 'Request sent',
        subtitle: b.createdAt != null
            ? Formatters.dateTime(b.createdAt!)
            : 'Just now',
        status: _StepStatus.done,
      ),
      _Step(
        title: 'Vendor confirmed',
        subtitle: progress.vendorApprovedAt != null
            ? Formatters.dateTime(progress.vendorApprovedAt!)
            : 'Awaiting vendor…',
        status: progress.vendorApprovedAt != null
            ? _StepStatus.done
            : _StepStatus.active,
      ),
      _Step(
        title: 'Admin approved',
        subtitle: progress.adminApprovedAt != null
            ? Formatters.dateTime(progress.adminApprovedAt!)
            : 'Usually under 5 min',
        status: progress.adminApprovedAt != null
            ? _StepStatus.done
            : (progress.vendorApprovedAt != null
                ? _StepStatus.active
                : _StepStatus.upcoming),
      ),
      _Step(
        title: 'Ready for pickup',
        subtitle: progress.pickedUpAt != null
            ? Formatters.dateTime(progress.pickedUpAt!)
            : 'You\'ll receive an OTP',
        status: progress.pickedUpAt != null
            ? _StepStatus.done
            : (b.state == BookingState.approved
                ? _StepStatus.active
                : _StepStatus.upcoming),
      ),
      _Step(
        title: 'Trip completed',
        subtitle: progress.completedAt != null
            ? Formatters.dateTime(progress.completedAt!)
            : 'Enjoy your ride',
        status: progress.completedAt != null
            ? _StepStatus.done
            : _StepStatus.upcoming,
      ),
    ];
  }
}

enum _StepStatus { done, active, upcoming }

class _Step {
  _Step({required this.title, required this.subtitle, required this.status});
  final String title;
  final String subtitle;
  final _StepStatus status;
}

class _ProgressStep extends StatelessWidget {
  const _ProgressStep({required this.step, required this.isLast});
  final _Step step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final dotColor = switch (step.status) {
      _StepStatus.done => AppColors.green800,
      _StepStatus.active => AppColors.gold600,
      _StepStatus.upcoming => AppColors.border,
    };

    final titleColor = switch (step.status) {
      _StepStatus.upcoming => AppColors.textTertiary,
      _StepStatus.active => AppColors.gold700,
      _ => AppColors.ink,
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 20, height: 20,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  border: step.status == _StepStatus.upcoming
                      ? Border.all(color: AppColors.borderStrong, width: 1.5)
                      : null,
                ),
                child: step.status == _StepStatus.done
                    ? const Icon(Icons.check_rounded,
                        size: 12, color: Colors.white)
                    : step.status == _StepStatus.active
                        ? Center(
                            child: Container(
                              width: 6, height: 6,
                              decoration: const BoxDecoration(
                                color: Colors.white, shape: BoxShape.circle,
                              ),
                            ),
                          )
                        : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: step.status == _StepStatus.done
                        ? AppColors.green800
                        : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.subtitle,
                    style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
