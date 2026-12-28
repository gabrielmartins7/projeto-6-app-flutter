// Traz os widgets prontos do Material, o visual do Google: botões, barras, ícones.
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
      home: const SaldoPage(), // a primeira tela
    );
  }
}

// StatefulWidget = tem algo que muda com a tela aberta (aqui: saldo visível ou não).
// Ele vem em duas classes: esta, descartável, e o State, que guarda o que mudou.
class SaldoPage extends StatefulWidget {
  const SaldoPage({super.key});

  @override
  State<SaldoPage> createState() => _SaldoPageState();
}

// O "_" no começo do nome = privado deste arquivo. Dart não tem a palavra private.
class _SaldoPageState extends State<SaldoPage> {
  // O estado: o que a tela precisa lembrar entre um desenho e outro.
  bool _visivel = false;

  // Quantas vezes o saldo foi mostrado. Fica no State para não se perder a cada desenho.
  int _vezesVisto = 0;

  void _alternarSaldo() {
    // setState = "mudei um valor, desenhe de novo". Sem ele o valor muda e a tela não.
    setState(() {
      _visivel = !_visivel;

      // Aqui _visivel já está invertido: true quer dizer "acabou de aparecer".
      // Ao esconder ele é false, o if não entra e o número não sobe.
      if (_visivel) {
        _vezesVisto++; // soma 1, igual ao Java
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold = o esqueleto de uma tela: barra em cima (appBar) e conteúdo (body).
    return Scaffold(
      appBar: AppBar(title: const Text('Minha carteira')),
      body: Center(
        // Column empilha os filhos de cima para baixo. Row faria lado a lado.
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // centraliza na vertical
          children: [
            const Text('Saldo disponível'),
            const SizedBox(height: 8), // um espaço vazio de 8 de altura
            Text(
              // condição ? se sim : se não, igual ao Java
              _visivel ? 'R\$ 150,00' : 'R\$ •••••',
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            FilledButton(
              // Sem parênteses: entregamos a função para o botão chamar no toque.
              onPressed: _alternarSaldo,
              child: Text(_visivel ? 'Esconder' : 'Mostrar'),
            ),
            const SizedBox(height: 16),
            // Sem const: o texto muda quando _vezesVisto muda.
            Text(
              _vezesVisto > 1
                  ? 'Você viu o saldo $_vezesVisto vezes'
                  : 'Você viu o saldo $_vezesVisto vez',
            ),
          ],
        ),
      ),
    );
  }
}
