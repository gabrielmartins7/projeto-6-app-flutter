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
}
