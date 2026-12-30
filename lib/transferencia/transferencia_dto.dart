import 'package:carteira_app/comum/banco_local.dart';
import 'package:uuid/uuid.dart';

// UM pagamento que a pessoa confirmou. Ele não muda: outro valor ou outra conta
// é outro pagamento, com outra chave.
class TransferenciaDTO {
  final String chave; // a identidade deste pagamento
  final int pagadorId;
  final int recebedorId;
  final int centavos;
  final DateTime criadaEm;
  final String? motivoDaRecusa; // nulo enquanto a carteira não disser "não"

  const TransferenciaDTO({
    required this.chave,
    required this.pagadorId,
    required this.recebedorId,
    required this.centavos,
    required this.criadaEm,
    this.motivoDaRecusa,
  });

  // Um pagamento novo, com uma chave que ninguém mais tem. Exemplo de chave:
  // 7c9e6679-7425-40de-944b-e07fc1f90ae7. É o UUID.randomUUID() do Java.
  factory TransferenciaDTO.nova({
    required int pagadorId,
    required int recebedorId,
    required int centavos,
  }) => TransferenciaDTO(
    chave: const Uuid().v4(),
    pagadorId: pagadorId,
    recebedorId: recebedorId,
    centavos: centavos,
    criadaEm: DateTime.now(),
  );

  // Uma linha da fila -> objeto. A chave volta IGUAL: é o mesmo pagamento.
  factory TransferenciaDTO.fromDomain(TransferenciaDomain linha) =>
      TransferenciaDTO(
        chave: linha.chave,
        pagadorId: linha.pagadorId,
        recebedorId: linha.recebedorId,
        centavos: linha.centavos,
        criadaEm: linha.criadaEm,
        motivoDaRecusa: linha.motivoDaRecusa,
      );

  bool get recusada => motivoDaRecusa != null;

  // O corpo do POST /transfer. Exemplo: { "value": 10.5, "payer": 1, "payee": 2 }
  // A chave não vai aqui: ela viaja num header.
  Map<String, dynamic> toJson() => {
    'value': centavos / 100, // a carteira espera reais: 1050 vira 10.5
    'payer': pagadorId,
    'payee': recebedorId,
  };
}
