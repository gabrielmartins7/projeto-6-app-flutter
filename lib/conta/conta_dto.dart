import 'package:carteira_app/extrato/lancamento_dto.dart';

// Tudo o que a tela da conta mostra, e de quando são esses dados.
class ContaDTO {
  final int saldo; // em centavos
  final List<LancamentoDTO> extrato;
  final DateTime atualizadoEm;

  const ContaDTO({
    required this.saldo,
    required this.extrato,
    required this.atualizadoEm,
  });

  // Vieram da tela para cá: são contas sobre os dados, e não sobre o desenho.
  int get entrou => extrato
      .where((lancamento) => lancamento.entrou)
      .fold(0, (total, lancamento) => total + lancamento.centavos);

  int get saiu => extrato
      .where((lancamento) => !lancamento.entrou)
      .fold(0, (total, lancamento) => total + lancamento.centavos);
}
