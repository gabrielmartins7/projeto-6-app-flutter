import 'package:carteira_app/comum/data_utils.dart';
import 'package:carteira_app/comum/dinheiro_utils.dart';
import 'package:carteira_app/transferencia/transferencia_dto.dart';
import 'package:flutter/material.dart';

// UMA linha da fila, mostrada acima do extrato.
class TransferenciaItem extends StatelessWidget {
  final TransferenciaDTO transferencia;
  final VoidCallback onEsquecer; // a pessoa já leu a recusa

  const TransferenciaItem({
    super.key,
    required this.transferencia,
    required this.onEsquecer,
  });

  @override
  Widget build(BuildContext context) {
    final motivo = transferencia.motivoDaRecusa;
    final quando = formatarDataHora(transferencia.criadaEm);
    final valor = formatarCentavos(transferencia.centavos);

    return ListTile(
      leading: Icon(motivo == null ? Icons.schedule : Icons.error_outline),
      title: Text('$valor para a conta ${transferencia.recebedorId}'),
      subtitle: Text(
        motivo == null
            ? 'Aguardando envio desde $quando'
            : 'Não foi feita. $motivo',
      ),
      // Só a recusada pode sair da lista: a que espera talvez já tenha sido paga.
      trailing: motivo == null
          ? null
          : IconButton(
              tooltip: 'Dispensar',
              icon: const Icon(Icons.close),
              onPressed: onEsquecer,
            ),
    );
  }
}
