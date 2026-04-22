import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/api_providers.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_states.dart';
import 'booking_status_page.dart';

final bookingsListProvider =
    FutureProvider.autoDispose<List<Booking>>((ref) async {
  final result = await ref.read(bookingApiProvider).list();
  return result.data;
});

class BookingsListPage extends ConsumerWidget {
  const BookingsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(bookingsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My bookings'),
        centerTitle: false,
      ),
      body: RefreshIndicator(
        color: AppColors.navy900,
        onRefresh: () async {
          ref.invalidate(bookingsListProvider);
          await ref.read(bookingsListProvider.future);
        },
        child: async.when(
          loading: () => ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: 3,
            itemBuilder: (_, __) => const AppCardSkeleton(height: 120),
            separatorBuilder: (_, __) => const SizedBox(height: 12),
          ),
          error: (e, _) => AppErrorView(
            message: e.toString(),
            onRetry: () => ref.invalidate(bookingsListProvider),
          ),
          data: (bookings) {
            if (bookings.isEmpty) {
              return const _EmptyState();
            }
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: bookings.length,
              itemBuilder: (context, i) => _BookingTile(
                booking: bookings[i],
                onTap: () => context.push('/bookings/${bookings[i].id}'),
              ),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
            );
          },
        ),
      ),
    );
  }
}

class _BookingTile extends StatelessWidget {
  const _BookingTile({required this.booking, required this.onTap});
  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.card,
      child: Container(
        padding: const EdgeInsets.all(14),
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
                Text(
                  booking.bookingCode,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const Spacer(),
                _StateBadge(state: booking.state),
              ],
            ),
            const SizedBox(height: 10),
            if (booking.car != null)
              Text(
                booking.car!.displayName,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            const SizedBox(height: 4),
            Text(
              '${Formatters.shortDate(booking.startAt)} → '
              '${Formatters.shortDate(booking.endAt)} · '
              '${booking.days} day${booking.days == 1 ? '' : 's'}',
              style: const TextStyle(
                fontSize: 12, color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 11, color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  Formatters.naira(booking.pricing.totalNaira),
                  style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StateBadge extends StatelessWidget {
  const _StateBadge({required this.state});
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        state.label,
        style: TextStyle(
          fontSize: 9, fontWeight: FontWeight.w600, color: fg,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 120),
        Icon(
          Icons.receipt_long_rounded,
          size: 64,
          color: AppColors.textTertiary.withOpacity(0.5),
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'No bookings yet',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text(
            'Your rentals will appear here.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}
