import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/app/app.dart';
import 'package:talking_hands/app/theme.dart';
import 'package:talking_hands/design_system/catalog/catalog_page.dart';
import 'package:talking_hands/design_system/components/glass_nav_bar.dart';

Future<ProviderContainer> _pumpApp(WidgetTester tester) async {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const TalkingHandsApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

/// O título de cada página aparece em vários sítios (título grande, título
/// pequeno e separador), por isso tocamos especificamente na barra.
Future<void> _tapTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(GlassNavBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('arranca na página inicial', (tester) async {
    await _pumpApp(tester);
    expect(find.text('Lições'), findsOneWidget);
  });

  testWidgets('a barra de navegação muda de separador', (tester) async {
    await _pumpApp(tester);

    await _tapTab(tester, 'Gestuário');
    expect(find.text('Letras'), findsOneWidget);

    await _tapTab(tester, 'Definições');
    expect(find.text('Aparência'), findsOneWidget);
  });

  testWidgets('escolher o modo escuro atualiza o tema', (tester) async {
    final container = await _pumpApp(tester);

    await _tapTab(tester, 'Definições');
    await tester.tap(find.text('Escuro'));
    await tester.pumpAndSettle();

    expect(container.read(themeModeProvider), ThemeMode.dark);
  });

  testWidgets('em debug, as Definições abrem o catálogo', (tester) async {
    await _pumpApp(tester);

    await _tapTab(tester, 'Definições');
    final tile = find.text('Catálogo de componentes');
    await tester.scrollUntilVisible(tile, 200);
    await tester.tap(tile);
    // Sem pumpAndSettle: o catálogo tem um indicador que anima sempre.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(CatalogPage), findsOneWidget);
    expect(find.byType(GlassNavBar), findsNothing);
  });
}
