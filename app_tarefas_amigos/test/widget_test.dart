import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:app_tarefas_amigos/main.dart';
import 'package:app_tarefas_amigos/state/app_state.dart';

void main() {
  testWidgets('abre tela de login', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const TarefasAmigosApp(),
      ),
    );
    expect(find.text('Tarefas entre amigos'), findsOneWidget);
  });
}
