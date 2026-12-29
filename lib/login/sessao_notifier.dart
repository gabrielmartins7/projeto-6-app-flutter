import 'package:carteira_app/conta/conta_repository.dart';
import 'package:carteira_app/login/login_service.dart';
import 'package:carteira_app/login/sessao_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Guarda QUEM está usando o app. É um service do Angular com um signal dentro:
// "state" é o valor, e trocar o state avisa todo mundo que está olhando.
// <SessaoDTO?> = o tipo do state. Nulo quer dizer que ninguém entrou.
class SessaoNotifier extends Notifier<SessaoDTO?> {
  // O valor inicial: ninguém.
  @override
  SessaoDTO? build() => null;

  // Se der errado, o ApiException passa direto para a tela, que mostra a mensagem.
  Future<void> entrar(String email, String senha) async {
    state = await ref.read(loginServiceProvider).entrar(email, senha);
  }

  // O token venceu. Os dados do celular ficam, para quando a pessoa voltar.
  void expirar() {
    state = null;
  }

  // Sair de propósito: some o token e somem os dados.
  Future<void> sair() async {
    state = null; // primeiro, para nenhuma busca em andamento gravar depois
    await ref.read(contaRepositoryProvider).apagarTudo();
  }
}

// O nome que as telas usam para chegar na sessão.
final sessaoProvider = NotifierProvider<SessaoNotifier, SessaoDTO?>(
  SessaoNotifier.new, // .new = o construtor. É o SessaoNotifier::new do Java.
);
