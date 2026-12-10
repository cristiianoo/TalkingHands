import 'dart:convert';

import 'package:talking_hands/data/database/tables.dart';

/// O pacote de conteúdo (assets/content/content.json), já validado.
///
/// Formato:
/// ```json
/// {
///   "version": 1,
///   "categories": [{"id": "cores", "name": "Cores"}],
///   "signs": [{
///     "id": "amarelo", "word": "Amarelo", "category": "cores",
///     "description": "…",                          // opcional
///     "media": [{"kind": "video", "uri": "…", "credit": "…"}]  // opcional
///   }]
/// }
/// ```
///
/// A ordem nas listas é a ordem de apresentação na app.
class ContentBundle {
  const new({
    required this.version,
    required this.categories,
    required this.signs,
  });

  /// Lê e valida o JSON. Lança [FormatException] com uma mensagem que diz
  /// **onde** está o erro (por exemplo, `signs[3].category`).
  factory parse(String source) {
    final Object? json;
    try {
      json = jsonDecode(source);
    } on FormatException catch (e) {
      throw FormatException('Conteúdo: JSON inválido (${e.message})');
    }

    if (json case {
      'version': final int version,
      'categories': final List<Object?> rawCategories,
      'signs': final List<Object?> rawSigns,
    }) {
      if (version < 1) _fail('version', 'tem de ser 1 ou mais');

      final categories = [
        for (final (i, c) in rawCategories.indexed)
          ContentCategory._parse(c, 'categories[$i]'),
      ];
      final signs = [
        for (final (i, s) in rawSigns.indexed)
          ContentSign._parse(s, 'signs[$i]'),
      ];

      _checkUnique(categories.map((c) => c.id), 'categories');
      _checkUnique(signs.map((s) => s.id), 'signs');
      final known = {for (final c in categories) c.id};
      for (final (i, s) in signs.indexed) {
        if (!known.contains(s.categoryId)) {
          _fail('signs[$i].category', 'categoria "${s.categoryId}" não existe');
        }
      }

      return ContentBundle(
        version: version,
        categories: categories,
        signs: signs,
      );
    }
    throw const FormatException(
      'Conteúdo: faltam "version" (número), "categories" ou "signs" (listas)',
    );
  }

  final int version;
  final List<ContentCategory> categories;
  final List<ContentSign> signs;
}

class ContentCategory {
  const new({required this.id, required this.name});

  factory _parse(Object? json, String path) {
    if (json case {'id': final String id, 'name': final String name}) {
      _checkId(id, '$path.id');
      return ContentCategory(id: id, name: name);
    }
    _fail(path, 'precisa de "id" e "name" (texto)');
  }

  final String id;
  final String name;
}

class ContentSign {
  const new({
    required this.id,
    required this.word,
    required this.categoryId,
    this.description,
    this.media = const [],
  });

  factory _parse(Object? json, String path) {
    if (json case {
      'id': final String id,
      'word': final String word,
      'category': final String categoryId,
    }) {
      _checkId(id, '$path.id');
      if (word.trim().isEmpty) _fail('$path.word', 'não pode estar vazio');

      final description = switch (json['description']) {
        null => null,
        final String d => d,
        _ => _fail('$path.description', 'tem de ser texto'),
      };
      final media = switch (json['media']) {
        null => const <ContentMedia>[],
        final List<Object?> list => [
          for (final (i, m) in list.indexed)
            ContentMedia._parse(m, '$path.media[$i]'),
        ],
        _ => _fail('$path.media', 'tem de ser uma lista'),
      };

      return ContentSign(
        id: id,
        word: word,
        categoryId: categoryId,
        description: description,
        media: media,
      );
    }
    _fail(path, 'precisa de "id", "word" e "category" (texto)');
  }

  final String id;
  final String word;
  final String categoryId;
  final String? description;
  final List<ContentMedia> media;
}

class ContentMedia {
  const new({required this.kind, required this.uri, this.credit});

  factory _parse(Object? json, String path) {
    if (json case {'kind': final String kind, 'uri': final String uri}) {
      final parsedKind = MediaKind.values.asNameMap()[kind];
      if (parsedKind == null) {
        _fail('$path.kind', 'tem de ser ${MediaKind.values.names}');
      }
      final credit = switch (json['credit']) {
        null => null,
        final String c => c,
        _ => _fail('$path.credit', 'tem de ser texto'),
      };
      return ContentMedia(kind: parsedKind, uri: uri, credit: credit);
    }
    _fail(path, 'precisa de "kind" e "uri" (texto)');
  }

  final MediaKind kind;
  final String uri;
  final String? credit;
}

/// Os ids vão para os endereços da app (`/gesto/<id>`): só minúsculas sem
/// acentos, números e hífenes.
final _validId = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

void _checkId(String id, String path) {
  if (!_validId.hasMatch(id)) {
    _fail(path, '"$id" não é válido (usa a-z, 0-9 e hífenes, ex.: bom-dia)');
  }
}

void _checkUnique(Iterable<String> ids, String path) {
  final seen = <String>{};
  for (final id in ids) {
    if (!seen.add(id)) _fail(path, 'id repetido: "$id"');
  }
}

Never _fail(String path, String problem) =>
    throw FormatException('Conteúdo: $path $problem');

extension on List<MediaKind> {
  List<String> get names => [for (final k in this) k.name];
}
