import 'package:carteira_app/comum/banco_local.dart';
import 'package:carteira_app/transferencia/transferencia_dto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// A fila de transferências, guardada no banco do celular. Fechar o app, ou até
// desligar o celular, não apaga nada daqui.
class TransferenciaRepository {
  final BancoLocal bancoLocal;

  const TransferenciaRepository(this.bancoLocal);

  Future<void> guardar(TransferenciaDTO transferencia) async {
    await bancoLocal
        .into(bancoLocal.transferenciaTable)
        .insert(
          TransferenciaTableCompanion.insert(
            chave: transferencia.chave,
            pagadorId: transferencia.pagadorId,
            recebedorId: transferencia.recebedorId,
            centavos: transferencia.centavos,
            criadaEm: transferencia.criadaEm,
          ),
        );
  }

  // As que ainda esperam, da mais antiga para a mais nova.
  Future<List<TransferenciaDTO>> buscarPendentes(int pagadorId) async {
    final busca = _daPessoa(pagadorId)
      ..where((tabela) => tabela.motivoDaRecusa.isNull());
    final linhas = await busca.get(); // get = uma vez
    return linhas.map(TransferenciaDTO.fromDomain).toList();
  }

  // Todas, para a tela mostrar. watch = manda a lista agora e de novo a cada
  // mudança na tabela. A tela se atualiza sem ninguém avisar.
  Stream<List<TransferenciaDTO>> observar(int pagadorId) =>
      _daPessoa(pagadorId)
          .watch()
          .map((linhas) => linhas.map(TransferenciaDTO.fromDomain).toList());

  Future<void> recusar(String chave, String motivo) async {
    final mudanca = bancoLocal.update(bancoLocal.transferenciaTable)
      ..where((tabela) => tabela.chave.equals(chave));
    // Value(...) = "mude esta coluna". As outras ficam como estão.
    await mudanca.write(
      TransferenciaTableCompanion(motivoDaRecusa: Value(motivo)),
    );
  }

  Future<void> apagar(String chave) async {
    final limpeza = bancoLocal.delete(bancoLocal.transferenciaTable)
      ..where((tabela) => tabela.chave.equals(chave));
    await limpeza.go();
  }

  // SELECT * FROM transferencia WHERE pagador_id = ? ORDER BY id
  SimpleSelectStatement<$TransferenciaTableTable, TransferenciaDomain>
  _daPessoa(int pagadorId) => bancoLocal.select(bancoLocal.transferenciaTable)
    ..where((tabela) => tabela.pagadorId.equals(pagadorId))
    ..orderBy([(tabela) => OrderingTerm.asc(tabela.id)]);
}

final transferenciaRepositoryProvider = Provider(
  (ref) => TransferenciaRepository(ref.watch(bancoLocalProvider)),
);
