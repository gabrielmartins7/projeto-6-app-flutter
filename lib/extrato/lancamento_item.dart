import 'package:carteira_app/comum/data_utils.dart';
import 'package:carteira_app/comum/dinheiro_utils.dart';
import 'package:carteira_app/extrato/lancamento_dto.dart';
import 'package:flutter/material.dart';

// UMA linha do extrato. Stateless, porque só mostra o que recebe e não muda sozinha.
class LancamentoItem extends StatelessWidget {
  // É o input.required() do Angular: quem usa o widget é obrigado a passar.
  final LancamentoDTO lancamento;

  // É o output() do Angular: a linha avisa que foi tocada, e quem usa decide o que fazer.
  // VoidCallback = uma função sem parâmetro que não devolve nada.
  final VoidCallback onTap;

  const LancamentoItem({
    super.key,
    required this.lancamento,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // shade800 = um tom escuro, que dá para ler bem no fundo claro.
    final cor = lancamento.entrou ? Colors.green.shade800 : Colors.red.shade800;

    // ListTile = linha pronta do Material, com três lugares:
    // leading (esquerda), title (meio) e trailing (direita).
    return ListTile(
      onTap: onTap, // só repassa: a linha não sabe qual tela vai abrir
      leading: Icon(
        lancamento.entrou ? Icons.arrow_downward : Icons.arrow_upward,
        color: cor,
      ),
      title: Text(lancamento.descricao),
      subtitle: Text(formatarDataHora(lancamento.criadoEm)),
      trailing: Text(
        formatarCentavos(lancamento.centavos),
        style: TextStyle(color: cor, fontSize: 16),
      ),
    );
  }
}
