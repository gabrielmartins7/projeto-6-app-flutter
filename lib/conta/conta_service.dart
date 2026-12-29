import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/conta/conta_dto.dart';
import 'package:carteira_app/conta/conta_repository.dart';
import 'package:carteira_app/extrato/lancamento_dto.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Junta os dois lugares de onde vêm os dados: a carteira e o celular.
class ContaService {
  final ApiClient apiClient;
  final ContaRepository contaRepository;

  const ContaService(this.apiClient, this.contaRepository);

  // Do celular: rápido e funciona sem internet, mas pode estar velho.
  Future<ContaDTO?> buscarGuardada(int usuarioId) =>
      contaRepository.buscar(usuarioId);

  // Da carteira: sempre certo, mas precisa de internet.
  Future<ContaDTO> buscarNova(int usuarioId) async {
    // Sem await: os dois pedidos saem JUNTOS. É o forkJoin do RxJS.
    final pedidoDoSaldo = _buscarSaldo(usuarioId);
    final pedidoDoExtrato = _buscarExtrato(usuarioId);
    await Future.wait([pedidoDoSaldo, pedidoDoExtrato]);

    return ContaDTO(
      saldo: await pedidoDoSaldo,
      extrato: await pedidoDoExtrato,
      atualizadoEm: DateTime.now(),
    );
  }

  Future<void> guardar(int usuarioId, ContaDTO conta) =>
      contaRepository.guardar(usuarioId, conta);

  Future<void> esquecerTudo() => contaRepository.apagarTudo();

  // GET /usuarios/1/conta -> { "usuarioId": 1, "saldo": 164.00 }
  Future<int> _buscarSaldo(int usuarioId) async {
    final json = await apiClient.get('/usuarios/$usuarioId/conta');
    return ((json['saldo'] as num) * 100).round(); // reais -> centavos
  }

  // GET /usuarios/1/extrato -> { "lancamentos": [ {...}, {...} ], "proximo": 7 }
  Future<List<LancamentoDTO>> _buscarExtrato(int usuarioId) async {
    final json = await apiClient.get('/usuarios/$usuarioId/extrato');
    final itens = json['lancamentos'] as List<dynamic>;
    return itens
        .map((item) => LancamentoDTO.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

// watch = "se a sessão mudar, refaça isto". Entrou outra pessoa? O ContaService
// já nasce com o token dela, sem ninguém passar token de tela em tela.
final contaServiceProvider = Provider((ref) {
  final sessao = ref.watch(sessaoProvider);
  return ContaService(
    ApiClient(token: sessao?.token),
    ref.watch(contaRepositoryProvider),
  );
});
