import 'package:carteira_app/comum/data_utils.dart';
import 'package:carteira_app/comum/dinheiro_utils.dart';
import 'package:carteira_app/conta/conta_notifier.dart';
import 'package:carteira_app/conta/saldo_card.dart';
import 'package:carteira_app/extrato/lancamento_dto.dart';
import 'package:carteira_app/extrato/lancamento_item.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:carteira_app/transferencia/transferencia_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carteira_app/rotas/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:carteira_app/transferencia/transferencia_dto.dart';
import 'package:carteira_app/transferencia/transferencia_service.dart';

// Voltou a ser sem estado: agora ela só desenha o que o contaProvider diz.
class ContaPage extends ConsumerWidget {
  const ContaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // watch = leia agora e redesenhe quando a conta mudar.
    final estado = ref.watch(contaProvider);
    final conta = estado.conta;
    // Enquanto o banco não responde, o value é nulo. Aí usamos a lista vazia.
    final fila = ref.watch(filaProvider).value ?? const <TransferenciaDTO>[];

    // O que está na fila já tem destino: não conta como dinheiro livre.
    final naFila = fila
        .where((transferencia) => !transferencia.recusada)
        .fold(0, (total, transferencia) => total + transferencia.centavos);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha carteira'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            // read = leia uma vez só. É o certo dentro de um toque.
            // .notifier = o objeto com os métodos, e não o valor.
            onPressed: () => ref.read(sessaoProvider.notifier).sair(),
          ),
        ],
      ),
      // Basta ter um saldo, mesmo velho: sem internet, a transferência vai para
      // a fila. Quem confere o saldo de verdade é a carteira.
      floatingActionButton: conta != null
          ? FloatingActionButton.extended(
              // Exemplo: R$ 100 de saldo e R$ 30 na fila = R$ 70 livres.
              onPressed: () =>
                  _abrirTransferencia(context, ref, conta.saldo - naFila),
              icon: const Icon(Icons.send),
              label: const Text('Transferir'),
            )
          : null,
      body: _montarCorpo(context, ref, estado, fila),
    );
  }

  // Toda tela que busca dados tem três caras: carregando, erro e pronta.
  Widget _montarCorpo(
    BuildContext context,
    WidgetRef ref,
    ContaState estado,
    List<TransferenciaDTO> fila,
  ) {
    final conta = estado.conta;
    final erro = estado.erro;

    if (conta == null) {
      if (erro == null) {
        return const Center(
          child: CircularProgressIndicator(semanticsLabel: 'Carregando'),
        );
      }
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(erro),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => ref.read(contaProvider.notifier).carregar(),
              child: const Text('Tentar de novo'),
            ),
          ],
        ),
      );
    }

    final quando = formatarDataHora(conta.atualizadoEm);
    return Column(
      children: [
        SaldoCard(saldo: conta.saldo),
        if (erro != null)
          Text(
            '$erro. Puxe para tentar de novo',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        Text(
          estado.carregando
              ? 'Atualizando... Dados de $quando'
              : 'Atualizado em $quando',
        ),
        const SizedBox(height: 8),
        const Text('Nos últimos lançamentos'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Entrou ${formatarCentavos(conta.entrou)}'),
              Text('Saiu ${formatarCentavos(conta.saiu.abs())}'),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(contaProvider.notifier).carregar(),
            child: ListView(
              // Deixa puxar mesmo com a lista curta ou vazia.
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 88),
              children: [
                // Primeiro a fila, depois o extrato, na mesma lista.
                for (final transferencia in fila)
                  TransferenciaItem(
                    transferencia: transferencia,
                    onEsquecer: () => ref
                        .read(transferenciaServiceProvider)
                        .esquecer(transferencia),
                  ),
                if (conta.extrato.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('Nenhum lançamento ainda')),
                  ),
                for (final lancamento in conta.extrato)
                  LancamentoItem(
                    lancamento: lancamento,
                    onTap: () => _abrirDetalhe(context, lancamento),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _abrirDetalhe(BuildContext context, LancamentoDTO lancamento) {
    // push = empilha. O extra leva o objeto junto.
    context.push(Rotas.lancamento, extra: lancamento);
  }

  Future<void> _abrirTransferencia(
    BuildContext context,
    WidgetRef ref,
    int saldo,
  ) async {
    // <bool> = a tela devolve true quando a transferência foi feita.
    final transferiu = await context.push<bool>(
      Rotas.transferencia,
      extra: saldo,
    );
    // Sem State, o mounted vem do context. A regra é a mesma.
    if (!context.mounted) {
      return;
    }

    // Busca sempre, até quando a pessoa só voltou: se ficou a dúvida, é no
    // extrato novo que ela descobre se o dinheiro saiu.
    ref.read(contaProvider.notifier).carregar();

    // Nulo = a pessoa só voltou, sem transferir.
    if (transferiu != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            transferiu
                ? 'Transferência feita'
                : 'Ainda sem resposta da carteira. A transferência está guardada '
                      'e será enviada quando der',
          ),
        ),
      );
    }
  }
}
