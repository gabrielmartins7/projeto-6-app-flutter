import 'package:carteira_app/aviso/aviso_dto.dart';
import 'package:carteira_app/aviso/aviso_service.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Guarda o último aviso que chegou. Nulo = nenhum ainda.
class AvisoNotifier extends Notifier<AvisoDTO?> {
  @override
  AvisoDTO? build() {
    final usuarioId = ref.watch(
      sessaoProvider.select((sessao) => sessao?.usuarioId),
    );
    // Só depois do login: pedir permissão a quem nem entrou assusta.
    if (usuarioId != null) {
      final avisoService = ref.watch(avisoServiceProvider);

      // Cada listen precisa do seu cancel, como o unsubscribe do Angular.
      // Sem isso, sair e entrar de novo mostraria cada aviso duas vezes.
      final recebidos = avisoService.recebidos.listen(_guardar);
      final tocados = avisoService.tocados.listen(_guardar);
      ref.onDispose(recebidos.cancel);
      ref.onDispose(tocados.cancel);

      avisoService.ligar(); // sem await: a tela não espera pelo Firebase
    }
    return null;
  }

  void _guardar(AvisoDTO aviso) => state = aviso;
}

final avisoProvider = NotifierProvider<AvisoNotifier, AvisoDTO?>(
  AvisoNotifier.new,
);
