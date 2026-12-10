import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/catalog/catalog_entries.dart';
import 'package:talking_hands/design_system/catalog/catalog_page.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('o catálogo mostra todos os componentes '
          '(${brightness.name}, texto ${scale}x)', (tester) async {
        // Ecrã muito alto: o ListView constrói todas as entradas de uma vez.
        tester.view.physicalSize = const Size(390, 20000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            home: CatalogPage(
              initialBrightness: brightness,
              initialTextScale: scale,
            ),
          ),
        );
        // Sem pumpAndSettle: o indicador de "a carregar" anima sempre.
        await tester.pump(const Duration(seconds: 1));

        expect(tester.takeException(), isNull);
        for (final entry in catalogEntries) {
          expect(find.text(entry.name), findsOneWidget, reason: entry.name);
        }
      });
    }
  }
}
