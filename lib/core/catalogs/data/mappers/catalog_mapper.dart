import 'package:bank_app/core/catalogs/data/models/catalog_model.dart';
import 'package:bank_app/core/catalogs/domain/entities/catalog.dart';

extension CatalogModelMapper on CatalogModel {
  Catalog toEntity() => Catalog(
    table: table,
    code: code,
    descriptionEn: descriptionEn,
    descriptionEs: descriptionEs,
  );
}
