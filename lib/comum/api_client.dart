import 'dart:async'; // TimeoutException
import 'dart:convert'; // jsonEncode, jsonDecode e utf8

// "as http" dá um apelido: usamos http.get, e fica claro de onde vem o get.
import 'package:http/http.dart' as http;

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
}

// O único lugar do app que conversa com a internet. É o papel do HttpClient do
// Angular, já com o que faria o interceptor: pôr o token em todo pedido.
class ApiClient {
  final String? token; // nulo antes do login

  const ApiClient({this.token});

  Future<Map<String, dynamic>> get(String caminho) {
    return _enviar(http.get(Uri.parse('$_apiUrl$caminho'), headers: _headers));
  }

  Future<Map<String, dynamic>> post(
    String caminho,
    Map<String, dynamic> corpo,
  ) {
    return _enviar(
      http.post(
        Uri.parse('$_apiUrl$caminho'),
        headers: _headers,
        body: jsonEncode(corpo), // Map do Dart -> texto JSON
      ),
    );
  }

  // O if dentro do Map só acrescenta a linha quando há token.
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // Todo pedido passa por aqui: espera a resposta e traduz os erros.
  Future<Map<String, dynamic>> _enviar(Future<http.Response> pedido) async {
    final http.Response resposta;
    try {
      // timeout: sem ele, uma rede ruim deixaria a tela carregando para sempre.
      resposta = await pedido.timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiException('A carteira demorou para responder');
    } on http.ClientException {
      // Servidor desligado ou celular sem internet.
      throw const ApiException('Não foi possível conectar à carteira');
    }

    // Diferente do Angular, o http NÃO lança erro em 401 ou 500: a gente confere.
    if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
      return _lerJson(resposta);
    }
    throw ApiException(_mensagemDoErro(resposta), status: resposta.statusCode);
  }

  // Texto JSON -> Map do Dart. utf8 garante os acentos certos.
  // "as" diz ao compilador qual é o tipo, porque o JSON pode ser qualquer coisa.
  Map<String, dynamic> _lerJson(http.Response resposta) =>
      jsonDecode(utf8.decode(resposta.bodyBytes)) as Map<String, dynamic>;

  // A carteira manda o motivo no campo "detail". Exemplo:
  // { "status": 401, "detail": "E-mail ou senha incorretos" }
  String _mensagemDoErro(http.Response resposta) {
    try {
      final detalhe = _lerJson(resposta)['detail'];
      if (detalhe is String) {
        return detalhe;
      }
    } on FormatException {
      // O corpo não era JSON. Cai na mensagem geral, aqui embaixo.
    }
    return 'Algo deu errado. Tente de novo';
  }
}
