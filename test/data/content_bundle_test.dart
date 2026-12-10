import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:talking_hands/data/content/content_bundle.dart';
import 'package:talking_hands/data/database/tables.dart';

String _json(Object value) => jsonEncode(value);

Matcher _formatError(String containing) => throwsA(
  isA<FormatException>().having(
    (e) => e.message,
    'message',
    contains(containing),
  ),
);

void main() {
  final valid = {
    'version': 2,
    'categories': [
      {'id': 'cores', 'name': 'Cores'},
    ],
    'signs': [
      {
        'id': 'amarelo',
        'word': 'Amarelo',
        'category': 'cores',
        'description': 'Descrição',
        'media': [
          {'kind': 'video', 'uri': 'https://exemplo/amarelo.mp4'},
        ],
      },
      {'id': 'azul', 'word': 'Azul', 'category': 'cores'},
    ],
  };

  test('lê um pacote válido', () {
    final bundle = ContentBundle.parse(_json(valid));

    expect(bundle.version, 2);
    expect(bundle.categories.single.name, 'Cores');
    expect(bundle.signs.map((s) => s.id), ['amarelo', 'azul']);
    expect(bundle.signs.first.media.single.kind, MediaKind.video);
    expect(bundle.signs.last.media, isEmpty);
    expect(bundle.signs.last.description, isNull);
  });

  test('JSON partido', () {
    expect(() => ContentBundle.parse('{'), _formatError('JSON inválido'));
  });

  test('faltam campos de topo', () {
    expect(
      () => ContentBundle.parse(_json({'version': 1})),
      _formatError('faltam'),
    );
  });

  test('a mensagem diz onde está o erro', () {
    final broken = {
      ...valid,
      'signs': [
        {'id': 'azul', 'word': 'Azul', 'category': 'cores'},
        {'id': 'verde', 'word': 'Verde', 'category': 'naoexiste'},
      ],
    };
    expect(
      () => ContentBundle.parse(_json(broken)),
      _formatError('signs[1].category'),
    );
  });

  test('ids repetidos', () {
    final broken = {
      ...valid,
      'signs': [
        {'id': 'azul', 'word': 'Azul', 'category': 'cores'},
        {'id': 'azul', 'word': 'Azul escuro', 'category': 'cores'},
      ],
    };
    expect(() => ContentBundle.parse(_json(broken)), _formatError('repetido'));
  });

  test('ids com acentos ou maiúsculas são recusados', () {
    for (final id in ['Mãe', 'mãe', 'bom dia', '-a', 'a--b']) {
      final broken = {
        ...valid,
        'signs': [
          {'id': id, 'word': 'X', 'category': 'cores'},
        ],
      };
      expect(
        () => ContentBundle.parse(_json(broken)),
        _formatError('não é válido'),
        reason: id,
      );
    }
  });

  test('tipo de media desconhecido', () {
    final broken = {
      ...valid,
      'signs': [
        {
          'id': 'azul',
          'word': 'Azul',
          'category': 'cores',
          'media': [
            {'kind': 'gif', 'uri': 'x'},
          ],
        },
      ],
    };
    expect(
      () => ContentBundle.parse(_json(broken)),
      _formatError('signs[0].media[0].kind'),
    );
  });

  test('o pacote provisório da app é válido', () {
    final source = File('assets/content/content.json').readAsStringSync();
    final bundle = ContentBundle.parse(source);

    expect(bundle.signs, isNotEmpty);
    // Cada categoria tem pelo menos um gesto.
    for (final c in bundle.categories) {
      expect(bundle.signs.where((s) => s.categoryId == c.id), isNotEmpty);
    }
  });
}
