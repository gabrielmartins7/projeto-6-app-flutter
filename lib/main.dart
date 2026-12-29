import 'package:carteira_app/rotas/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  // ProviderScope guarda os valores de todos os providers. Fica em volta do app.
  runApp(const ProviderScope(child: CarteiraApp()));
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
