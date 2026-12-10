import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/app/theme.dart';

/// Monta [child] numa app com o tema do Talking Hands.
///
/// [textScale] simula o tamanho de letra do sistema (2.0 = 200%).
Future<void> pumpThemed(
  WidgetTester tester,
  Widget child, {
  ThemeData? theme,
  double textScale = 1,
  bool scroll = false,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppTheme.light,
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(
        body: scroll
            ? SingleChildScrollView(child: child)
            : Center(child: child),
      ),
    ),
  );
}

/// Os dois temas, para testes que correm em claro e em escuro.
final Map<String, ThemeData> themes = {
  'claro': AppTheme.light,
  'escuro': AppTheme.dark,
};
