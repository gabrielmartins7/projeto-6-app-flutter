import 'dart:async';

import 'package:carteira_app/aviso/aviso_service.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../apoio/carteira_falsa.dart';

// O Firebase não entra aqui: ele só existe dentro de um celular. Testamos o que
// é nosso, que é contar ao servidor de quem é o celular.
void main() {
  late CarteiraFalsa carteira;
  late ProviderContainer app;

  setUp(() async {
    carteira = CarteiraFalsa();
    app = criarApp(carteira);
    carteira.responder = (pedido) async =>
        resposta(200, {'token': tokenDe(1, 'ana'), 'tokenDeRenovacao': 'r1'});
    await app.read(sessaoProvider.notifier).entrar('ana@exemplo.com', 'x');
    carteira.pedidos.clear();
  });

  test('ao sair, avisa o servidor ANTES de perder o token', () async {
    await app.read(avisoServiceProvider).registrar('meu-fid');
    await app.read(sessaoProvider.notifier).sair();

    final daAna = 'Bearer ${tokenDe(1, 'ana')}';
    expect(
      [for (final pedido in carteira.pedidos) (pedido.endereco, pedido.token)],
      [
        ('PUT /aparelhos/meu-fid', daAna),
        ('DELETE /aparelhos/meu-fid', daAna), // sem token, daria 401
        ('POST /login/sair', null),
      ],
    );
  });

  test('servidor de avisos travado não prende ninguém no app', () async {
    await app.read(avisoServiceProvider).registrar('meu-fid');
    final nunca = Completer<Never>(); // um Future que não termina
    carteira.responder = (pedido) => pedido.method == 'DELETE'
        ? nunca.future
        : Future.value(resposta(200, {}));

    await app.read(sessaoProvider.notifier).sair(); // leva os 3 s do limite

    expect(app.read(sessaoProvider), isNull);
  });
}
