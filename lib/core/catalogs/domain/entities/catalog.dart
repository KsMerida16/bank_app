import 'package:freezed_annotation/freezed_annotation.dart';

part 'catalog.freezed.dart';

@freezed
abstract class Catalog with _$Catalog {
  const Catalog._();

  const factory Catalog({
    required String table,
    required String code,
    required String descriptionEn,
    required String descriptionEs,
  }) = _Catalog;
}
