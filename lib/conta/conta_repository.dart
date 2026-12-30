import 'package:carteira_app/comum/banco_local.dart';
import 'package:carteira_app/conta/conta_dto.dart';
import 'package:carteira_app/extrato/lancamento_dto.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Conversa com o banco do celular. É o Repository do Spring.
class ContaRepository {
  final BancoLocal bancoLocal;

  const ContaRepository(this.bancoLocal);

  // Devolve nulo quando não há nada desta pessoa guardado neste celular.
  Future<ContaDTO?> buscar(int usuarioId) async {
    // SELECT * FROM conta WHERE usuario_id = ?
    // ".." chama o where e devolve o próprio select, para continuar a frase.
    final buscaDaConta = bancoLocal.select(bancoLocal.contaTable)
      ..where((tabela) => tabela.usuarioId.equals(usuarioId));

    // getSingleOrNull = uma linha ou nenhuma. É o Optional do findById.
    final conta = await buscaDaConta.getSingleOrNull();
    if (conta == null) {
      return null;
    }

    // SELECT * FROM lancamento WHERE usuario_id = ? ORDER BY id
    final buscaDosLancamentos = bancoLocal.select(bancoLocal.lancamentoTable)
      ..where((tabela) => tabela.usuarioId.equals(usuarioId))
      // a ordem em que gravamos, que é a da carteira
      ..orderBy([(tabela) => OrderingTerm.asc(tabela.id)]);
    final lancamentos = await buscaDosLancamentos.get(); // get = a lista toda

    return ContaDTO(
      saldo: conta.saldo, // já é int: acabou o conta['saldo'] as int
      extrato: lancamentos.map(LancamentoDTO.fromDomain).toList(),
      atualizadoEm: conta.atualizadoEm,
    );
  }

  // Troca os dados antigos pelos novos.
  Future<void> guardar(int usuarioId, ContaDTO conta) {
    // transaction = ou grava tudo, ou nada. É o @Transactional.
    // Tudo o que usar o bancoLocal aqui dentro entra na mesma transação.
    return bancoLocal.transaction(() async {
      // Já existe uma linha desta pessoa? Atualiza. Não existe? Insere.
      await bancoLocal
          .into(bancoLocal.contaTable)
          .insertOnConflictUpdate(
            ContaDomain(
              usuarioId: usuarioId,
              saldo: conta.saldo,
              atualizadoEm: conta.atualizadoEm,
            ),
          );

      // DELETE FROM lancamento WHERE usuario_id = ?
      final limpeza = bancoLocal.delete(bancoLocal.lancamentoTable)
        ..where((tabela) => tabela.usuarioId.equals(usuarioId));
      await limpeza.go(); // go = execute. Sem ele, nada acontece.

      // batch = manda todos os INSERT de uma vez. É o saveAll.
      await bancoLocal.batch((lote) {
        lote.insertAll(bancoLocal.lancamentoTable, [
          for (final lancamento in conta.extrato)
            // Companion = uma linha ainda sem id, porque quem dá o id é o banco.
            LancamentoTableCompanion.insert(
              usuarioId: usuarioId,
              descricao: lancamento.descricao,
              centavos: lancamento.centavos,
              criadoEm: lancamento.criadoEm,
            ),
        ]);
      });
    });
  }

  // Ao sair, somem o saldo e o extrato. Sem where = apaga todas as linhas.
  // A fila de transferências fica, de propósito: apagar seria sumir com um
  // pagamento que a pessoa confirmou. Ela só aparece para quem a criou.
  Future<void> apagarTudo() {
    return bancoLocal.transaction(() async {
      await bancoLocal.delete(bancoLocal.lancamentoTable).go();
      await bancoLocal.delete(bancoLocal.contaTable).go();
    });
  }
}

// A receita de como criar o ContaRepository. Quem precisar pede ao Riverpod.
final contaRepositoryProvider = Provider(
  (ref) => ContaRepository(ref.watch(bancoLocalProvider)),
);
