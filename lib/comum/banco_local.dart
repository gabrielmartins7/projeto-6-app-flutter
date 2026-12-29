import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// O arquivo que o Drift escreve sozinho a partir deste aqui. "part" = os dois
// formam um arquivo só. Nunca edite o .g.dart: ele é refeito a cada geração.
part 'banco_local.g.dart';

// Cada classe é uma tabela. É a @Entity com @Table do Spring.
// DataClassName = o nome da classe que representa UMA linha, gerada pelo Drift.
@DataClassName('ContaDomain')
class ContaTable extends Table {
  @override
  String get tableName => 'conta';

  // Os "()" no fim são obrigatórios: é ali que a coluna fica pronta.
  // usuarioId vira usuario_id no banco, como o Hibernate faz.
  IntColumn get usuarioId => integer()();
  IntColumn get saldo => integer()(); // em centavos
  DateTimeColumn get atualizadoEm => dateTime()(); // o Drift converte a data

  // Uma linha por pessoa. As chaves { } aqui são um Set, porque a chave
  // primária pode ter mais de uma coluna.
  @override
  Set<Column> get primaryKey => {usuarioId};
}

@DataClassName('LancamentoDomain')
class LancamentoTable extends Table {
  @override
  String get tableName => 'lancamento';

  IntColumn get id => integer().autoIncrement()(); // já é a chave primária
  IntColumn get usuarioId => integer()();
  TextColumn get descricao => text()();
  IntColumn get centavos => integer()(); // positivo = entrou; negativo = saiu
  DateTimeColumn get criadoEm => dateTime()();
}

// O banco. _$BancoLocal é a classe gerada, que traz as tabelas e as consultas.
@DriftDatabase(tables: [ContaTable, LancamentoTable])
class BancoLocal extends _$BancoLocal {
  // Sem argumento, abre o arquivo na pasta privada do app. O argumento serve
  // para os testes, que usam um banco só na memória.
  BancoLocal([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'carteira'));

  // Mudou uma tabela? Este número sobe, e uma migração ajusta o banco de quem
  // já tem o app. É o papel do V2, V3... do Flyway.
  @override
  int get schemaVersion => 1;
}

// Um banco só para o app inteiro. Substitui o "static" que tínhamos antes.
final bancoLocalProvider = Provider((ref) {
  final bancoLocal = BancoLocal();
  ref.onDispose(bancoLocal.close);
  return bancoLocal;
});
