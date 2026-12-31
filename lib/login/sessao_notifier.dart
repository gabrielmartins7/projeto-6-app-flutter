import 'package:carteira_app/conta/conta_repository.dart';
import 'package:carteira_app/login/login_service.dart';
import 'package:carteira_app/login/sessao_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carteira_app/login/sessao_repository.dart';
import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/aviso/aviso_service.dart';

// Guarda QUEM está usando o app. É um service do Angular com um signal dentro:
// "state" é o valor, e trocar o state avisa todo mundo que está olhando.
// <SessaoDTO?> = o tipo do state. Nulo quer dizer que ninguém entrou.
class SessaoNotifier extends Notifier<SessaoDTO?> {
  // O valor inicial: ninguém. Logo depois, o main chama o restaurar.
  @override
  SessaoDTO? build() => null;

  // A renovação em andamento, ou nulo quando não há nenhuma.
  Future<void>? _renovacao;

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

  // Troca os dois tokens por um par novo.
  // ??= quer dizer "só se for nulo". Se dois pedidos chamarem juntos, o segundo
  // não abre outra renovação: recebe a MESMA e espera por ela.
  Future<void> renovar() =>
      _renovacao ??= _renovar().whenComplete(() => _renovacao = null);

  Future<void> _renovar() async {
    final antiga = state;
    if (antiga == null) {
      return;
    }
    try {
      final nova = await ref
          .read(loginServiceProvider)
          .renovar(antiga.tokenDeRenovacao);
      // A pessoa saiu enquanto esperávamos? O par novo vai para o lixo.
      if (state != antiga) {
        return;
      }
      state = nova;
      await ref.read(sessaoRepositoryProvider).guardar(nova);
    } on ApiException catch (erro) {
      // Só o "não" da carteira encerra a sessão. Sem internet, ela continua.
      if (erro.status == 401 && state == antiga) {
        await expirar();
      }
    }
  }

  // A carteira recusou o token: ele não serve mais nem na memória nem no cofre.
  // O extrato continua no celular, para quando a pessoa voltar.
  Future<void> expirar() async {
    state = null;
    await ref.read(sessaoRepositoryProvider).apagar();
  }

  // Sair de propósito: somem os tokens e somem os dados.
  Future<void> sair() async {
    // Antes de tudo: este pedido precisa do token, que some logo abaixo.
    await ref.read(avisoServiceProvider).esquecer();

    final sessao = state; // guarda antes de apagar, para avisar a carteira
    state = null; // primeiro, para nenhuma busca em andamento gravar depois
    // Os três juntos: se um falhar, os outros acontecem do mesmo jeito.
    await Future.wait([
      ref.read(sessaoRepositoryProvider).apagar(),
      ref.read(contaRepositoryProvider).apagarTudo(),
      if (sessao != null) _avisarCarteira(sessao),
    ]);
  }

  Future<void> _avisarCarteira(SessaoDTO sessao) async {
    try {
      await ref.read(loginServiceProvider).sair(sessao.tokenDeRenovacao);
    } on ApiException {
      // Sem internet? A pessoa sai do mesmo jeito: o token já saiu do celular.
    }
  }
}

// O nome que as telas usam para chegar na sessão.
final sessaoProvider = NotifierProvider<SessaoNotifier, SessaoDTO?>(
  SessaoNotifier.new, // .new = o construtor. É o SessaoNotifier::new do Java.
);
