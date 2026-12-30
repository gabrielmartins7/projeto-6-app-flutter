import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/conta/conta_dto.dart';
import 'package:carteira_app/conta/conta_service.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carteira_app/transferencia/transferencia_service.dart';
import 'package:carteira_app/comum/conexao_provider.dart';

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
  // Roda quando a tela da conta aparece, e de novo se a pessoa mudar.
  // Faz o papel do initState.
  @override
  ContaState build() {
    // select = olhe só esta parte. Renovar troca os tokens, mas não a pessoa:
    // sem o select, cada renovação buscaria a conta toda de novo.
    final usuarioId = ref.watch(
      sessaoProvider.select((sessao) => sessao?.usuarioId),
    );
    if (usuarioId == null) {
      return const ContaState(); // ninguém entrou: nada para buscar
    }

    // A última busca falhou e a rede voltou? Tenta de novo sozinho.
    ref.listen(conexaoProvider, (anterior, atual) {
      if (atual.value == true && state.erro != null) {
        carregar();
      }
    });
    // Sem await: dispara a busca e já devolve o "carregando".
    _buscar(usuarioId);
    return const ContaState(carregando: true);
  }

  // Para o "Tentar de novo" e para o puxar da lista.
  Future<void> carregar() async {
    final sessao = ref.read(sessaoProvider);
    if (sessao == null) {
      return;
    }
    state = ContaState(conta: state.conta, carregando: true);
    await _buscar(sessao.usuarioId);
  }

  Future<void> _buscar(int usuarioId) async {
    final contaService = ref.read(contaServiceProvider);
    try {
      // 1. O que está no celular aparece na hora.
      final guardada = await contaService.buscarGuardada(usuarioId);
      if (!_aindaVale(usuarioId)) {
        return;
      }
      state = ContaState(conta: guardada, carregando: true);

      // 2. Manda o que ficou na fila. Antes de perguntar o saldo, para ele já
      // vir com essas transferências descontadas.
      await ref.read(transferenciaServiceProvider).enviarPendentes(usuarioId);
      if (!_aindaVale(usuarioId)) {
        return;
      }

      // 3. Enquanto a pessoa já lê, buscamos o que há de novo.
      final nova = await contaService.buscarNova(usuarioId);
      if (!_aindaVale(usuarioId)) {
        return;
      }
      state = ContaState(conta: nova);

      // 4. Guarda para a próxima vez.
      await contaService.guardar(usuarioId, nova);
    } on ApiException catch (erro) {
      if (!_aindaVale(usuarioId)) {
        return;
      }
      // Mantém a conta: melhor um dado velho, com aviso, do que nada.
      state = ContaState(conta: state.conta, erro: erro.mensagem);
    }
  }

  // Substitui o mounted e o _saindo: a pessoa que pediu a busca ainda é a mesma?
  // Se ela saiu durante a espera, a resposta não serve mais e é jogada fora.
  bool _aindaVale(int usuarioId) =>
      ref.mounted && ref.read(sessaoProvider)?.usuarioId == usuarioId;
}

final contaProvider = NotifierProvider<ContaNotifier, ContaState>(
  ContaNotifier.new,
);
