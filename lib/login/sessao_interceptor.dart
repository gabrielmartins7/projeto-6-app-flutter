import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// É o HttpInterceptor do Angular: fica no caminho de todo pedido e toda resposta.
class SessaoInterceptor extends Interceptor {
  final Ref ref;
  final Dio dio; // para mandar de novo o pedido que falhou

  SessaoInterceptor(this.ref, this.dio);

  // Na ida: põe o token.
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final sessao = ref.read(sessaoProvider);
    // Entrar, renovar e sair vão sem token: um token vencido ali daria 401
    // antes mesmo de a carteira olhar o token de renovação.
    if (sessao != null && !options.path.startsWith('/login')) {
      options.headers['Authorization'] = 'Bearer ${sessao.token}';
      // extra = anotações nossas. Não vão para a internet.
      options.extra['usuarioId'] = sessao.usuarioId; // de quem é este pedido?
    }
    handler.next(options); // pode seguir. Sem esta linha, o pedido nunca sai.
  }

  // Na volta, só quando deu erro: 401? Renova e manda o mesmo pedido de novo.
  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final pedido = err.requestOptions;
    final donoDoPedido = pedido.extra['usuarioId'];
    final tokenRecusado = pedido.headers['Authorization'];
    final sessao = ref.read(sessaoProvider);

    // Não é 401, ou quem pediu já não é quem está usando? Só passa adiante.
    // Um pedido da Ana nunca pode ser repetido com o token do Beto.
    if (err.response?.statusCode != 401 ||
        sessao == null ||
        sessao.usuarioId != donoDoPedido) {
      return handler.next(err);
    }

    final recusouOAtual = tokenRecusado == 'Bearer ${sessao.token}';

    // Já repetimos uma vez e veio 401 de novo: desiste. Sem isto, o app poderia
    // ficar renovando e repetindo para sempre.
    if (pedido.extra['repetido'] == true) {
      if (recusouOAtual) {
        ref.read(sessaoProvider.notifier).expirar();
      }
      return handler.next(err);
    }

    try {
      // Se o token de agora já é outro, alguém renovou antes: basta repetir.
      if (recusouOAtual) {
        await ref.read(sessaoProvider.notifier).renovar();
      }

      final atual = ref.read(sessaoProvider);
      final renovou =
          atual != null &&
          atual.usuarioId == donoDoPedido &&
          tokenRecusado != 'Bearer ${atual.token}';
      if (!renovou) {
        return handler.next(err);
      }

      pedido.extra['repetido'] = true;
      // fetch = manda este pedido de novo. Ele passa pelo onRequest, que põe o
      // token novo. resolve = "deu certo": a tela nem fica sabendo do 401.
      handler.resolve(await dio.fetch<Map<String, dynamic>>(pedido));
    } on DioException catch (erro) {
      // A repetição falhou por outro motivo, como saldo insuficiente.
      handler.next(erro);
    } catch (_) {
      // Qualquer outra falha. Sem next aqui, a tela esperaria para sempre.
      handler.next(err);
    }
  }
}
