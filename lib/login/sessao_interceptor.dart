import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// É o HttpInterceptor do Angular: fica no caminho de todo pedido e toda resposta.
class SessaoInterceptor extends Interceptor {
  final Ref ref;

  SessaoInterceptor(this.ref);

  // Na ida: põe o token. Antes do login não há sessão, e o pedido vai sem ele.
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // read na hora do pedido: pega sempre o token de quem está usando AGORA.
    final sessao = ref.read(sessaoProvider);
    if (sessao != null) {
      options.headers['Authorization'] = 'Bearer ${sessao.token}';
    }
    handler.next(options); // pode seguir. Sem esta linha, o pedido nunca sai.
  }

  // Na volta, só quando deu erro.
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final sessao = ref.read(sessaoProvider);
    final tokenRecusado = err.requestOptions.headers['Authorization'];

    // O token recusado ainda é o de agora? Se a pessoa já saiu e outra entrou,
    // uma resposta atrasada da primeira não pode derrubar a segunda.
    if (err.response?.statusCode == 401 &&
        sessao != null &&
        tokenRecusado == 'Bearer ${sessao.token}') {
      ref.read(sessaoProvider.notifier).expirar();
    }
    handler.next(err); // o erro continua até o ApiClient, que o traduz
  }
}
