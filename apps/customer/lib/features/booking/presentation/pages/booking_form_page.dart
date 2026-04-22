import 'package:drivehub_shared/drivehub_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/api_providers.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../car_detail/presentation/pages/car_detail_page.dart';

class BookingFormPage extends ConsumerStatefulWidget {
  const BookingFormPage({super.key, required this.carId});
  final int carId;

  @override
  ConsumerState<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends ConsumerState<BookingFormPage> {
  DateTime? _startAt;
  DateTime? _endAt;
  bool _submitting = false;
  String? _error;

  int get _days {
    if (_startAt == null || _endAt == null) return 0;
    return _endAt!.difference(_startAt!).inHours ~/ 24 + 1;
  }

  Future<void> _pickStart() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(hours: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.navy900,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 0),
    );
    if (time == null) return;
    setState(() {
      _startAt = DateTime(
        picked.year, picked.month, picked.day, time.hour, time.minute,
      );
      if (_endAt != null && _endAt!.isBefore(_startAt!)) {
        _endAt = null;
      }
    });
  }

  Future<void> _pickEnd() async {
    if (_startAt == null) {
      setState(() => _error = 'Pick a start date first.');
      return;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: _startAt!.add(const Duration(days: 1)),
      firstDate: _startAt!.add(const Duration(hours: 1)),
      lastDate: _startAt!.add(const Duration(days: 90)),
    );
    if (picked == null) return;
    setState(() {
      _endAt = DateTime(
        picked.year, picked.month, picked.day, _startAt!.hour, _startAt!.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (_startAt == null || _endAt == null) {
      setState(() => _error = 'Pick both pickup and return dates.');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final booking = await ref.read(bookingApiProvider).create(
            carId: widget.carId,
            startAt: _startAt!,
            endAt: _endAt!,
          );
      if (!mounted) return;
      context.go('/bookings/${booking.id}');
    } on ApiError catch (e) {
      setState(() => _error = e.userFacingMessage);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final carAsync = ref.watch(carDetailProvider(widget.carId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => context.pop(),
        ),
        title: const Text('Book this ride'),
      ),
      body: carAsync.when(
        loading: () => const AppLoadingView(),
        error: (e, _) => AppErrorView(message: e.toString()),
        data: (car) => _Body(
          car: car,
          startAt: _startAt,
          endAt: _endAt,
          days: _days,
          error: _error,
          submitting: _submitting,
          onPickStart: _pickStart,
          onPickEnd: _pickEnd,
          onSubmit: _submit,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.car,
    required this.startAt,
    required this.endAt,
    required this.days,
    required this.error,
    required this.submitting,
    required this.onPickStart,
    required this.onPickEnd,
    required this.onSubmit,
  });

  final Car car;
  final DateTime? startAt;
  final DateTime? endAt;
  final int days;
  final String? error;
  final bool submitting;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;
  final VoidCallback onSubmit;

  // Service fee from backend config: 250000 kobo = ₦2,500.
  static const _serviceFeeKobo = 250000;

  int get _subtotalKobo => car.dailyRateKobo * days;
  int get _totalKobo => _subtotalKobo + _serviceFeeKobo;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 140),
          children: [
            // Car summary card.
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: AppRadius.card,
                boxShadow: const [AppElevation.subtle],
              ),
              child: Row(
                children: [
                  Container(
                    width: 60, height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.navy50,
                      borderRadius: AppRadius.cardSmall,
                    ),
                    child: const Icon(
                      Icons.directions_car_rounded,
                      color: AppColors.navy400, size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          car.displayName,
                          style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          car.vendor?.businessName ?? 'Verified partner',
                          style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Trip dates',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _DateCard(
                    label: 'Pickup',
                    value: startAt,
                    onTap: onPickStart,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DateCard(
                    label: 'Return',
                    value: endAt,
                    onTap: onPickEnd,
                  ),
                ),
              ],
            ),

            if (days > 0) ...[
              const SizedBox(height: 24),
              Text(
                'Price breakdown',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: AppRadius.card,
                ),
                child: Column(
                  children: [
                    _PriceRow(
                      label: '${Formatters.kobo(car.dailyRateKobo)} × $days day${days == 1 ? '' : 's'}',
                      value: Formatters.kobo(_subtotalKobo),
                    ),
                    const SizedBox(height: 8),
                    _PriceRow(
                      label: 'Service fee',
                      value: Formatters.kobo(_serviceFeeKobo),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(height: 1),
                    ),
                    _PriceRow(
                      label: 'Total',
                      value: Formatters.kobo(_totalKobo),
                      bold: true,
                    ),
                  ],
                ),
              ),
            ],

            if (error != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.red50,
                  borderRadius: AppRadius.cardSmall,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline,
                        size: 18, color: AppColors.red800),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        error!,
                        style: const TextStyle(
                          fontSize: 13, color: AppColors.red800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),

        // Sticky submit.
        Positioned(
          left: 0, right: 0, bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppColors.border, width: 0.5),
              ),
            ),
            child: SafeArea(
              top: false,
              child: AppButton.accent(
                label: 'Request booking',
                onPressed:
                    (days > 0 && !submitting) ? onSubmit : null,
                loading: submitting,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.card,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(
            color: value != null ? AppColors.navy400 : AppColors.border,
            width: 0.8,
          ),
          borderRadius: AppRadius.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textTertiary,
                letterSpacing: 0.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value == null ? 'Pick date' : Formatters.shortDate(value!),
              style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value == null ? '' : Formatters.time(value!),
              style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 14 : 12,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: bold ? AppColors.ink : AppColors.textSecondary,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label, style: style), Text(value, style: style)],
    );
  }
}
