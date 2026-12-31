import 'package:carteira_app/login/sessao_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// O endereço da carteira. 10.0.2.2 é como o EMULADOR chama o seu computador:
// dentro dele, "localhost" seria o próprio celular.
// Para trocar sem mexer aqui: flutter run --dart-define=API_URL=http://outro:8080
const _apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://10.0.2.2:8080',
);

// O erro que as telas entendem: uma mensagem pronta para mostrar.
// implements Exception = pode ser usado com throw e pego com on ApiException.
class ApiException implements Exception {
  final String mensagem;
  final int? status; // 401, 500... Nulo quando nem chegou no servidor.

  const ApiException(this.mensagem, {this.status});

  // 4xx = a carteira entendeu o pedido e disse "não": nada foi feito.
  // 401 e 403 ficam de fora: o problema é o login, e não o pedido. Depois de
  // entrar de novo, ele ainda pode dar certo.
  // Sem status ou com 5xx, não dá para saber se ela chegou a fazer.
  bool get recusado {
    final codigo = status ?? 0; // ?? = "se for nulo, use este"
    return codigo >= 400 && codigo < 500 && codigo != 401 && codigo != 403;
  }
}

// O único lugar do app que faz pedidos. As telas nem sabem que existe o dio.
// O token não aparece aqui: é assunto do interceptor.
class ApiClient {
  final Dio dio; // o HttpClient do Angular

  const ApiClient(this.dio);

  // <Map<String, dynamic>> = o que esperamos no corpo. O dio já lê o JSON.
  Future<Map<String, dynamic>> get(String caminho) =>
      _enviar(dio.get<Map<String, dynamic>>(caminho));

  // data = o corpo. O dio transforma o Map em JSON sozinho.
  Future<Map<String, dynamic>> post(
    String caminho,
    Map<String, dynamic> corpo, {
    String? chave, // só para o que não pode acontecer duas vezes
  }) => _enviar(
    dio.post<Map<String, dynamic>>(
      caminho,
      data: corpo,
      // O "?" antes do valor = se for nulo, o header nem entra no Map.
      options: Options(headers: {'Idempotency-Key': ?chave}),
    ),
  );

  // PUT = "deixe assim". Repetir dá no mesmo, ao contrário do POST.
  Future<Map<String, dynamic>> put(String caminho) =>
      _enviar(dio.put<Map<String, dynamic>>(caminho));

  Future<Map<String, dynamic>> delete(String caminho) =>
      _enviar(dio.delete<Map<String, dynamic>>(caminho));

  // Todo pedido passa por aqui: espera a resposta e traduz os erros.
  Future<Map<String, dynamic>> _enviar(
    Future<Response<Map<String, dynamic>>> pedido,
  ) async {
    try {
      final resposta = await pedido;
      // O /login/sair responde 204, que não tem corpo. Aí devolvemos um Map vazio.
      return resposta.data ?? {};
    } on DioException catch (erro) {
      // Como no Angular, 401 e 500 já chegam aqui como erro.
      throw ApiException(
        _mensagemDoErro(erro),
        status: erro.response?.statusCode,
      );
    }
  }

  String _mensagemDoErro(DioException erro) => switch (erro.type) {
    // "||" num switch = qualquer um destes casos.
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout => 'A carteira demorou para responder',

    // Chegou resposta, mas de erro (4xx ou 5xx).
    DioExceptionType.badResponse => _lerDetalhe(erro.response?.data),

    // Servidor desligado ou celular sem internet.
    _ => 'Não foi possível conectar à carteira',
  };

  // A carteira manda o motivo no campo "detail". Exemplo:
  // { "status": 401, "detail": "E-mail ou senha incorretos" }
  String _lerDetalhe(Object? corpo) {
    // Quando uma regra não deixa, o motivo vem em "erros". Exemplo:
    // { "detail": "Operação não permitida", "erros": { "payee": "usuário não existe" } }
    if (corpo case {
      'detail': final String detalhe,
      'erros': final Map<String, dynamic> erros,
    }) {
      return '$detalhe: ${erros.values.join(', ')}';
    }
    // Lê-se: "é um Map com um detail que é texto? Então guarde em detalhe".
    if (corpo case {'detail': final String detalhe}) {
      return detalhe;
    }
    return 'Algo deu errado. Tente de novo';
  }
}

// UM cliente para o app inteiro, com ou sem login. Quem cuida do token é o
// interceptor, na hora de cada pedido.
final apiClientProvider = Provider((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: _apiUrl, // daqui em diante basta escrever '/login'
      connectTimeout: const Duration(seconds: 10), // para conectar
      receiveTimeout: const Duration(seconds: 10), // para a resposta chegar
    ),
  );
  dio.interceptors.add(SessaoInterceptor(ref, dio));

  ref.onDispose(dio.close);
  return ApiClient(dio);
});
