import 'package:carteira_app/comum/banco_local.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Quem já tinha o app na versão 1 atualiza para a 2. O que estava no celular
  // tem que continuar lá, e a tabela nova tem que existir.
  test('atualizar o app mantém os dados e cria a fila', () async {
    final bancoLocal = BancoLocal(
      NativeDatabase.memory(
        // Roda antes do Drift abrir: montamos um banco como o da versão 1.
        setup: (banco) {
          banco.execute('''
            CREATE TABLE conta (
              usuario_id INTEGER NOT NULL PRIMARY KEY,
              saldo INTEGER NOT NULL,
              atualizado_em INTEGER NOT NULL
            );
            CREATE TABLE lancamento (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              usuario_id INTEGER NOT NULL,
              descricao TEXT NOT NULL,
              centavos INTEGER NOT NULL,
              criado_em INTEGER NOT NULL
            );
            INSERT INTO conta VALUES (1, 1999, 0);
          ''');
          // É aqui que o SQLite guarda o número do schemaVersion.
          banco.userVersion = 1;
        },
      ),
    );
    addTearDown(bancoLocal.close);

    final conta = await bancoLocal.select(bancoLocal.contaTable).getSingle();
    expect(conta.saldo, 1999);

    final fila = await bancoLocal.select(bancoLocal.transferenciaTable).get();
    expect(fila, isEmpty); // sem a migração: "no such table: transferencia"
  });
}
