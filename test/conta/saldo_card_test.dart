import 'package:carteira_app/conta/saldo_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // testWidgets = teste de TELA. O tester desenha, toca e digita, sem emulador.
  // É o TestBed do Angular.
  testWidgets('o saldo nasce escondido e aparece no toque', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SaldoCard(saldo: 1999))),
    );
    // find procura na tela. findsNothing = não achou nenhum.
    expect(find.textContaining('19,99'), findsNothing);

    // byTooltip é também o que o leitor de tela fala: testa a acessibilidade.
    await tester.tap(find.byTooltip('Mostrar saldo'));
    await tester.pump(); // redesenha. Sem isto, a tela continua a de antes

    expect(find.textContaining('19,99'), findsOneWidget);
  });
}
