import 'dart:convert';

// Quem está usando o app: os dois tokens e o id da pessoa.
class SessaoDTO {
  final String token; // vai em todo pedido e vale 15 minutos
  final String tokenDeRenovacao; // só serve para pedir um par novo; 30 dias
  final int usuarioId;

  const SessaoDTO({
    required this.token,
    required this.tokenDeRenovacao,
    required this.usuarioId,
  });

  // factory = construtor que pode fazer contas antes de criar o objeto.
  // fromJson é o nome mais usado no Flutter para "criar a partir do JSON".
  factory SessaoDTO.fromJson(Map<String, dynamic> json) {
    final token = json['token'] as String;
    return SessaoDTO(
      token: token,
      tokenDeRenovacao: json['tokenDeRenovacao'] as String,
      usuarioId: _lerUsuarioId(token),
    );
  }

  // O contrário do fromJson, com os MESMOS nomes: o que um escreve, o outro lê.
  // O usuarioId não vai: ele já está dentro do token.
  Map<String, dynamic> toJson() => {
    'token': token,
    'tokenDeRenovacao': tokenDeRenovacao,
  };

  // O JWT tem três partes separadas por ponto: cabeçalho.conteúdo.assinatura
  // O conteúdo é um JSON em Base64, e o "sub" dele é o id. Exemplo: {"sub":"1"}
  // Ler não exige senha. O que ninguém consegue é alterar, por causa da assinatura.
  static int _lerUsuarioId(String token) {
    final conteudo = token.split('.')[1];
    // normalize completa com "=" no fim, que o JWT tira para economizar espaço.
    final texto = utf8.decode(base64Url.decode(base64Url.normalize(conteudo)));
    final dados = jsonDecode(texto) as Map<String, dynamic>;
    return int.parse(dados['sub'] as String);
  }
}
