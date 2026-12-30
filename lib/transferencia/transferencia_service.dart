import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/transferencia/transferencia_dto.dart';
import 'package:carteira_app/transferencia/transferencia_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carteira_app/login/sessao_notifier.dart';

class TransferenciaService {
  final ApiClient apiClient;
  final TransferenciaRepository transferenciaRepository;

  TransferenciaService(this.apiClient, this.transferenciaRepository);

  // O fim do último envio. Quem chega espera por ele: é a nossa fila de banco.
  Future<void> _ultimoEnvio = Future.value(); // já nasce terminado

  // true = paga. false = sem resposta, e ficou guardada para depois.
  // Se a carteira disser "não", lança o ApiException com o motivo.
  Future<bool> transferir(TransferenciaDTO transferencia) => _umPorVez(
    () async {
      // PRIMEIRO guarda, DEPOIS envia. Se o app fechar no meio do envio, a
      // chave já está no celular, e dá para repetir sem pagar duas vezes.
      await transferenciaRepository.guardar(transferencia);
      try {
        return await _enviar(transferencia);
      } on ApiException {
        // Recusada com a pessoa olhando: a tela mostra o motivo, e a linha sai.
        await transferenciaRepository.apagar(transferencia.chave);
        rethrow; // lança o mesmo erro de novo. É o "throw erro" do Java.
      }
    },
  );

  // Manda o que ficou esperando, da mais antiga para a mais nova.
  Future<void> enviarPendentes(int pagadorId) => _umPorVez(() async {
    final pendentes = await transferenciaRepository.buscarPendentes(pagadorId);
    for (final transferencia in pendentes) {
      try {
        final paga = await _enviar(transferencia);
        if (!paga) {
          return; // sem resposta: as próximas também não teriam. Fica para depois
        }
      } on ApiException catch (erro) {
        // Ninguém está olhando agora: guarda o motivo para a pessoa ver.
        await transferenciaRepository.recusar(
          transferencia.chave,
          erro.mensagem,
        );
      }
    }
  });

  // A pessoa já leu o motivo da recusa.
  Future<void> esquecer(TransferenciaDTO transferencia) =>
      transferenciaRepository.apagar(transferencia.chave);

  Future<bool> _enviar(TransferenciaDTO transferencia) async {
    try {
      await apiClient.post(
        '/transfer',
        transferencia.toJson(),
        chave: transferencia.chave,
      );
    } on ApiException catch (erro) {
      if (erro.recusado) {
        rethrow;
      }
      return false; // não sabemos: continua na fila, com a mesma chave
    }
    // Paga: sai da fila.
    await transferenciaRepository.apagar(transferencia.chave);
    return true;
  }

  // Dois envios da mesma transferência ao mesmo tempo poderiam ter respostas
  // diferentes. Aqui, um só começa quando o anterior termina. É o synchronized.
  // <T> = serve para qualquer tipo de resultado, como no Java.
  Future<T> _umPorVez<T>(Future<T> Function() tarefa) {
    final envio = _ultimoEnvio.then((_) => tarefa());
    // Terminou bem ou com erro, o próximo pode começar.
    _ultimoEnvio = envio.then((_) {}, onError: (_) {});
    return envio;
  }
}

final transferenciaServiceProvider = Provider(
  (ref) => TransferenciaService(
    ref.watch(apiClientProvider),
    ref.watch(transferenciaRepositoryProvider),
  ),
);

// A fila de quem está usando o app, sempre atualizada. A tela só olha.
final filaProvider = StreamProvider<List<TransferenciaDTO>>((ref) {
  final usuarioId = ref.watch(
    sessaoProvider.select((sessao) => sessao?.usuarioId),
  );
  if (usuarioId == null) {
    return Stream.value(const []); // ninguém entrou: fila vazia
  }
  return ref.watch(transferenciaRepositoryProvider).observar(usuarioId);
});
