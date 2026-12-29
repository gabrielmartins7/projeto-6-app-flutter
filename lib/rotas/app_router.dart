import 'package:carteira_app/conta/conta_page.dart';
import 'package:carteira_app/extrato/lancamento_dto.dart';
import 'package:carteira_app/extrato/lancamento_page.dart';
import 'package:carteira_app/login/login_page.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:carteira_app/transferencia/transferencia_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Os endereços num lugar só. Quem navega escreve Rotas.conta, e não '/conta':
// um nome errado vira erro no editor, e não na mão de quem usa o app.
abstract final class Rotas {
  static const login = '/login';
  static const conta = '/conta';
  static const lancamento = '/lancamento';
  static const transferencia = '/transferencia';
}

// É o app.routes.ts do Angular, com o guard junto.
final appRouterProvider = Provider((ref) {
  final router = GoRouter(
    initialLocation: Rotas.conta,

    // O guard. Roda antes de abrir qualquer rota e responde para onde ir.
    // Devolver null = pode seguir. Devolver um endereço = vá para lá.
    redirect: (context, state) {
      final entrou = ref.read(sessaoProvider) != null;
      final indoParaLogin = state.matchedLocation == Rotas.login;

      if (!entrou) {
        // Ninguém entrou: só o login pode abrir. Qualquer outra tela vira login.
        return indoParaLogin ? null : Rotas.login;
      }
      // Já entrou? Então não há o que fazer no login.
      return indoParaLogin ? Rotas.conta : null;
    },

    // Cada GoRoute liga um endereço a uma tela, como { path, component }.
    routes: [
      GoRoute(
        path: Rotas.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: Rotas.conta,
        builder: (context, state) => const ContaPage(),
      ),
      GoRoute(
        path: Rotas.lancamento,
        // extra = o objeto que quem abriu a tela mandou junto.
        builder: (context, state) =>
            LancamentoPage(lancamento: state.extra! as LancamentoDTO),
      ),
      GoRoute(
        path: Rotas.transferencia,
        builder: (context, state) =>
            TransferenciaPage(saldo: state.extra! as int),
      ),
    ],
  );

  // A sessão mudou? Pede ao router para passar pelo redirect de novo.
  // listen = "me avise", sem recriar o router, que perderia a tela atual.
  ref.listen(sessaoProvider, (anterior, atual) => router.refresh());

  ref.onDispose(router.dispose); // o ngOnDestroy do provider
  return router;
});
