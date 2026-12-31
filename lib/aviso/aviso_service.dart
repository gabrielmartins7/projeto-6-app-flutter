import 'dart:async';

import 'package:carteira_app/aviso/aviso_dto.dart';
import 'package:carteira_app/comum/api_client.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// O serviço de notificações é OUTRO servidor (projeto 5), em outra porta. Ele
// aceita o mesmo token, porque confere a assinatura da carteira.
const _avisosUrl = String.fromEnvironment(
  'AVISOS_URL',
  defaultValue: 'http://10.0.2.2:8081',
);

// O único arquivo que conversa com o Firebase, junto do AvisoDTO.
class AvisoService {
  final ApiClient apiClient;

  AvisoService(this.apiClient);

  String? _fid; // o endereço deste celular. Nulo = o Firebase ainda não deu.
  StreamSubscription<String>? _escuta;

  // Liga os avisos neste celular. false = não deu, e o app segue sem eles.
  Future<bool> ligar() async {
    try {
      // Lê a configuração que veio do google-services.json.
      await Firebase.initializeApp();
      final mensageiro = FirebaseMessaging.instance;

      // Do Android 13 em diante, só mostra notificação quem a pessoa autorizou.
      // Se ela disser não, seguimos: com o app aberto, o aviso ainda aparece.
      await mensageiro.requestPermission();

      // Já temos o endereço? Outra pessoa entrou sem fechar o app: basta contar
      // ao servidor que o celular mudou de dono.
      final conhecido = _fid;
      if (conhecido != null) {
        await registrar(conhecido);
        return true;
      }

      // Escute ANTES de registrar, senão a resposta pode passar sem ser vista.
      // ??= uma escuta só, mesmo que o ligar() rode de novo.
      _escuta ??= mensageiro.onRegistered.listen(registrar);
      await mensageiro.register();
      return true;
    } catch (erro) {
      // Sem google-services.json, sem internet ou sem Google Play no aparelho.
      // Aviso é um extra: a falta dele nunca pode impedir o uso da carteira.
      debugPrint('Avisos desligados: $erro');
      return false;
    }
  }

  // "Este celular agora é meu." De quem ele é, o servidor lê no token.
  Future<void> registrar(String fid) async {
    _fid = fid;
    try {
      await apiClient.put('$_avisosUrl/aparelhos/$fid');
    } on ApiException catch (erro) {
      // O app tenta de novo na próxima vez que abrir.
      debugPrint('Celular não registrado para avisos: ${erro.mensagem}');
    }
  }

  // "Não me avise mais aqui." Chamado quando a pessoa sai.
  Future<void> esquecer() async {
    final fid = _fid;
    if (fid == null) {
      return; // nunca foi registrado
    }
    try {
      // No máximo 3 segundos: sem internet, ninguém fica preso na tela.
      await apiClient
          .delete('$_avisosUrl/aparelhos/$fid')
          .timeout(const Duration(seconds: 3));
    } on Exception {
      // Não deu? O servidor troca o dono quando a próxima pessoa entrar.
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

final avisoServiceProvider = Provider(
  (ref) => AvisoService(ref.watch(apiClientProvider)),
);
