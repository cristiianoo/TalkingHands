import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:talking_hands/data/content/normalize.dart';
import 'package:talking_hands/data/database/tables.dart';

export 'tables.dart' show MediaKind;

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Categories, Signs, SignMedia, Reviews, Favorites, AppMeta],
)
class AppDatabase extends _$AppDatabase {
  /// Sem [executor], abre o ficheiro da app. Os testes passam uma base de
  /// dados em memória (`NativeDatabase.memory()`).
  new([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'talking_hands'));

  /// Subir sempre que o esquema mudar, e acrescentar o passo em [migration].
  /// Depois: `dart run drift_dev make-migrations` (guarda o esquema em
  /// drift_schemas/ e gera os testes de migração).
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // Passos futuros: `onUpgrade: stepByStep(from1To2: ...)`.
    beforeOpen: (details) async {
      // O SQLite só respeita as chaves estrangeiras (e o CASCADE) com isto.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  // ---------------------------------------------------------------- Leitura

  Future<List<Category>> allCategories() => (select(
    categories,
  )..orderBy([(c) => OrderingTerm(expression: c.position)])).get();

  Future<Sign?> signById(String id) =>
      (select(signs)..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<List<Sign>> signsInCategory(String categoryId) =>
      (select(signs)
            ..where((s) => s.categoryId.equals(categoryId))
            ..orderBy([(s) => OrderingTerm(expression: s.position)]))
          .get();

  Future<List<SignMediaData>> mediaFor(String signId) =>
      (select(signMedia)..where((m) => m.signId.equals(signId))).get();

  /// Pesquisa por palavra, sem acentos nem maiúsculas.
  ///
  /// Encontra palavras que **começam** pelo texto ("ama" → "amarelo") ou que
  /// têm uma palavra a começar por ele ("dia" → "bom dia"). As primeiras
  /// aparecem antes.
  Future<List<Sign>> searchSigns(String query, {int limit = 50}) {
    final key = normalizeForSearch(query);
    if (key.isEmpty) return Future.syncValue(const []);

    // A chave só tem letras, números e espaços (normalizeForSearch tira
    // a pontuação), por isso % e _ nunca chegam ao LIKE.
    final startsWith = signs.searchKey.like('$key%');
    final wordStartsWith = signs.searchKey.like('% $key%');

    return (select(signs)
          ..where((_) => startsWith | wordStartsWith)
          ..orderBy([
            (_) => OrderingTerm.desc(startsWith),
            (s) => OrderingTerm(expression: s.searchKey),
          ])
          ..limit(limit))
        .get();
  }

  // ------------------------------------------------------------- AppMeta

  Future<String?> readMeta(String key) async {
    final row = await (select(
      appMeta,
    )..where((m) => m.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeMeta(String key, String value) => into(appMeta)
      .insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));
}
