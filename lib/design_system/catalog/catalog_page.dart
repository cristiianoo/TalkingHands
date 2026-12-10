import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoSlidingSegmentedControl, CupertinoTheme, CupertinoThemeData;
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/app/theme.dart';
import 'package:talking_hands/design_system/catalog/catalog_entries.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

/// Catálogo dos componentes (rota `/dev/catalogo`, **só em debug**).
///
/// Mostra cada componente nos seus estados, com troca de tema e de tamanho de
/// texto, sem mexer nas definições da app.
class CatalogPage extends StatefulWidget {
  const new({
    super.key,
    this.initialBrightness = Brightness.light,
    this.initialTextScale = 1,
  });

  /// Valores iniciais: a skill `/screens` usa-os para capturar variantes.
  final Brightness initialBrightness;
  final double initialTextScale;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  late Brightness _brightness = widget.initialBrightness;
  late double _textScale = widget.initialTextScale;

  @override
  Widget build(BuildContext context) {
    final theme = _brightness == Brightness.light
        ? AppTheme.light
        : AppTheme.dark;

    // A MaterialApp define um CupertinoTheme com o brilho do tema da app; o
    // Theme local não o muda. Sobrepõe-se também, para os controlos Cupertino
    // seguirem o modo escolhido aqui.
    return CupertinoTheme(
      data: CupertinoThemeData(brightness: _brightness),
      child: Theme(
        data: theme,
        child: Builder(
          builder: (context) {
            final t = context.tokens;
            final textTheme = Theme.of(context).textTheme;
            return Scaffold(
              backgroundColor: t.background,
              appBar: AppBar(
                title: const Text('Catálogo'),
                backgroundColor: t.background,
                foregroundColor: t.textPrimary,
                surfaceTintColor: Colors.transparent,
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(56),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.l,
                      0,
                      AppSpacing.l,
                      AppSpacing.s,
                    ),
                    child: Row(
                      spacing: AppSpacing.s,
                      children: [
                        Expanded(
                          child: CupertinoSlidingSegmentedControl<Brightness>(
                            groupValue: _brightness,
                            onValueChanged: (v) =>
                                setState(() => _brightness = v ?? _brightness),
                            children: const {
                              Brightness.light: Text('Claro'),
                              Brightness.dark: Text('Escuro'),
                            },
                          ),
                        ),
                        Expanded(
                          child: CupertinoSlidingSegmentedControl<double>(
                            groupValue: _textScale,
                            onValueChanged: (v) =>
                                setState(() => _textScale = v ?? _textScale),
                            children: <double, Widget>{
                              1.0: const Text('Texto 1×'),
                              2.0: const Text('2×'),
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              body: MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(_textScale)),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l,
                    AppSpacing.l,
                    AppSpacing.l,
                    AppSpacing.xxxl,
                  ),
                  children: [
                    for (final entry in catalogEntries) ...[
                      Semantics(
                        header: true,
                        child: Text(
                          entry.name,
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        entry.description,
                        style: textTheme.bodyMedium?.copyWith(
                          color: t.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.m),
                      for (final (label, build) in entry.examples) ...[
                        Text(
                          label,
                          style: textTheme.labelMedium?.copyWith(
                            color: t.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Builder(builder: build),
                        ),
                        const SizedBox(height: AppSpacing.m),
                      ],
                      const Divider(height: AppSpacing.xxl),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
