import 'package:carteira_app/conta/conta_repository.dart';
import 'package:carteira_app/login/login_service.dart';
import 'package:carteira_app/login/sessao_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carteira_app/login/sessao_repository.dart';

// Guarda QUEM está usando o app. É um service do Angular com um signal dentro:
// "state" é o valor, e trocar o state avisa todo mundo que está olhando.
// <SessaoDTO?> = o tipo do state. Nulo quer dizer que ninguém entrou.
class SessaoNotifier extends Notifier<SessaoDTO?> {
  // O valor inicial: ninguém. Logo depois, o main chama o restaurar.
  @override
  SessaoDTO? build() => null;

  // Roda uma vez, quando o app abre: alguém já tinha entrado neste celular?
  Future<void> restaurar() async {
    state = await ref.read(sessaoRepositoryProvider).buscar();
  }

  // Se der errado, o ApiException passa direto para a tela, que mostra a mensagem.
  Future<void> entrar(String email, String senha) async {
    final sessao = await ref.read(loginServiceProvider).entrar(email, senha);
    state = sessao; // na memória: o app troca de tela agora
    await ref.read(sessaoRepositoryProvider).guardar(sessao); // para amanhã
  }

  // A carteira recusou o token: ele não serve mais nem na memória nem no cofre.
  // O extrato continua no celular, para quando a pessoa voltar.
  Future<void> expirar() async {
    state = null;
    await ref.read(sessaoRepositoryProvider).apagar();
  }

  // Sair de propósito: somem os tokens e somem os dados.
  Future<void> sair() async {
    state = null; // primeiro, para nenhuma busca em andamento gravar depois
    // Os dois juntos: se um falhar, o outro acontece do mesmo jeito.
    await Future.wait([
      ref.read(sessaoRepositoryProvider).apagar(),
      ref.read(contaRepositoryProvider).apagarTudo(),
    ]);
  }
}

// O nome que as telas usam para chegar na sessão.
final sessaoProvider = NotifierProvider<SessaoNotifier, SessaoDTO?>(
  SessaoNotifier.new, // .new = o construtor. É o SessaoNotifier::new do Java.
);
