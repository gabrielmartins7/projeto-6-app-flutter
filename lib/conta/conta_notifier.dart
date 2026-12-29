import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/conta/conta_dto.dart';
import 'package:carteira_app/conta/conta_service.dart';
import 'package:carteira_app/login/sessao_dto.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Os três atributos que viviam na tela, agora juntos num objeto só.
// Ele não muda: para mudar a tela, criamos outro ContaState.
class ContaState {
  final ContaDTO? conta; // nulo enquanto não houver nada para mostrar
  final bool carregando;
  final String? erro;

  const ContaState({this.conta, this.carregando = false, this.erro});
}

// A lógica que vivia na ContaPage, sem nada de tela: não há context nem widget.
class ContaNotifier extends Notifier<ContaState> {
  // Roda quando a tela da conta aparece, e de novo se a sessão mudar.
  // Faz o papel do initState.
  @override
  ContaState build() {
    final sessao = ref.watch(sessaoProvider);
    if (sessao == null) {
      return const ContaState(); // ninguém entrou: nada para buscar
    }
    _buscar(sessao); // sem await: dispara a busca e já devolve o "carregando"
    return const ContaState(carregando: true);
  }

  // Para o "Tentar de novo" e para o puxar da lista.
  Future<void> carregar() async {
    final sessao = ref.read(sessaoProvider);
    if (sessao == null) {
      return;
    }
    state = ContaState(conta: state.conta, carregando: true);
    await _buscar(sessao);
  }

  Future<void> _buscar(SessaoDTO sessao) async {
    final contaService = ref.read(contaServiceProvider);
    final usuarioId = sessao.usuarioId;
    try {
      // 1. O que está no celular aparece na hora.
      final guardada = await contaService.buscarGuardada(usuarioId);
      if (!_aindaVale(sessao)) {
        return;
      }
      state = ContaState(conta: guardada, carregando: true);

      // 2. Enquanto a pessoa já lê, buscamos o que há de novo.
      final nova = await contaService.buscarNova(usuarioId);
      if (!_aindaVale(sessao)) {
        return;
      }
      state = ContaState(conta: nova);

      // 3. Guarda para a próxima vez.
      await contaService.guardar(usuarioId, nova);
    } on ApiException catch (erro) {
      if (!_aindaVale(sessao)) {
        return;
      }
      // 401 = o token venceu. Basta avisar a sessão: o app volta sozinho ao login.
      if (erro.status == 401) {
        ref.read(sessaoProvider.notifier).expirar();
        return;
      }
      // Mantém a conta: melhor um dado velho, com aviso, do que nada.
      state = ContaState(conta: state.conta, erro: erro.mensagem);
    }
  }

  // Substitui o mounted e o _saindo: a pessoa que pediu a busca ainda é a mesma?
  // Se ela saiu durante a espera, a resposta não serve mais e é jogada fora.
  bool _aindaVale(SessaoDTO sessao) =>
      ref.mounted && ref.read(sessaoProvider) == sessao;
}

final contaProvider = NotifierProvider<ContaNotifier, ContaState>(
  ContaNotifier.new,
);
