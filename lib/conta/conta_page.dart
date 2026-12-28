import 'package:carteira_app/extrato/lancamento_dto.dart';
import 'package:flutter/material.dart';

import '../extrato/lancamento_item.dart';
import 'saldo_card.dart';

// Dados de mentira. Na etapa 4 eles passam a vir da carteira.
const _extrato = [
  LancamentoDTO(descricao: 'Depósito', centavos: 20000),
  LancamentoDTO(descricao: 'Mercado', centavos: -5000),
  LancamentoDTO(descricao: 'Cinema', centavos: -3000),
];

// A tela principal: junta o cartão do saldo com a lista do extrato.
class ContaPage extends StatelessWidget {
  const ContaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minha carteira')),
      body: Column(
        children: [
          const SaldoCard(saldo: 12000), // 20000 - 5000 - 3000
          // A lista quer altura infinita, porque rola. O Expanded põe um limite:
          // "fique com o que sobrou da tela abaixo do cartão".
          Expanded(
            // isEmpty = "a lista está vazia?". É o @if / @else do Angular em ? e :
            child: _extrato.isEmpty
                // Vazia: um aviso no meio do espaço que seria da lista.
                ? const Center(child: Text('Nenhum lançamento ainda'))
                // Com lançamentos: builder só cria as linhas que aparecem, mais
                // algumas de folga, e as outras conforme a pessoa rola.
                : ListView.builder(
                    itemCount: _extrato.length,
                    // Chamado para cada linha visível. indice começa em 0.
                    itemBuilder: (context, indice) =>
                        LancamentoItem(lancamento: _extrato[indice]),
                  ),
          ),
        ],
      ),
    );
  }
}
