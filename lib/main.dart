import 'package:carteira_app/rotas/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:carteira_app/aviso/aviso_notifier.dart';
import 'package:carteira_app/conta/conta_notifier.dart';

Future<void> main() async {
  // Liga a conversa com o Android. Obrigatório para usar o cofre antes do runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // O lugar onde ficam os valores de todos os providers. O ProviderScope criava
  // um sozinho; agora criamos nós, para usar a sessão antes de existir tela.
  final container = ProviderContainer();

  // await = a primeira tela espera a resposta do cofre. Sem ele, quem já entrou
  // veria a tela de login piscar antes da conta.
  await container.read(sessaoProvider.notifier).restaurar();

  // Uncontrolled = "use este container que já está pronto".
  runApp(
    UncontrolledProviderScope(container: container, child: const CarteiraApp()),
  );
}

// A chave dá acesso à barra de mensagens de qualquer lugar, sem ter um context.
final _mensagensKey = GlobalKey<ScaffoldMessengerState>();

// ConsumerWidget = um StatelessWidget que recebe o "ref", a porta dos providers.
class CarteiraApp extends ConsumerWidget {
  const CarteiraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Aqui em cima, e não numa página: o aviso pode chegar em qualquer tela.
    ref.listen(avisoProvider, (anterior, aviso) {
      if (aviso == null) {
        return;
      }
      // O aviso só diz "mudou algo". O saldo certo quem dá é a carteira.
      ref.read(contaProvider.notifier).carregar();

      if (aviso.tocado) {
        ref.read(appRouterProvider).go(Rotas.conta);
      } else {
        _mensagensKey.currentState?.showSnackBar(
          SnackBar(content: Text(aviso.texto)),
        );
      }
    });

    // .router = quem escolhe a tela é o go_router. É o <router-outlet> do Angular.
    return MaterialApp.router(
      title: 'Carteira',
      scaffoldMessengerKey: _mensagensKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
