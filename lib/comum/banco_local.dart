import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// Abre o banco SQLite do celular. É um arquivo só, dentro da pasta privada do app:
// os outros aplicativos não conseguem ler.
class BancoLocal {
  // static = um só para o app inteiro. Guardamos o Future, e não o Database, para
  // que duas telas pedindo ao mesmo tempo recebam o MESMO banco, sem abrir duas vezes.
  static Future<Database>? _banco;

  // ??= quer dizer: "se ainda for nulo, preencha; se não, use o que já tem".
  static Future<Database> abrir() => _banco ??= _abrir();

  static Future<Database> _abrir() async {
    // join monta o caminho com a barra certa: .../databases/carteira.db
    final caminho = join(await getDatabasesPath(), 'carteira.db');

    return openDatabase(
      caminho,
      // O número da versão das tabelas. Quando elas mudarem, vira 2, e o
      // onUpgrade faz a mudança em quem já tem o app. É o papel do Flyway.
      version: 1,
      // Roda só na primeira vez, quando o arquivo ainda não existe.
      onCreate: (banco, versao) async {
        await banco.execute('''
          CREATE TABLE conta (
            usuario_id INTEGER PRIMARY KEY,
            saldo INTEGER NOT NULL,
            atualizado_em TEXT NOT NULL
          )
        ''');
        // Datas viram TEXT, porque o SQLite não tem um tipo próprio para elas.
        await banco.execute('''
          CREATE TABLE lancamento (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            usuario_id INTEGER NOT NULL,
            descricao TEXT NOT NULL,
            centavos INTEGER NOT NULL,
            criado_em TEXT NOT NULL
          )
        ''');
      },
    );
  }
}
