import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

@freezed
abstract class User with _$User {
  const User._();

  const factory User({
    required String email,
    String? name,
    String? surname,
    String? gender,
    String? image,
  }) = _User;

  String get fullName => '${name ?? ''} ${surname ?? ''}'.trim();
}
