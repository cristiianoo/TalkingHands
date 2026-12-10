import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/design_system/tokens/app_dimensions.dart';
import 'package:talking_hands/design_system/tokens/app_tokens.dart';

/// Campo de pesquisa (Gestuário).
///
/// Mostra o botão de limpar só quando há texto. Ao limpar, avisa [onChanged]
/// com `''`, para a lista voltar ao estado inicial.
class SearchField extends StatefulWidget {
  const new({
    required this.onChanged,
    this.hint = 'Procurar gestos',
    this.controller,
    this.autofocus = false,
    super.key,
  });

  final ValueChanged<String> onChanged;
  final String hint;

  /// Opcional: se não for dado, o campo cria e gere o seu.
  final TextEditingController? controller;

  final bool autofocus;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  TextEditingController? _own;
  TextEditingController get _controller => widget.controller ?? _own!;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) _own = TextEditingController();
    _controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(SearchField old) {
    super.didUpdateWidget(old);
    if (old.controller == widget.controller) return;
    (old.controller ?? _own)?.removeListener(_rebuild);
    if (widget.controller == null) {
      _own ??= TextEditingController();
    }
    _controller.addListener(_rebuild);
  }

  @override
  void dispose() {
    _controller.removeListener(_rebuild);
    _own?.dispose();
    super.dispose();
  }

  // O botão de limpar depende do texto: reconstrói quando ele muda.
  void _rebuild() => setState(() {});

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(AppRadius.m)),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      onChanged: widget.onChanged,
      textInputAction: TextInputAction.search,
      // Palavras em português com acentos: o corretor atrapalha a pesquisa.
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: [LengthLimitingTextInputFormatter(60)],
      style: textTheme.bodyLarge?.copyWith(color: t.textPrimary),
      cursorColor: t.primary,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: textTheme.bodyLarge?.copyWith(color: t.textSecondary),
        filled: true,
        fillColor: t.surface,
        prefixIcon: Icon(Icons.search_rounded, color: t.textSecondary),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Limpar pesquisa',
                icon: Icon(Icons.close_rounded, color: t.textSecondary),
                onPressed: _clear,
              ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.m,
        ),
        border: border(t.outline),
        enabledBorder: border(t.outline),
        // Foco bem visível: contorno mais grosso na cor de interação.
        focusedBorder: border(t.primary, 2),
      ),
    );
  }
}
