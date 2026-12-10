/// Chave de pesquisa: minúsculas, sem acentos, sem pontuação e com os
/// espaços normalizados.
///
/// Guarda-se na base de dados ao importar (`signs.search_key`) e aplica-se
/// também ao texto que a pessoa escreve, para "mae", "Mãe" e "MÃE"
/// encontrarem o mesmo gesto.
///
/// ```dart
/// normalizeForSearch('  Bom-Dia! ') // 'bom dia'
/// normalizeForSearch('Açúcar')      // 'acucar'
/// ```
String normalizeForSearch(String input) {
  final out = StringBuffer();
  var pendingSpace = false;

  for (final rune in input.toLowerCase().runes) {
    // Acentos "soltos" (texto em forma decomposta, NFD): ignorar.
    if (rune >= 0x0300 && rune <= 0x036F) continue;

    final char = String.fromCharCode(rune);
    final base = _withoutDiacritics[char] ?? char;

    if (_isLetterOrDigit(base)) {
      if (pendingSpace && out.isNotEmpty) out.write(' ');
      pendingSpace = false;
      out.write(base);
    } else {
      // Espaços, hífenes e pontuação separam palavras.
      pendingSpace = true;
    }
  }
  return out.toString();
}

bool _isLetterOrDigit(String char) {
  final c = char.codeUnitAt(0);
  return (c >= 0x61 && c <= 0x7A) || // a-z
      (c >= 0x30 && c <= 0x39) || // 0-9
      // Outras letras (fora do português) mantêm-se; símbolos como «, » ou
      // o travessão não têm maiúscula/minúscula e separam palavras.
      (c > 0x7F && char.toUpperCase() != char.toLowerCase());
}

/// Letras acentuadas do português (e algumas vizinhas) → letra base.
const _withoutDiacritics = {
  'à': 'a', 'á': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', //
  'ç': 'c',
  'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', //
  'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i', //
  'ñ': 'n',
  'ò': 'o', 'ó': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
  'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u', //
  'ý': 'y', 'ÿ': 'y',
};
