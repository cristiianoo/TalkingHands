import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talking_hands/app/app.dart';
import 'package:talking_hands/data/providers.dart';

void main() {
  final container = ProviderContainer();
  // Começa a importar o conteúdo logo no arranque, em paralelo com o
  // primeiro ecrã. Quem precisar dos gestos espera por contentReadyProvider.
  unawaited(container.read(contentReadyProvider.future));

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const TalkingHandsApp(),
    ),
  );
}
