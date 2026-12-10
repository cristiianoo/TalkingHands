import 'package:drift/drift.dart';

// Esquema da base de dados local (Drift/SQLite).
//
// Duas famílias de tabelas:
// - **Conteúdo** (Categories, Signs, SignMedia): vem do pacote JSON e é
//   reescrito a cada versão nova do conteúdo.
// - **Dados de quem usa a app** (Reviews, Favorites): nunca vêm do JSON.
//   Apontam para Signs com `ON DELETE CASCADE`: se um gesto sair do
//   conteúdo, os dados dele saem também, sem ficarem órfãos.
//
// Mudar uma tabela obriga a subir `schemaVersion` e a escrever a migração
// (ver lib/data/database/app_database.dart).

/// Categoria do Gestuário ("Letras", "Cores", "Família"...).
class Categories extends Table {
  /// Identificador estável em minúsculas, sem acentos (`cores`).
  TextColumn get id => text()();
  TextColumn get name => text()();

  /// Ordem de apresentação (a do ficheiro de conteúdo).
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Um gesto: uma palavra, letra ou número em LGP.
@TableIndex(name: 'signs_search_key', columns: {#searchKey})
@TableIndex(name: 'signs_category', columns: {#categoryId})
class Signs extends Table {
  /// Identificador estável, usado nos endereços (`/gesto/amarelo`).
  TextColumn get id => text()();
  TextColumn get word => text()();

  /// `normalizeForSearch(word)`, calculado ao importar.
  TextColumn get searchKey => text()();
  TextColumn get categoryId => text().references(Categories, #id)();

  /// Descrição do gesto em texto: alternativa ao vídeo.
  TextColumn get description => text().nullable()();

  /// Ordem dentro da categoria.
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

enum MediaKind { video, image }

/// Vídeos e imagens de um gesto (pode ter vários: ângulos, variantes).
class SignMedia extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get signId =>
      text().references(Signs, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => textEnum<MediaKind>()();

  /// Caminho de asset ou URL. Os ficheiros não estão no repositório.
  TextColumn get uri => text()();

  /// Quem gravou o gesto (crédito mostrado na app).
  TextColumn get credit => text().nullable()();
}

/// Estado da repetição espaçada (SM-2) de cada gesto já estudado.
/// Usada a partir da Fase 3.
class Reviews extends Table {
  TextColumn get signId =>
      text().references(Signs, #id, onDelete: KeyAction.cascade)();

  /// Facilidade: começa em 2.5 e nunca desce abaixo de 1.3 (regra do SM-2).
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get intervalDays => integer().withDefault(const Constant(0))();

  /// Respostas certas seguidas.
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  DateTimeColumn get dueAt => dateTime()();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {signId};
}

/// Gestos marcados como favoritos.
class Favorites extends Table {
  TextColumn get signId =>
      text().references(Signs, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {signId};
}

/// Pares chave/valor da app (por exemplo, a versão do conteúdo importado).
class AppMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
