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

  // Entrega o token de renovação e recebe um par novo. O antigo deixa de valer.
  Future<SessaoDTO> renovar(String tokenDeRenovacao) async {
    final json = await apiClient.post('/login/renovar', {
      'tokenDeRenovacao': tokenDeRenovacao,
    });
    return SessaoDTO.fromJson(json); // a resposta é igual à do login
  }

  // Encerra a sessão na carteira: o token de renovação para de funcionar lá.
  Future<void> sair(String tokenDeRenovacao) =>
      apiClient.post('/login/sair', {'tokenDeRenovacao': tokenDeRenovacao});
}

final loginServiceProvider = Provider(
  (ref) => LoginService(ref.watch(apiClientProvider)),
);
