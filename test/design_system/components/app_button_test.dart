import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/app/theme.dart';
import 'package:talking_hands/design_system/components/app_button.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget button, {
  ThemeData? theme,
  double textScale = 1,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(body: Center(child: button)),
    ),
  );
}

/// Cor de fundo efetiva (o botão do Material pinta-a num `Material`).
Color? _background(WidgetTester tester) => tester
    .widget<Material>(
      find
          .descendant(
            of: find.byType(AppButton),
            matching: find.byType(Material),
          )
          .first,
    )
    .color;

void main() {
  testWidgets('mostra a etiqueta e chama onPressed ao tocar', (tester) async {
    var taps = 0;
    await _pump(tester, AppButton(label: 'Começar', onPressed: () => taps++));

    expect(find.text('Começar'), findsOneWidget);
    await tester.tap(find.byType(AppButton));
    await tester.pump();
    expect(taps, 1);
  });

  testWidgets('sem onPressed fica desativado', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const AppButton(label: 'Começar', onPressed: null));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Começar')),
      isSemantics(label: 'Começar', isButton: true, isEnabled: false),
    );
    semantics.dispose();
  });

  testWidgets('a carregar: ignora toques, mostra o indicador e anuncia-o', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await _pump(
      tester,
      AppButton(label: 'Guardar', loading: true, onPressed: () => taps++),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Guardar, a carregar')),
      isSemantics(label: 'Guardar, a carregar'),
    );
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    await tester.pump();
    expect(taps, 0);
    semantics.dispose();
  });

  testWidgets('a carregar mantém a largura e as cores', (tester) async {
    await _pump(tester, AppButton(label: 'Guardar', onPressed: () {}));
    final normalSize = tester.getSize(find.byType(AppButton));
    final normalColor = _background(tester);

    await _pump(
      tester,
      AppButton(label: 'Guardar', loading: true, onPressed: () {}),
    );
    expect(tester.getSize(find.byType(AppButton)), normalSize);
    expect(_background(tester), normalColor);
  });

  testWidgets('alvo de toque de pelo menos 48 dp', (tester) async {
    await _pump(
      tester,
      AppButton(label: 'Ok', variant: AppButtonVariant.quiet, onPressed: () {}),
    );
    final size = tester.getSize(find.byType(AppButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  for (final (name, theme, tokens) in [
    ('claro', AppTheme.light, AppTokens.lightTokens),
    ('escuro', AppTheme.dark, AppTokens.darkTokens),
  ]) {
    testWidgets('principal usa a "luz" e o secundário não tem fundo ($name)', (
      tester,
    ) async {
      await _pump(
        tester,
        AppButton(label: 'Começar', onPressed: () {}),
        theme: theme,
      );
      expect(_background(tester), tokens.light);

      await _pump(
        tester,
        AppButton(
          label: 'Mais tarde',
          variant: AppButtonVariant.secondary,
          onPressed: () {},
        ),
        theme: theme,
      );
      expect(_background(tester), Colors.transparent);
    });
  }

  testWidgets('texto a 200% com ícone não transborda', (tester) async {
    await _pump(
      tester,
      SizedBox(
        width: 280,
        child: AppButton(
          label: 'Continuar para a próxima lição',
          icon: Icons.arrow_forward_rounded,
          expand: true,
          onPressed: () {},
        ),
      ),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
