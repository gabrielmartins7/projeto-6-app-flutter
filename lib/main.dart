import 'package:carteira_app/rotas/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carteira_app/login/sessao_notifier.dart';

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

// ConsumerWidget = um StatelessWidget que recebe o "ref", a porta dos providers.
class CarteiraApp extends ConsumerWidget {
  const CarteiraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // .router = quem escolhe a tela é o go_router. É o <router-outlet> do Angular.
    return MaterialApp.router(
      title: 'Carteira',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
