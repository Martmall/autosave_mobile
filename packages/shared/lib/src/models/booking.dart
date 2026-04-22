import 'package:freezed_annotation/freezed_annotation.dart';

import 'car.dart';
import 'user.dart';

part 'booking.freezed.dart';
part 'booking.g.dart';

enum BookingState {
  @JsonValue('pending_vendor') pendingVendor,
  @JsonValue('pending_admin') pendingAdmin,
  @JsonValue('approved') approved,
  @JsonValue('active') active,
  @JsonValue('returning') returning,
  @JsonValue('completed') completed,
  @JsonValue('disputed') disputed,
  @JsonValue('cancelled_by_customer') cancelledByCustomer,
  @JsonValue('rejected_by_vendor') rejectedByVendor,
  @JsonValue('rejected_by_admin') rejectedByAdmin,
  @JsonValue('expired') expired,
}

extension BookingStateExt on BookingState {
  String get label {
    switch (this) {
      case BookingState.pendingVendor: return 'Pending vendor';
      case BookingState.pendingAdmin: return 'Pending admin';
      case BookingState.approved: return 'Ready for pickup';
      case BookingState.active: return 'Trip in progress';
      case BookingState.returning: return 'Returning';
      case BookingState.completed: return 'Completed';
      case BookingState.disputed: return 'Disputed';
      case BookingState.cancelledByCustomer: return 'Cancelled';
      case BookingState.rejectedByVendor: return 'Rejected by vendor';
      case BookingState.rejectedByAdmin: return 'Rejected by admin';
      case BookingState.expired: return 'Expired';
    }
  }

  bool get isTerminal => [
    BookingState.completed,
    BookingState.cancelledByCustomer,
    BookingState.rejectedByVendor,
    BookingState.rejectedByAdmin,
    BookingState.expired,
  ].contains(this);

  bool get isInProgress => [
    BookingState.active,
    BookingState.returning,
  ].contains(this);
}

@freezed
class BookingPricing with _$BookingPricing {
  const factory BookingPricing({
    @JsonKey(name: 'daily_rate_kobo') required int dailyRateKobo,
    @JsonKey(name: 'subtotal_kobo') required int subtotalKobo,
    @JsonKey(name: 'service_fee_kobo') required int serviceFeeKobo,
    @JsonKey(name: 'total_kobo') required int totalKobo,
    @JsonKey(name: 'total_naira') required double totalNaira,
  }) = _BookingPricing;

  factory BookingPricing.fromJson(Map<String, dynamic> json) =>
      _$BookingPricingFromJson(json);
}

@freezed
class BookingProgress with _$BookingProgress {
  const factory BookingProgress({
    @JsonKey(name: 'vendor_approved_at') DateTime? vendorApprovedAt,
    @JsonKey(name: 'admin_approved_at') DateTime? adminApprovedAt,
    @JsonKey(name: 'pickup_photos_complete') @Default(false)
    bool pickupPhotosComplete,
    @JsonKey(name: 'pickup_otp_verified') @Default(false)
    bool pickupOtpVerified,
    @JsonKey(name: 'picked_up_at') DateTime? pickedUpAt,
    @JsonKey(name: 'returning_started_at') DateTime? returningStartedAt,
    @JsonKey(name: 'return_photos_complete') @Default(false)
    bool returnPhotosComplete,
    @JsonKey(name: 'return_otp_verified') @Default(false)
    bool returnOtpVerified,
    @JsonKey(name: 'returned_at') DateTime? returnedAt,
    @JsonKey(name: 'completed_at') DateTime? completedAt,
  }) = _BookingProgress;

  factory BookingProgress.fromJson(Map<String, dynamic> json) =>
      _$BookingProgressFromJson(json);
}

@freezed
class Booking with _$Booking {
  const Booking._();

  const factory Booking({
    required int id,
    @JsonKey(name: 'booking_code') required String bookingCode,
    required BookingState state,
    @JsonKey(name: 'payment_status') required String paymentStatus,
    @JsonKey(name: 'start_at') required DateTime startAt,
    @JsonKey(name: 'end_at') required DateTime endAt,
    required int days,
    required BookingPricing pricing,
    required BookingProgress progress,
    @JsonKey(name: 'rejection_reason') String? rejectionReason,
    Car? car,
    User? customer,
    User? vendor,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _Booking;

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);
}
