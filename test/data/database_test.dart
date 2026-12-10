import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talking_hands/data/content/content_bundle.dart';
import 'package:talking_hands/data/content/content_importer.dart';
import 'package:talking_hands/data/database/app_database.dart';

ContentBundle _bundle(int version, List<(String, String, String)> signs) =>
    ContentBundle(
      version: version,
      categories: [
        for (final category in {for (final s in signs) s.$3})
          ContentCategory(id: category, name: category.toUpperCase()),
      ],
      signs: [
        for (final (id, word, category) in signs)
          ContentSign(
            id: id,
            word: word,
            categoryId: category,
            media: [
              ContentMedia(
                kind: MediaKind.video,
                uri: 'video/$id.mp4',
                credit: 'Provisório',
              ),
            ],
          ),
      ],
    );

void main() {
  late AppDatabase db;
  late ContentImporter importer;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    importer = ContentImporter(db);
  });
  tearDown(() => db.close());

  group('ContentImporter', () {
    test(
      'importa categorias, gestos (com chave de pesquisa) e media',
      () async {
        final imported = await importer.importIfNewer(
          _bundle(1, [('mae', 'Mãe', 'familia'), ('azul', 'Azul', 'cores')]),
        );

        expect(imported, isTrue);
        expect((await db.allCategories()).map((c) => c.id), [
          'familia',
          'cores',
        ]);
        final mae = await db.signById('mae');
        expect(mae?.searchKey, 'mae');
        expect(mae?.position, 0);
        expect((await db.mediaFor('mae')).single.uri, 'video/mae.mp4');
        expect(await db.readMeta(ContentImporter.versionKey), '1');
      },
    );

    test('a mesma versão não volta a importar', () async {
      await importer.importIfNewer(_bundle(1, [('azul', 'Azul', 'cores')]));
      final again = await importer.importIfNewer(
        _bundle(1, [('verde', 'Verde', 'cores')]),
      );

      expect(again, isFalse);
      expect(await db.signById('verde'), isNull);
    });

    test('versão nova: atualiza, remove e mantém os favoritos', () async {
      await importer.importIfNewer(
        _bundle(1, [('azul', 'Azul', 'cores'), ('roxo', 'Roxo', 'cores')]),
      );
      await db
          .into(db.favorites)
          .insert(FavoritesCompanion.insert(signId: 'azul'));
      await db
          .into(db.favorites)
          .insert(FavoritesCompanion.insert(signId: 'roxo'));
      await db
          .into(db.reviews)
          .insert(
            ReviewsCompanion.insert(signId: 'azul', dueAt: DateTime(2027)),
          );

      // v2: "Azul" muda de nome e de categoria; "Roxo" sai; entra "Verde".
      await importer.importIfNewer(
        _bundle(2, [
          ('azul', 'Azul-celeste', 'tons'),
          ('verde', 'Verde', 'tons'),
        ]),
      );

      final azul = await db.signById('azul');
      expect(azul?.word, 'Azul-celeste');
      expect(azul?.searchKey, 'azul celeste');
      expect(azul?.categoryId, 'tons');
      expect(await db.signById('roxo'), isNull);
      expect(await db.signById('verde'), isNotNull);
      // A categoria antiga, agora vazia, saiu.
      expect((await db.allCategories()).map((c) => c.id), ['tons']);

      // Favorito e revisão do gesto que ficou mantêm-se; os do que saiu não.
      final favorites = await db.select(db.favorites).get();
      expect(favorites.map((f) => f.signId), ['azul']);
      expect((await db.select(db.reviews).get()).single.signId, 'azul');
      // Media substituídos, sem duplicados.
      expect(await db.mediaFor('azul'), hasLength(1));
    });

    test('se algo falhar a meio, nada fica importado', () async {
      // Gesto numa categoria que não vem no pacote: a FK falha.
      const broken = ContentBundle(
        version: 1,
        categories: [],
        signs: [ContentSign(id: 'x', word: 'X', categoryId: 'nada')],
      );

      await expectLater(importer.importIfNewer(broken), throwsA(anything));
      expect(await db.signById('x'), isNull);
      expect(await db.readMeta(ContentImporter.versionKey), isNull);
    });
  });

  group('searchSigns', () {
    setUp(() async {
      await importer.importIfNewer(
        _bundle(1, [
          ('mae', 'Mãe', 'familia'),
          ('avo-feminino', 'Avó', 'familia'),
          ('avo-masculino', 'Avô', 'familia'),
          ('bom-dia', 'Bom dia', 'cumprimentos'),
          ('dia', 'Dia', 'tempo'),
          ('segunda-feira', 'Segunda-feira', 'dias'),
          ('cem-porcento', '100%', 'numeros'),
        ]),
      );
    });

    Future<List<String>> search(String q) async => [
      for (final s in await db.searchSigns(q)) s.id,
    ];

    test('ignora acentos e maiúsculas', () async {
      expect(await search('MAE'), ['mae']);
      expect(await search('avo'), ['avo-feminino', 'avo-masculino']);
    });

    test('quem começa pelo texto aparece primeiro', () async {
      expect(await search('dia'), ['dia', 'bom-dia']);
    });

    test('encontra o início de qualquer palavra', () async {
      expect(await search('feira'), ['segunda-feira']);
    });

    test('vazio ou só pontuação não devolve nada', () async {
      expect(await search(''), isEmpty);
      expect(await search('  ?! '), isEmpty);
    });

    test('% e _ não funcionam como curingas do LIKE', () async {
      expect(await search('%'), isEmpty);
      expect(await search('_'), isEmpty);
      expect(await search('m_e'), isEmpty);
    });
  });

  test('as chaves estrangeiras estão ativas', () async {
    await expectLater(
      db.into(db.favorites).insert(FavoritesCompanion.insert(signId: 'nada')),
      throwsA(isA<SqliteException>()),
    );
  });

  test('ordem dentro da categoria', () async {
    await importer.importIfNewer(
      _bundle(1, [('c', 'C', 'letras'), ('a', 'A', 'letras')]),
    );
    final ids = [for (final s in await db.signsInCategory('letras')) s.id];
    expect(ids, ['c', 'a']);
  });

  test('tipo do enum é guardado como texto', () async {
    await importer.importIfNewer(_bundle(1, [('a', 'A', 'letras')]));
    final raw = await db
        .customSelect('SELECT kind FROM sign_media')
        .getSingle();
    expect(raw.read<String>('kind'), 'video');
  });
}
