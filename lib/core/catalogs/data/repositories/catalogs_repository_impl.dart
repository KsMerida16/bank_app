import 'package:bank_app/core/catalogs/data/data_sources/firebase_catalogs_data_source.dart';
import 'package:bank_app/core/catalogs/domain/entities/catalog.dart';
import 'package:bank_app/core/catalogs/domain/repositories/catalog_repository.dart';
import 'package:bank_app/core/errors/error_mapper.dart';

class CatalogsRepositoryImpl implements CatalogRepository {
  CatalogsRepositoryImpl({
    required FirebaseCatalogsDataSource firebaseCatalogsDataSource,
  }) : _firebaseCatalogsDataSource = firebaseCatalogsDataSource;

  final FirebaseCatalogsDataSource _firebaseCatalogsDataSource;

  /// Caché en memoria por tabla: los catálogos casi no cambian durante la
  /// sesión, así que se consultan una sola vez (menos lecturas a Firestore).
  final Map<String, List<Catalog>> _cache = {};

  @override
  Future<List<Catalog>> getCatalogsByTable(String tableName) async {
    final cached = _cache[tableName];
    if (cached != null) return cached;
    try {
      final catalogModels = await _firebaseCatalogsDataSource.getCatalogByTable(
        tableName,
      );
      final catalogs = List<Catalog>.unmodifiable(
        catalogModels.map(Catalog.fromModel),
      );
      _cache[tableName] = catalogs;
      return catalogs;
    } catch (e) {
      throw mapToFailure(e, context: 'cargar catálogos');
    }
  }
}
