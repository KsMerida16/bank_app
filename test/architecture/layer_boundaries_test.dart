import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _importPattern = RegExp(
  r"^import 'package:([^/]+)/([^']+)';",
  multiLine: true,
);

final _featurePattern = RegExp(r'features/([^/]+)/');

const _infraPackages = {
  'cloud_firestore',
  'cloud_functions',
  'dio',
  'firebase_auth',
  'firebase_core',
  'firebase_messaging',
};

const _uiPackages = {'flutter', 'flutter_riverpod', 'riverpod'};

const _knownFeatureLinks = {
  'auth->users',
  'dashboard->auth',
  'transfers->dashboard',
};

class _Source {
  const _Source(this.path, this.imports);

  final String path;
  final List<String> imports;

  bool inLayer(String layer) => path.contains('/$layer/');
}

List<_Source> _readSources() {
  final sources = <_Source>[];
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File) continue;
    final path = entity.path.replaceAll(r'\', '/');
    if (!path.endsWith('.dart')) continue;
    if (path.endsWith('.g.dart') || path.endsWith('.freezed.dart')) continue;
    final imports = _importPattern
        .allMatches(entity.readAsStringSync())
        .map((match) => '${match.group(1)}/${match.group(2)}')
        .toList();
    sources.add(_Source(path, imports));
  }
  return sources;
}

bool _isProjectLayer(String target, String layer) =>
    target.startsWith('bank_app/') && target.contains('/$layer/');

bool _isDataOrPresentation(String target) =>
    _isProjectLayer(target, 'data') || _isProjectLayer(target, 'presentation');

bool _isInfra(String target) =>
    _infraPackages.contains(target.split('/').first);

bool _isFramework(String target) {
  final package = target.split('/').first;
  return _infraPackages.contains(package) || _uiPackages.contains(package);
}

String? _featureOf(String value) => _featurePattern.firstMatch(value)?.group(1);

List<String> _offenders(
  List<_Source> sources,
  bool Function(_Source source) applies,
  bool Function(String target) forbidden,
) {
  final result = <String>[];
  for (final source in sources.where(applies)) {
    for (final target in source.imports.where(forbidden)) {
      result.add('${source.path} -> $target');
    }
  }
  return result;
}

void main() {
  final sources = _readSources();

  test('hay archivos que revisar', () {
    expect(sources, isNotEmpty);
  });

  test('el dominio no depende de data ni de presentation', () {
    final offenders = _offenders(
      sources,
      (source) => source.inLayer('domain'),
      _isDataOrPresentation,
    );
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('el dominio no usa Flutter, Riverpod ni Firebase', () {
    final offenders = _offenders(
      sources,
      (source) => source.inLayer('domain'),
      _isFramework,
    );
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('data no depende de presentation', () {
    final offenders = _offenders(
      sources,
      (source) => source.inLayer('data'),
      (target) => _isProjectLayer(target, 'presentation'),
    );
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('presentation no usa Firebase ni Dio directamente', () {
    final offenders = _offenders(
      sources,
      (source) => source.inLayer('presentation'),
      _isInfra,
    );
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('las features solo se acoplan por los enlaces documentados', () {
    final links = <String>{};
    for (final source in sources) {
      final from = _featureOf(source.path);
      if (from == null) continue;
      for (final target in source.imports) {
        final to = _featureOf(target);
        if (to == null || to == from) continue;
        if (_isDataOrPresentation(target)) links.add('$from->$to');
      }
    }
    final unknown = links.difference(_knownFeatureLinks);
    expect(unknown, isEmpty, reason: 'Nuevo acoplamiento: $unknown');
  });
}
