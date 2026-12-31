import 'dart:async';

import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/carteira_falsa.dart';

void main() {
  late CarteiraFalsa carteira;
  late ProviderContainer app;

  // Os tokens de cada login. Depois de entrar, o acesso é o "velho".
  final velho = 'Bearer ${tokenDe(1, 'velho')}';
  final novo = 'Bearer ${tokenDe(1, 'novo')}';

  // setUp roda antes de CADA teste. É o @BeforeEach.
  setUp(() async {
    carteira = CarteiraFalsa();
    app = criarApp(carteira);

    carteira.responder = (pedido) async =>
        resposta(200, {'token': tokenDe(1, 'velho'), 'tokenDeRenovacao': 'r1'});
    await app.read(sessaoProvider.notifier).entrar('ana@exemplo.com', 'x');
    carteira.pedidos.clear(); // o login não interessa aos testes
  });

  // A carteira que recusa o token velho e entrega um novo a quem renovar.
  Future<ResponseBody> soAceitaONovo(RequestOptions pedido) async {
    if (pedido.path == '/login/renovar') {
      return resposta(200, {
        'token': tokenDe(1, 'novo'),
        'tokenDeRenovacao': 'r2',
      });
    }
    return pedido.headers['Authorization'] == novo
        ? resposta(200, {'saldo': 10})
        : resposta(401, {'detail': 'token vencido'});
  }

  test('token vencido: renova e repete, sem a tela saber', () async {
    carteira.responder = soAceitaONovo;

    final conta = await app.read(apiClientProvider).get('/usuarios/1/conta');

    expect(conta, {'saldo': 10});
    expect(
      [for (final pedido in carteira.pedidos) (pedido.endereco, pedido.token)],
      [
        ('GET /usuarios/1/conta', velho),
        ('POST /login/renovar', null), // sem o token vencido
        ('GET /usuarios/1/conta', novo),
      ],
    );
  });

  test('dois pedidos vencidos juntos renovam uma vez só', () async {
    carteira.responder = soAceitaONovo;
    final apiClient = app.read(apiClientProvider);

    await Future.wait([
      apiClient.get('/usuarios/1/conta'),
      apiClient.get('/usuarios/1/extrato'),
    ]);

    // Duas renovações usariam o mesmo token de renovação duas vezes, e a
    // carteira acharia que ele foi roubado.
    final renovacoes = carteira.pedidos.where(
      (pedido) => pedido.endereco == 'POST /login/renovar',
    );
    expect(renovacoes, hasLength(1));
  });

  test('a carteira não renova mais: a pessoa volta para o login', () async {
    carteira.responder = (pedido) async => resposta(401, {'detail': 'não'});

    // throwsA = "espero que lance isto". É o assertThrows.
    await expectLater(
      app.read(apiClientProvider).get('/usuarios/1/conta'),
      throwsA(isA<ApiException>()),
    );

    expect(app.read(sessaoProvider), isNull);
  });

  test('sem internet na renovação, a pessoa continua dentro', () async {
    carteira.responder = (pedido) async => pedido.path == '/login/renovar'
        ? semInternet(pedido)
        : resposta(401, {'detail': 'token vencido'});

    await expectLater(
      app.read(apiClientProvider).get('/usuarios/1/conta'),
      throwsA(isA<ApiException>()),
    );

    expect(app.read(sessaoProvider), isNotNull);
  });

  test('pedido da Ana nunca é repetido com o token do Beto', () async {
    // Completer = um Future que o teste termina quando quiser.
    final segurar = Completer<void>();
    carteira.responder = (pedido) async {
      if (pedido.path == '/login') {
        return resposta(200, {
          'token': tokenDe(2, 'beto'),
          'tokenDeRenovacao': 'b1',
        });
      }
      if (pedido.path == '/usuarios/1/conta') {
        await segurar.future; // a resposta da Ana demora
        return resposta(401, {'detail': 'token vencido'});
      }
      return resposta(200, {});
    };

    final pedidoDaAna = app.read(apiClientProvider).get('/usuarios/1/conta');
    final falhou = expectLater(pedidoDaAna, throwsA(isA<ApiException>()));

    // Enquanto isso, a Ana sai e o Beto entra no mesmo celular.
    await app.read(sessaoProvider.notifier).sair();
    await app.read(sessaoProvider.notifier).entrar('beto@exemplo.com', 'x');
    segurar.complete();
    await falhou;

    final daConta = carteira.pedidos.where(
      (pedido) => pedido.endereco == 'GET /usuarios/1/conta',
    );
    expect(daConta, hasLength(1)); // só o original, com o token da Ana
    expect(app.read(sessaoProvider)?.usuarioId, 2); // e o Beto continua dentro
  });
}
