import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';
part 'user.g.dart';

enum UserRole {
  @JsonValue('customer') customer,
  @JsonValue('vendor') vendor,
  @JsonValue('admin') admin,
}

enum KycStatus {
  @JsonValue('none') none,
  @JsonValue('pending') pending,
  @JsonValue('verified') verified,
  @JsonValue('failed') failed,
}

@freezed
class User with _$User {
  const User._();

  const factory User({
    required int id,
    required String name,
    required String phone,
    String? email,
    @JsonKey(defaultValue: UserRole.customer) required UserRole role,
    @JsonKey(name: 'avatar_url') String? avatarUrl,
    @JsonKey(name: 'kyc_status', defaultValue: KycStatus.none)
    required KycStatus kycStatus,
    @JsonKey(name: 'phone_verified', defaultValue: false)
    required bool phoneVerified,
    @JsonKey(name: 'created_at') DateTime? createdAt,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  bool get isKycVerified => kycStatus == KycStatus.verified;
  String get firstName => name.split(' ').first;
}
