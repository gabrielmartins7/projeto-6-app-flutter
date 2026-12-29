class LancamentoDTO {
  final String descricao;
  final int centavos; // positivo = entrou; negativo = saiu
  final DateTime criadoEm;

  const LancamentoDTO({
    required this.descricao,
    required this.centavos,
    required this.criadoEm,
  });

  // Uma linha do extrato da carteira. Exemplo:
  // { "tipo": "TRANSFERENCIA_ENVIADA", "valor": -30.00, "pessoa": "Beto",
  //   "criadoEm": "2026-12-25T12:00:00Z" }
  factory LancamentoDTO.fromJson(Map<String, dynamic> json) {
    return LancamentoDTO(
      descricao: _descrever(json['tipo'] as String, json['pessoa'] as String?),
      // num aceita inteiro ou quebrado: a API pode mandar 30 ou 30.5.
      // -30.00 * 100 = -3000. O round corrige sobras, como 1998.9999.
      centavos: ((json['valor'] as num) * 100).round(),
      // O "Z" quer dizer horário universal (UTC). toLocal passa para o do celular.
      criadoEm: DateTime.parse(json['criadoEm'] as String).toLocal(),
    );
  }

  // switch que devolve valor, como o do Java novo. O "_" é o default.
  static String _descrever(String tipo, String? pessoa) => switch (tipo) {
    'SALDO_INICIAL' => 'Saldo inicial',
    'DEPOSITO' => 'Depósito',
    'TRANSFERENCIA_ENVIADA' => 'Enviado para $pessoa',
    'TRANSFERENCIA_RECEBIDA' => 'Recebido de $pessoa',
    _ => 'Lançamento', // um tipo novo na carteira não quebra o app antigo
  };

  bool get entrou => centavos > 0;
}
