import 'package:carteira_app/comum/dinheiro_utils.dart';
import 'package:carteira_app/extrato/lancamento_dto.dart';
import 'package:flutter/material.dart';

// A tela de detalhe de UM lançamento. Stateless, porque só mostra o que recebe.
class LancamentoPage extends StatelessWidget {
  final LancamentoDTO lancamento;

  const LancamentoPage({super.key, required this.lancamento});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // A seta de voltar aparece sozinha, porque há outra tela embaixo na pilha.
      appBar: AppBar(title: const Text('Detalhe')),
      body: ListView(
        // Poucos itens fixos: ListView simples, sem builder.
        children: [
          // ListTile de duas linhas: title em cima e subtitle embaixo.
          ListTile(
            title: const Text('Descrição'),
            subtitle: Text(lancamento.descricao),
          ),
          ListTile(
            title: const Text('Valor'),
            // abs() tira o sinal, porque a linha de baixo já diz se entrou ou saiu.
            subtitle: Text(formatarCentavos(lancamento.centavos.abs())),
          ),
          ListTile(
            title: const Text('Tipo'),
            subtitle: Text(lancamento.entrou ? 'Entrada' : 'Saída'),
          ),
        ],
      ),
    );
  }
}
