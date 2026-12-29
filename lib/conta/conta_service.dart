import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/extrato/lancamento_dto.dart';

class ContaService {
  final ApiClient apiClient;

  const ContaService(this.apiClient);

  // GET /usuarios/1/conta -> { "usuarioId": 1, "saldo": 164.00 }
  Future<int> buscarSaldo(int usuarioId) async {
    final json = await apiClient.get('/usuarios/$usuarioId/conta');
    return ((json['saldo'] as num) * 100).round(); // reais -> centavos
  }

  // GET /usuarios/1/extrato -> { "lancamentos": [ {...}, {...} ], "proximo": 7 }
  // Vêm os 20 mais novos. "proximo" serve para buscar os mais antigos depois.
  Future<List<LancamentoDTO>> buscarExtrato(int usuarioId) async {
    final json = await apiClient.get('/usuarios/$usuarioId/extrato');
    final itens = json['lancamentos'] as List<dynamic>;
    // map transforma cada item, como no Java Stream e no TypeScript.
    return itens
        .map((item) => LancamentoDTO.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
