import 'package:carteira_app/aviso/aviso_dto.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// O único arquivo que conversa com o Firebase, junto do AvisoDTO.
class AvisoService {
  // Liga os avisos neste celular. false = não deu, e o app segue sem eles.
  Future<bool> ligar() async {
    try {
      // Lê a configuração que veio do google-services.json.
      await Firebase.initializeApp();
      final mensageiro = FirebaseMessaging.instance;

      // Do Android 13 em diante, só mostra notificação quem a pessoa autorizou.
      // Se ela disser não, seguimos: com o app aberto, o aviso ainda aparece.
      await mensageiro.requestPermission();

      // O FID é o "endereço" deste app neste celular. É para ele que se manda.
      // Escute ANTES de registrar, senão a resposta pode passar sem ser vista.
      mensageiro.onRegistered.listen((fid) {
        // Só no desenvolvimento. Na 11.2 ele vai para o nosso servidor.
        if (kDebugMode) {
          debugPrint('FID deste celular: $fid');
        }
      });
      await mensageiro.register();
      return true;
    } catch (erro) {
      // Sem google-services.json, sem internet ou sem Google Play no aparelho.
      // Aviso é um extra: a falta dele nunca pode impedir o uso da carteira.
      debugPrint('Avisos desligados: $erro');
      return false;
    }
  }

  // O app está ABERTO na tela. O Android não mostra nada: quem mostra é o app.
  Stream<AvisoDTO> get recebidos => FirebaseMessaging.onMessage.map(
    (mensagem) => AvisoDTO.fromMensagem(mensagem, tocado: false),
  );

  // O app estava em SEGUNDO PLANO e a pessoa tocou na notificação.
  Stream<AvisoDTO> get tocados => FirebaseMessaging.onMessageOpenedApp.map(
    (mensagem) => AvisoDTO.fromMensagem(mensagem, tocado: true),
  );
}

final avisoServiceProvider = Provider((ref) => AvisoService());
