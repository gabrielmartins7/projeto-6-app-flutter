import 'package:carteira_app/transferencia/transferencia_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/carteira_falsa.dart';

void main() {
  late CarteiraFalsa carteira;

  // Abre a tela com R$ 50,00 de saldo, preenche os campos e toca no botão.
  Future<void> preencher(
    WidgetTester tester, {
    required String conta,
    required String valor,
  }) async {
    carteira = CarteiraFalsa();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: criarApp(carteira),
        child: const MaterialApp(home: TransferenciaPage(saldo: 5000)),
      ),
    );
    await tester.enterText(find.byType(TextFormField).first, conta);
    await tester.enterText(find.byType(TextFormField).last, valor);
    await tester.tap(find.widgetWithText(FilledButton, 'Transferir'));
    await tester.pumpAndSettle(); // espera as animações terminarem
  }

  testWidgets('não deixa transferir mais do que tem', (tester) async {
    await preencher(tester, conta: '3', valor: '50,01');

    expect(find.text('O valor é maior que o seu saldo'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('campos errados mostram o que falta', (tester) async {
    await preencher(tester, conta: '', valor: 'abc');

    expect(find.text('Informe o número da conta'), findsOneWidget);
    expect(find.text('Informe um valor, como 10,50'), findsOneWidget);
  });

  testWidgets('pergunta antes, e cancelar não envia nada', (tester) async {
    await preencher(tester, conta: '3', valor: '50');
    expect(find.textContaining('para a conta 3'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(carteira.pedidos, isEmpty);
  });
}
