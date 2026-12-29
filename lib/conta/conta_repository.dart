import 'package:carteira_app/comum/banco_local.dart';
import 'package:carteira_app/conta/conta_dto.dart';
import 'package:carteira_app/extrato/lancamento_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

// Conversa com o banco do celular. É o Repository do Spring, com o SQL à vista.
class ContaRepository {
  const ContaRepository();

  // Devolve nulo quando não há nada desta pessoa guardado neste celular.
  Future<ContaDTO?> buscar(int usuarioId) async {
    final banco = await BancoLocal.abrir();

    // O "?" recebe o valor de whereArgs. Nunca monte o SQL colando o valor no
    // texto: é assim que nasce a injeção de SQL. Igual ao PreparedStatement.
    final contas = await banco.query(
      'conta',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
    );
    if (contas.isEmpty) {
      return null;
    }

    final lancamentos = await banco.query(
      'lancamento',
      where: 'usuario_id = ?',
      whereArgs: [usuarioId],
      orderBy: 'id', // a ordem em que gravamos, que é a da carteira
    );

    final conta = contas.first;
    return ContaDTO(
      saldo: conta['saldo'] as int,
      // Passar LancamentoDTO.fromMap é o LancamentoDTO::fromMap do Java.
      extrato: lancamentos.map(LancamentoDTO.fromMap).toList(),
      atualizadoEm: DateTime.parse(conta['atualizado_em'] as String).toLocal(),
    );
  }

  // Troca os dados antigos pelos novos.
  Future<void> guardar(int usuarioId, ContaDTO conta) async {
    final banco = await BancoLocal.abrir();

    // transaction = ou grava tudo, ou nada. É o @Transactional.
    // Sem ela, fechar o app no meio deixaria o saldo novo com o extrato velho.
    // Dentro dela, use sempre "transacao", e nunca "banco": misturar trava o app.
    await banco.transaction((transacao) async {
      await transacao.insert(
        'conta',
        {
          'usuario_id': usuarioId,
          'saldo': conta.saldo,
          'atualizado_em': conta.atualizadoEm.toUtc().toIso8601String(),
        },
        // Já existe uma linha desta pessoa? Então substitui.
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      await transacao.delete(
        'lancamento',
        where: 'usuario_id = ?',
        whereArgs: [usuarioId],
      );
      for (final lancamento in conta.extrato) {
        // ... copia o Map do lançamento e acrescenta o dono.
        await transacao.insert('lancamento', {
          ...lancamento.toMap(),
          'usuario_id': usuarioId,
        });
      }
    });
  }

  // Ao sair, nada da pessoa fica no celular. Sem where = apaga todas as linhas.
  Future<void> apagarTudo() async {
    final banco = await BancoLocal.abrir();
    await banco.transaction((transacao) async {
      await transacao.delete('lancamento');
      await transacao.delete('conta');
    });
  }
}

// A receita de como criar o ContaRepository. Quem precisar pede ao Riverpod.
final contaRepositoryProvider = Provider((ref) => const ContaRepository());
