import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/transferencia/transferencia_dto.dart';
import 'package:carteira_app/transferencia/transferencia_repository.dart';
import 'package:carteira_app/transferencia/transferencia_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/carteira_falsa.dart';

void main() {
  // late = "eu preencho antes de usar". Quem preenche é o setUp.
  late CarteiraFalsa carteira;
  late ProviderContainer app;
  late TransferenciaService transferenciaService;

  // Roda antes de CADA teste: todos começam do zero. É o @BeforeEach.
  setUp(() {
    carteira = CarteiraFalsa();
    app = criarApp(carteira);
    transferenciaService = app.read(transferenciaServiceProvider);
  });

  // A Ana (1) manda R$ 10,00 para a loja (3).
  TransferenciaDTO dezReais() =>
      TransferenciaDTO.nova(pagadorId: 1, recebedorId: 3, centavos: 1000);

  // O que está guardado no celular, com as recusadas junto. first = a primeira
  // lista que o watch mandar.
  Future<List<TransferenciaDTO>> verFila() =>
      app.read(transferenciaRepositoryProvider).observar(1).first;

  test('paga: sai da fila', () async {
    carteira.responder = (pedido) async => resposta(201, {'id': 42});

    final paga = await transferenciaService.transferir(dezReais());

    expect(paga, isTrue);
    expect(carteira.pedidos.single.corpo, {
      'value': 10.0,
      'payer': 1,
      'payee': 3,
    });
    expect(await verFila(), isEmpty);
  });

  // O teste mais importante do app. Se ele quebrar, alguém paga duas vezes.
  test('resposta perdida: tenta de novo com a MESMA chave', () async {
    // 1. A internet cai. O app não sabe se a carteira chegou a pagar.
    carteira.responder = (pedido) async => semInternet(pedido);
    final paga = await transferenciaService.transferir(dezReais());

    expect(paga, isFalse);
    expect(await verFila(), hasLength(1)); // guardada, à espera

    // 2. A internet volta, e o app manda o que ficou na fila.
    carteira.responder = (pedido) async => resposta(201, {'id': 42});
    await transferenciaService.enviarPendentes(1);

    // 3. Foram dois pedidos, e a carteira tem que perceber que são o MESMO.
    expect(carteira.pedidos, hasLength(2));
    expect(carteira.pedidos[0].chave, isNotNull);
    expect(carteira.pedidos[1].chave, carteira.pedidos[0].chave);
    expect(await verFila(), isEmpty);
  });

  test('recusada na hora: mostra o motivo e não fica na fila', () async {
    carteira.responder = (pedido) async =>
        resposta(422, {'detail': 'saldo insuficiente'});

    await expectLater(
      transferenciaService.transferir(dezReais()),
      // Espero um ApiException, e COM esta mensagem dentro.
      throwsA(
        isA<ApiException>().having(
          (erro) => erro.mensagem,
          'mensagem',
          'saldo insuficiente',
        ),
      ),
    );

    expect(await verFila(), isEmpty);
  });

  test('recusada depois, sem ninguém olhando: guarda o motivo', () async {
    carteira.responder = (pedido) async => semInternet(pedido);
    await transferenciaService.transferir(dezReais());

    carteira.responder = (pedido) async =>
        resposta(422, {'detail': 'saldo insuficiente'});
    await transferenciaService.enviarPendentes(1);

    final fila = await verFila();
    expect(fila.single.motivoDaRecusa, 'saldo insuficiente');

    // E uma recusada não é enviada de novo.
    await transferenciaService.enviarPendentes(1);
    expect(carteira.pedidos, hasLength(2));
  });
}
