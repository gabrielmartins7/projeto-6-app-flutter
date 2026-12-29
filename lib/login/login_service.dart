import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/login/sessao_dto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginService {
  final ApiClient apiClient;

  const LoginService(this.apiClient);

  // POST /login. A senha só passa por aqui: não fica guardada em lugar nenhum.
  Future<SessaoDTO> entrar(String email, String senha) async {
    final json = await apiClient.post('/login', {
      'email': email,
      'senha': senha,
    });
    return SessaoDTO.fromJson(json);
  }
}

// Sem token de propósito: o login é justamente quem busca o token.
final loginServiceProvider = Provider((ref) => const LoginService(ApiClient()));
