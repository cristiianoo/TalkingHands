import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

enum AppButtonVariant {
  /// A ação principal do ecrã, na cor *luz*. **Só uma por ecrã** (DeafSpace:
  /// uma luz chama a atenção; várias deixam de chamar).
  primary,

  /// Ações alternativas ("Ver mais tarde"): contorno na cor de interação.
  secondary,

  /// Ações de pouco peso ("Saltar", "Cancelar"): só texto.
  quiet,
}

/// Botão do design system.
///
/// Este componente é o **exemplo do padrão** para os outros:
/// 1. as cores vêm só de `context.tokens`; os tamanhos de `AppSpacing`,
///    `AppRadius` e `AppMotion`;
/// 2. os estados (premido, foco, desativado) resolvem-se com
///    `WidgetStateProperty`, em vez de `if`s espalhados pelo `build`;
/// 3. assenta num botão do Material, que já trata do foco pelo teclado,
///    das `Semantics` e do cursor;
/// 4. respeita `MediaQuery.disableAnimationsOf` e o texto a 200%.
class AppButton extends StatefulWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    super.key,
  });

  final String label;

  /// `null` desativa o botão.
  final VoidCallback? onPressed;

  final AppButtonVariant variant;

  /// Ícone opcional antes da etiqueta.
  final IconData? icon;

  /// Mostra um indicador no lugar da etiqueta e ignora toques. O botão mantém
  /// a largura e as cores (não parece desativado) e anuncia "a carregar".
  final bool loading;

  /// Ocupa a largura toda (ação principal no fundo de um ecrã).
  final bool expand;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  /// Valores próprios deste componente (não são tokens partilhados).
  static const _iconSize = 20.0;
  static const _pressedScale = 0.97;
  static const _spinnerStroke = 2.0;
  static const _focusRingWidth = 2.0;

  /// O botão do Material publica aqui os seus estados (premido, foco...).
  /// Ouvimo-lo para o efeito de "afundar" ao premir.
  final _states = WidgetStatesController();
  var _pressed = false;

  @override
  void initState() {
    super.initState();
    _states.addListener(_onStatesChanged);
  }

  /// Só reconstrói quando "premido" muda. Os outros estados (como
  /// "desativado") são publicados pelo botão a meio do seu próprio build,
  /// e reagir a eles aí daria erro.
  void _onStatesChanged() {
    final pressed = _states.value.contains(WidgetState.pressed);
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  void dispose() {
    _states
      ..removeListener(_onStatesChanged)
      ..dispose();
    super.dispose();
  }

  void _handlePressed() {
    unawaited(HapticFeedback.lightImpact());
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final colors = _colorsFor(widget.variant, context.tokens);
    final enabled = widget.onPressed != null && !widget.loading;

    Widget button = FilledButton(
      statesController: _states,
      onPressed: enabled ? _handlePressed : null,
      style: _style(context, colors),
      child: _content(colors),
    );
    if (widget.expand) {
      button = SizedBox(width: double.infinity, child: button);
    }

    return AnimatedScale(
      scale: _pressed ? _pressedScale : 1,
      duration: reduceMotion ? Duration.zero : AppMotion.fast,
      curve: AppMotion.standard,
      child: button,
    );
  }

  ButtonStyle _style(BuildContext context, _VariantColors c) {
    final t = context.tokens;

    // A carregar, o botão do Material fica desativado (ignora toques), mas
    // não deve *parecer* desativado: só conta como "apagado" sem loading.
    bool off(Set<WidgetState> s) =>
        s.contains(WidgetState.disabled) && !widget.loading;
    final offForeground = t.textPrimary.withValues(alpha: 0.38);

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (s) => off(s) && c.background != Colors.transparent
            ? t.textPrimary.withValues(alpha: 0.08)
            : c.background,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (s) => off(s) ? offForeground : c.foreground,
      ),
      iconColor: WidgetStateProperty.resolveWith(
        (s) => off(s) ? offForeground : c.foreground,
      ),
      // Sem "onda" (DeafSpace): só um véu discreto sobre o botão.
      overlayColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.pressed)) {
          return c.foreground.withValues(alpha: 0.12);
        }
        if (s.contains(WidgetState.hovered) ||
            s.contains(WidgetState.focused)) {
          return c.foreground.withValues(alpha: 0.08);
        }
        return null;
      }),
      // Anel de foco bem visível para quem navega com teclado ou comando.
      side: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.focused)) {
          return BorderSide(color: t.primary, width: _focusRingWidth);
        }
        final border = c.border;
        if (border == null) return null;
        return BorderSide(color: off(s) ? t.outline : border);
      }),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.m)),
        ),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.m),
      ),
      // Alvo de toque mínimo de 48 dp.
      minimumSize: const WidgetStatePropertyAll(Size.square(AppSpacing.xxxl)),
      textStyle: WidgetStatePropertyAll(
        Theme.of(context).textTheme.labelLarge
            ?.copyWith(fontWeight: FontWeight.w600),
      ),
      iconSize: const WidgetStatePropertyAll(_iconSize),
      elevation: const WidgetStatePropertyAll(0),
      animationDuration: AppMotion.fast,
      // A vibração é nossa (_handlePressed); evita o "clique" em duplicado.
      enableFeedback: false,
    );
  }

  Widget _content(_VariantColors c) {
    final label = Text(widget.label, textAlign: TextAlign.center);
    final icon = widget.icon;
    final content = icon == null
        ? label
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon),
              const SizedBox(width: AppSpacing.s),
              Flexible(child: label),
            ],
          );

    return Semantics(
      label: widget.loading ? '${widget.label}, a carregar' : widget.label,
      excludeSemantics: true,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Esconde a etiqueta sem a tirar do layout: a largura não salta.
          Visibility(
            visible: !widget.loading,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: content,
          ),
          if (widget.loading)
            SizedBox.square(
              dimension: _iconSize,
              child: CircularProgressIndicator(
                strokeWidth: _spinnerStroke,
                color: c.foreground,
              ),
            ),
        ],
      ),
    );
  }
}

/// Cores de cada variante, tiradas dos tokens.
///
/// Os pares texto/fundo usados aqui (`onLight` sobre `light`, `primary` sobre
/// `background`) já estão em `AppTokens.textPairs`, por isso o teste de
/// contraste cobre este botão.
typedef _VariantColors = ({Color background, Color foreground, Color? border});

_VariantColors _colorsFor(AppButtonVariant variant, AppTokens t) =>
    switch (variant) {
      AppButtonVariant.primary => (
        background: t.light,
        foreground: t.onLight,
        border: null,
      ),
      AppButtonVariant.secondary => (
        background: Colors.transparent,
        foreground: t.primary,
        border: t.primary,
      ),
      AppButtonVariant.quiet => (
        background: Colors.transparent,
        foreground: t.primary,
        border: null,
      ),
    };
