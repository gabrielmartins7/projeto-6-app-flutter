import 'package:firebase_messaging/firebase_messaging.dart';

// UM aviso que chegou do servidor.
class AvisoDTO {
  final String texto;
  final bool tocado; // true = a pessoa tocou na notificação

  const AvisoDTO({required this.texto, required this.tocado});

  // RemoteMessage = a mensagem do jeito que o Firebase entrega.
  factory AvisoDTO.fromMensagem(
    RemoteMessage mensagem, {
    required bool tocado,
  }) => AvisoDTO(
    // O texto pode faltar. Nunca confie que um campo de fora veio preenchido.
    texto: mensagem.notification?.body ?? 'Há novidades na sua conta',
    tocado: tocado,
  );
}
