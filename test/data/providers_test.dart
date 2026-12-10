import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talking_hands/data/database/app_database.dart';
import 'package:talking_hands/data/providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('contentReadyProvider importa o pacote dos assets', () async {
    final db = AppDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    await container.read(contentReadyProvider.future);

    expect(await db.allCategories(), isNotEmpty);
    expect((await db.searchSigns('mae')).map((s) => s.word), contains('Mãe'));
  });
}
