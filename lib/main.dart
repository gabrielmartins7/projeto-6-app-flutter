// Traz os widgets prontos do Material, o visual do Google: botões, barras, ícones.
import 'package:carteira_app/login/login_page.dart';
import 'package:flutter/material.dart';

// runApp recebe o widget raiz e desenha na tela. É o bootstrapApplication do Angular.
void main() {
  runApp(const CarteiraApp());
}

// StatelessWidget = não guarda nada que mude. Aqui só há configuração do app.
class CarteiraApp extends StatelessWidget {
  // super.key: identificação que o Flutter usa para reconhecer o widget. Sempre repita.
  const CarteiraApp({super.key});

  // build = o "template" do Angular, só que escrito em Dart. Devolve o que desenhar.
  @override
  Widget build(BuildContext context) {
    // MaterialApp = a casca do app: título, cores e qual é a primeira tela.
    return MaterialApp(
      title: 'Carteira',
      theme: ThemeData(
        // A partir de UMA cor, o Flutter monta a paleta inteira do app.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      home: const LoginPage(), // a primeira tela
    );
  }
}
