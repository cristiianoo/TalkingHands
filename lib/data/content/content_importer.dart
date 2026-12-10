import 'package:drift/drift.dart';
import 'package:talking_hands/data/content/content_bundle.dart';
import 'package:talking_hands/data/content/normalize.dart';
import 'package:talking_hands/data/database/app_database.dart';

/// Copia o pacote de conteúdo para a base de dados.
///
/// - Só importa se a versão do pacote for **mais recente** do que a já
///   importada (abrir a app não reescreve a base de dados sempre).
/// - Corre numa transação: ou entra tudo, ou nada.
/// - Os dados de quem usa a app (favoritos, revisões) mantêm-se nos gestos
///   que continuam no conteúdo. Os de gestos removidos saem por CASCADE.
class ContentImporter {
  const new(this._db);

  final AppDatabase _db;

  static const versionKey = 'content_version';

  /// Devolve `true` se importou, `false` se a base de dados já estava em dia.
  Future<bool> importIfNewer(ContentBundle bundle) async {
    final current = int.tryParse(await _db.readMeta(versionKey) ?? '') ?? 0;
    if (bundle.version <= current) return false;

    await _db.transaction(() async {
      final signIds = [for (final s in bundle.signs) s.id];
      final categoryIds = [for (final c in bundle.categories) c.id];

      // 1. Saem os gestos que já não existem.
      await (_db.delete(_db.signs)..where((s) => s.id.isNotIn(signIds))).go();

      // 2. Entra ou atualiza o resto. Upsert (e não apagar e inserir) para
      //    não disparar o CASCADE sobre favoritos e revisões.
      await _db.batch((b) {
        for (final (i, c) in bundle.categories.indexed) {
          b.insert(
            _db.categories,
            CategoriesCompanion.insert(id: c.id, name: c.name, position: i),
            onConflict: DoUpdate(
              (_) =>
                  CategoriesCompanion(name: Value(c.name), position: Value(i)),
            ),
          );
        }
        for (final (i, s) in bundle.signs.indexed) {
          final row = SignsCompanion.insert(
            id: s.id,
            word: s.word,
            searchKey: normalizeForSearch(s.word),
            categoryId: s.categoryId,
            description: Value(s.description),
            position: i,
          );
          b.insert(_db.signs, row, onConflict: DoUpdate((_) => row));
        }
      });

      // 3. Só agora saem as categorias antigas: um gesto pode ter acabado
      //    de mudar para uma categoria nova (chave estrangeira).
      await (_db.delete(
        _db.categories,
      )..where((c) => c.id.isNotIn(categoryIds))).go();

      // 4. Os media não têm dados de quem usa a app: substituem-se.
      await _db.delete(_db.signMedia).go();
      await _db.batch((b) {
        b.insertAll(_db.signMedia, [
          for (final s in bundle.signs)
            for (final m in s.media)
              SignMediaCompanion.insert(
                signId: s.id,
                kind: m.kind,
                uri: m.uri,
                credit: Value(m.credit),
              ),
        ]);
      });

      await _db.writeMeta(versionKey, '${bundle.version}');
    });
    return true;
  }
}
