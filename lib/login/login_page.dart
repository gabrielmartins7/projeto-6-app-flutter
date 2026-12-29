import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/conta/conta_page.dart';
import 'package:carteira_app/login/login_service.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _loginService = const LoginService(ApiClient()); // ainda sem token
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  bool _entrando = false; // true enquanto espera a resposta
  String? _erro; // a mensagem de erro, ou nulo quando não há

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _entrando = true;
      _erro = null; // apaga o erro da tentativa anterior
    });

    try {
      final sessao = await _loginService.entrar(
        _emailController.text.trim(),
        _senhaController.text, // sem trim: espaço pode fazer parte da senha
      );
      if (!mounted) {
        return;
      }
      // pushReplacement TROCA a tela em vez de empilhar.
      // Assim, o botão voltar não leva de novo ao login.
      Navigator.pushReplacement<void, void>(
        context,
        MaterialPageRoute(builder: (context) => ContaPage(sessao: sessao)),
      );
    } on ApiException catch (erro) {
      if (!mounted) {
        return;
      }
      setState(() {
        _entrando = false;
        _erro = erro.mensagem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Uma variável local evita o "!" lá embaixo: o Dart vê que não é nula no if.
    final erro = _erro;

    return Scaffold(
      appBar: AppBar(title: const Text('Entrar na carteira')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress, // teclado com @
              validator: (texto) =>
                  (texto ?? '').trim().isEmpty ? 'Informe o e-mail' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _senhaController,
              decoration: const InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(),
              ),
              obscureText: true, // mostra bolinhas no lugar das letras
              validator: (texto) =>
                  (texto ?? '').isEmpty ? 'Informe a senha' : null,
            ),
            // if dentro da lista: o widget só existe quando há erro. É o @if.
            // Os ... desmontam a lista de dentro na lista de fora.
            if (erro != null) ...[
              const SizedBox(height: 16),
              Text(
                erro,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              // onPressed nulo = botão desabilitado. Evita dois toques seguidos.
              onPressed: _entrando ? null : _entrar,
              child: Text(_entrando ? 'Entrando...' : 'Entrar'),
            ),
          ],
        ),
      ),
    );
  }
}
