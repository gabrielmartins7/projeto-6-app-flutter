import 'package:carteira_app/comum/dinheiro_utils.dart';
import 'package:carteira_app/conta/saldo_card.dart';
import 'package:carteira_app/extrato/lancamento_dto.dart';
import 'package:carteira_app/extrato/lancamento_item.dart';
import 'package:carteira_app/extrato/lancamento_page.dart';
import 'package:carteira_app/transferencia/transferencia_page.dart';
import 'package:flutter/material.dart';

// Virou Stateful: agora o extrato muda com a tela aberta.
class ContaPage extends StatefulWidget {
  const ContaPage({super.key});

  @override
  State<ContaPage> createState() => _ContaPageState();
}

class _ContaPageState extends State<ContaPage> {
  // O estado da tela. final = a variável aponta sempre para a MESMA lista,
  // mas a lista pode ganhar itens. Sem const, porque lista const não muda.
  // Dados de mentira: na etapa 4 eles passam a vir da carteira.
  final List<LancamentoDTO> _extrato = [
    const LancamentoDTO(descricao: 'Depósito', centavos: 20000),
    const LancamentoDTO(descricao: 'Mercado', centavos: -5000),
    const LancamentoDTO(descricao: 'Cinema', centavos: -3000),
  ];

  // Saldo não é guardado: é CALCULADO do extrato. É o computed() do Angular.
  // Assim os dois nunca discordam. fold começa em 0 e vai somando item por item.
  int get _saldo =>
      _extrato.fold(0, (total, lancamento) => total + lancamento.centavos);

  // where filtra e fold soma. Só os positivos: 20000.
  int get _entrou => _extrato
      .where((lancamento) => lancamento.entrou)
      .fold(0, (total, lancamento) => total + lancamento.centavos);

  // Só os negativos: -8000. O "!" na frente quer dizer "não".
  int get _saiu => _extrato
      .where((lancamento) => !lancamento.entrou)
      .fold(0, (total, lancamento) => total + lancamento.centavos);

  // Sem async nem await: a tela de detalhe não devolve nada.
  // <void> = não esperamos resultado.
  void _abrirDetalhe(LancamentoDTO lancamento) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => LancamentoPage(lancamento: lancamento),
      ),
    );
  }

  // async porque espera a pessoa terminar na outra tela, e isso pode demorar.
  Future<void> _abrirTransferencia() async {
    // push = empilha a tela nova por cima desta, que continua viva embaixo.
    // <LancamentoDTO> = o tipo do que a outra tela vai devolver ao fechar.
    final lancamento = await Navigator.push<LancamentoDTO>(
      context,
      MaterialPageRoute(
        // Os dados vão pelo construtor, como em qualquer widget.
        builder: (context) => TransferenciaPage(saldo: _saldo),
      ),
    );

    // null = voltou pela seta, sem transferir.
    // mounted = "esta tela ainda existe?". Sempre confira depois de um await,
    // porque a tela pode ter sido fechada enquanto você esperava.
    if (lancamento == null || !mounted) {
      return;
    }

    setState(() {
      _extrato.insert(0, lancamento); // posição 0 = o mais novo em cima
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        // abs() tira o sinal: -1050 vira 1050
        content: Text(
          '${formatarCentavos(lancamento.centavos.abs())} enviados',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minha carteira')),
      // O botão que flutua no canto da tela.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirTransferencia,
        icon: const Icon(Icons.send),
        label: const Text('Transferir'),
      ),
      body: Column(
        children: [
          // Sem const: o saldo agora muda.
          SaldoCard(saldo: _saldo),
          Padding(
            // symmetric + horizontal = espaço só nos lados
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              // spaceBetween = um em cada ponta, com o espaço no meio
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Entrou ${formatarCentavos(_entrou)}'),
                Text('Saiu ${formatarCentavos(_saiu.abs())}'),
              ],
            ),
          ),
          Expanded(
            child: _extrato.isEmpty
                ? const Center(child: Text('Nenhum lançamento ainda'))
                : ListView.builder(
                    // Folga no fim, para o botão não cobrir o último lançamento.
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: _extrato.length,
                    itemBuilder: (context, indice) {
                      final lancamento = _extrato[indice];
                      return LancamentoItem(
                        lancamento: lancamento,
                        // () => adia a chamada para a hora do toque. Sem isso,
                        // a tela abriria durante o desenho da lista.
                        onTap: () => _abrirDetalhe(lancamento),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
