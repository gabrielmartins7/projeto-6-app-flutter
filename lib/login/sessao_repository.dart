import 'dart:convert';

import 'package:carteira_app/login/sessao_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Guarda a sessão no cofre do celular. O ContaRepository usa o banco comum;
// este usa o FlutterSecureStorage, que cifra (embaralha) antes de gravar.
class SessaoRepository {
  // O cofre é como um Map<String, String>: um nome e um texto. Este é o nome.
  static const _chave = 'sessao';

  final FlutterSecureStorage cofre;

  const SessaoRepository(this.cofre);

  // Devolve nulo quando ninguém entrou neste celular.
  Future<SessaoDTO?> buscar() async {
    try {
      final texto = await cofre.read(key: _chave);
      if (texto == null) {
        return null;
      }
      // O caminho de volta do guardar: texto -> Map -> objeto.
      return SessaoDTO.fromJson(jsonDecode(texto) as Map<String, dynamic>);
    } catch (_) {
      // Sem "on" = pega qualquer erro. Exemplos: a chave do cofre se perdeu, ou
      // o texto é de uma versão antiga do app. Um erro aqui impediria o app de
      // abrir; devolvendo nulo, a pessoa só precisa entrar de novo.
      return null;
    }
  }

  // O cofre só aceita texto: objeto -> Map -> texto.
  Future<void> guardar(SessaoDTO sessao) =>
      cofre.write(key: _chave, value: jsonEncode(sessao.toJson()));

  Future<void> apagar() => cofre.delete(key: _chave);
}

final sessaoRepositoryProvider = Provider(
  (ref) => const SessaoRepository(FlutterSecureStorage()),
);
