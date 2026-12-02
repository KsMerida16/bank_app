import 'package:bank_app/core/catalogs/data/data_sources/firebase_catalogs_data_source.dart';
import 'package:bank_app/core/catalogs/data/models/catalog_model.dart';
import 'package:bank_app/core/catalogs/data/repositories/catalogs_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSource extends Mock implements FirebaseCatalogsDataSource {}

void main() {
  late _MockSource source;
  late CatalogsRepositoryImpl repository;

  setUp(() {
    source = _MockSource();
    repository = CatalogsRepositoryImpl(firebaseCatalogsDataSource: source);
  });

  test('consulta una sola vez por tabla y luego usa la caché', () async {
    when(() => source.getCatalogByTable('currency')).thenAnswer(
      (_) async => [
        CatalogModel(
          table: 'currency',
          code: 'GTQ',
          descriptionEn: 'Quetzal',
          descriptionEs: 'Quetzal',
        ),
      ],
    );

    final first = await repository.getCatalogsByTable('currency');
    final second = await repository.getCatalogsByTable('currency');

    expect(first.single.code, 'GTQ');
    expect(second, same(first));
    verify(() => source.getCatalogByTable('currency')).called(1);
  });

  test('tablas distintas no comparten caché', () async {
    when(() => source.getCatalogByTable(any())).thenAnswer((_) async => []);

    await repository.getCatalogsByTable('a');
    await repository.getCatalogsByTable('b');

    verify(() => source.getCatalogByTable('a')).called(1);
    verify(() => source.getCatalogByTable('b')).called(1);
  });

  test('un error no se guarda en la caché y se puede reintentar', () async {
    var calls = 0;
    when(() => source.getCatalogByTable('t')).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw Exception('falló');
      return [];
    });

    await expectLater(repository.getCatalogsByTable('t'), throwsA(anything));
    expect(await repository.getCatalogsByTable('t'), isEmpty);
    expect(calls, 2);
  });
}
