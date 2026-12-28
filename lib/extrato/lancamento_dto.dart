// O mesmo LancamentoDTO do exercício, agora morando no app.
class LancamentoDTO {
  final String descricao;
  final int centavos; // positivo = entrou; negativo = saiu

  const LancamentoDTO({required this.descricao, required this.centavos});

  bool get entrou => centavos > 0;
}
