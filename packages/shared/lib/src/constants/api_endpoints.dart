/// Single source of truth for every API path.
///
/// Mirrors `routes/api.php` on the backend. If we ever need to rename a route,
/// this file is the one place to change.
class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const customerRequestOtp = '/auth/customer/request-otp';
  static const customerVerifyOtp = '/auth/customer/verify-otp';
  static const customerMe = '/auth/customer/me';
  static const customerLogout = '/auth/customer/logout';
  static const staffLogin = '/auth/staff/login';

  // Cars (public catalog)
  static const cars = '/cars';
  static String car(int id) => '/cars/$id';

  // Customer bookings
  static const bookings = '/bookings';
  static String booking(int id) => '/bookings/$id';
  static String cancelBooking(int id) => '/bookings/$id/cancel';
  static String endTrip(int id) => '/bookings/$id/end-trip';
  static String bookingPosition(int id) => '/bookings/$id/position';
  static String bookingDisputes(int id) => '/bookings/$id/disputes';

  // Partner
  static const partnerBookings = '/partner/bookings';
  static String partnerBooking(int id) => '/partner/bookings/$id';
  static String partnerApprove(int id) => '/partner/bookings/$id/approve';
  static String partnerReject(int id) => '/partner/bookings/$id/reject';
  static String partnerPhotoUploadUrl(int id) =>
      '/partner/bookings/$id/photos/upload-url';
  static String partnerPhotoConfirm(int id) =>
      '/partner/bookings/$id/photos/confirm';
  static String partnerGeneratePickupOtp(int id) =>
      '/partner/bookings/$id/generate-pickup-otp';
  static String partnerStartTrip(int id) =>
      '/partner/bookings/$id/start-trip';
  static String partnerGenerateReturnOtp(int id) =>
      '/partner/bookings/$id/generate-return-otp';
  static String partnerCompleteReturn(int id) =>
      '/partner/bookings/$id/complete-return';
  static String partnerTrace(int id) => '/partner/bookings/$id/trace';

  static const partnerCars = '/partner/cars';
  static String partnerCar(int id) => '/partner/cars/$id';
  static String partnerCarPhotos(int id) => '/partner/cars/$id/photos';
  static String partnerCarPublish(int id) => '/partner/cars/$id/publish';
}
