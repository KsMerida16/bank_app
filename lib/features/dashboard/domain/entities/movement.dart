import 'package:freezed_annotation/freezed_annotation.dart';

part 'movement.freezed.dart';

@freezed
abstract class Movement with _$Movement {
  const factory Movement({
    required String date,
    required String timestamp,
    required String description,
    required double amount,
    required String type,
    required String sign,
    required String category,
  }) = _Movement;
}
