import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talking_hands/data/content/content_bundle.dart';
import 'package:talking_hands/data/content/content_importer.dart';
import 'package:talking_hands/data/database/app_database.dart';

/// Caminho do pacote de conteúdo nos assets.
const contentAsset = 'assets/content/content.json';

/// A base de dados da app. Uma só instância, fechada com o `ProviderScope`.
///
/// Nos testes, substitui-se por uma em memória:
/// `databaseProvider.overrideWithValue(AppDatabase(NativeDatabase.memory()))`.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Garante que o conteúdo do pacote está na base de dados.
///
/// Os ecrãs que leem gestos esperam por isto (`ref.watch(...)` mostra um
/// indicador enquanto carrega). Só a primeira abertura depois de uma versão
/// nova do conteúdo é que importa; as outras terminam logo.
final contentReadyProvider = FutureProvider<void>((ref) async {
  final db = ref.watch(databaseProvider);
  final source = await rootBundle.loadString(contentAsset);
  await ContentImporter(db).importIfNewer(ContentBundle.parse(source));
});
