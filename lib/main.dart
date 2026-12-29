import 'package:carteira_app/conta/conta_page.dart';
import 'package:carteira_app/login/login_page.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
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
    // watch = leia agora e redesenhe quando mudar.
    final sessao = ref.watch(sessaoProvider);

    return MaterialApp(
      title: 'Carteira',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      // Ninguém manda navegar: a sessão muda, e a primeira tela muda junto.
      home: sessao == null ? const LoginPage() : const ContaPage(),
    );
  }
}
