import 'dart:convert';

import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/comum/banco_local.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

// O que o app mandou, anotado na hora em que saiu.
class PedidoFeito {
  final String endereco; // exemplo: POST /transfer
  final String? token; // exemplo: Bearer a.b.c. Nulo = foi sem login
  final String? chave; // o header Idempotency-Key
  final Object? corpo;

  PedidoFeito(RequestOptions pedido)
    : endereco = '${pedido.method} ${pedido.uri.path}',
      token = pedido.headers['Authorization'] as String?,
      chave = pedido.headers['Idempotency-Key'] as String?,
      corpo = pedido.data;
}

// Fica no lugar da INTERNET: o dio entrega o pedido aqui, e nada sai da máquina.
// Todo o resto (interceptor, erros, banco) é o código de verdade do app.
// É o papel do WireMock nos testes do Spring.
class CarteiraFalsa implements HttpClientAdapter {
  final pedidos = <PedidoFeito>[];

  // Cada teste troca esta função pela resposta que quer. Exemplo:
  // carteira.responder = (pedido) async => resposta(422, {'detail': 'não'});
  Future<ResponseBody> Function(RequestOptions pedido) responder = (
    pedido,
  ) async => resposta(200, {});

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    pedidos.add(PedidoFeito(options));
    return responder(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody resposta(int status, Map<String, dynamic> corpo) =>
    ResponseBody.fromString(
      jsonEncode(corpo),
      status,
      headers: {
        'content-type': ['application/json'],
      },
    );

// A internet caiu: o pedido nem teve resposta.
Never semInternet(RequestOptions pedido) => throw DioException(
  requestOptions: pedido,
  type: DioExceptionType.connectionError,
);

// Um token com o formato do da carteira. Só o "sub" importa: é o id da pessoa.
// O marca serve para o teste saber qual é qual: "novo", "velho"...
String tokenDe(int usuarioId, String marca) {
  final conteudo = base64Url.encode(utf8.encode('{"sub":"$usuarioId"}'));
  return 'cabecalho.$conteudo.$marca';
}

// O app inteiro, sem tela: banco na memória, cofre vazio e a carteira falsa.
// Cada teste cria o seu. Assim um nunca atrapalha o outro.
ProviderContainer criarApp(CarteiraFalsa carteira) {
  FlutterSecureStorage.setMockInitialValues({});
  // Vários bancos abertos ao mesmo tempo é de propósito: um por teste.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final app = ProviderContainer(
    overrides: [
      bancoLocalProvider.overrideWith((ref) {
        final bancoLocal = BancoLocal(NativeDatabase.memory());
        ref.onDispose(bancoLocal.close);
        return bancoLocal;
      }),
    ],
  );
  app.read(apiClientProvider).dio.httpClientAdapter = carteira;
  addTearDown(app.dispose); // roda no fim do teste. É o @AfterEach
  return app;
}
