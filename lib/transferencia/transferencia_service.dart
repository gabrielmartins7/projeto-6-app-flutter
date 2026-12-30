import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/transferencia/transferencia_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransferenciaService {
  final ApiClient apiClient;

  const TransferenciaService(this.apiClient);

  // Pode ser chamado várias vezes com a MESMA transferência: a carteira
  // reconhece a chave e move o dinheiro uma vez só.
  Future<void> transferir(TransferenciaDTO transferencia) => apiClient.post(
    '/transfer',
    transferencia.toJson(),
    chave: transferencia.chave,
  );
}

final transferenciaServiceProvider = Provider(
  (ref) => TransferenciaService(ref.watch(apiClientProvider)),
);
