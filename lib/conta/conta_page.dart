import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/comum/dinheiro_utils.dart';
import 'package:carteira_app/conta/conta_service.dart';
import 'package:carteira_app/conta/saldo_card.dart';
import 'package:carteira_app/extrato/lancamento_dto.dart';
import 'package:carteira_app/extrato/lancamento_item.dart';
import 'package:carteira_app/extrato/lancamento_page.dart';
import 'package:carteira_app/login/login_page.dart';
import 'package:carteira_app/login/sessao_dto.dart';
import 'package:carteira_app/transferencia/transferencia_page.dart';
import 'package:flutter/material.dart';

class ContaPage extends StatefulWidget {
  final SessaoDTO sessao; // vem do login

  const ContaPage({super.key, required this.sessao});

  @override
  State<ContaPage> createState() => _ContaPageState();
}

class _ContaPageState extends State<ContaPage> {
  // late = "vai receber valor depois, mas antes de alguém usar".
  // Recebe no initState, porque aqui em cima o widget ainda não está disponível.
  late final ContaService _contaService;

  bool _carregando = true;
  String? _erro;
  int _saldo = 0; // agora quem sabe o saldo é a carteira, não uma soma do app
  List<LancamentoDTO> _extrato = [];

  int get _entrou => _extrato
      .where((lancamento) => lancamento.entrou)
      .fold(0, (total, lancamento) => total + lancamento.centavos);

  int get _saiu => _extrato
      .where((lancamento) => !lancamento.entrou)
      .fold(0, (total, lancamento) => total + lancamento.centavos);

  // initState = o ngOnInit do Angular: roda UMA vez, quando a tela nasce.
  // Não pode ser async, então ele só dispara o _carregar e segue.
  @override
  void initState() {
    super.initState();
    _contaService = ContaService(ApiClient(token: widget.sessao.token));
    _carregar();
  }

  Future<void> _carregar() async {
    final usuarioId = widget.sessao.usuarioId;
    try {
      // Sem await: os dois pedidos saem JUNTOS. É o forkJoin do RxJS.
      final pedidoDoSaldo = _contaService.buscarSaldo(usuarioId);
      final pedidoDoExtrato = _contaService.buscarExtrato(usuarioId);
      // Espera os dois. Se um falhar, o erro cai no catch, aqui embaixo.
      await Future.wait([pedidoDoSaldo, pedidoDoExtrato]);
      // Já chegaram, então estes await respondem na hora.
      final saldo = await pedidoDoSaldo;
      final extrato = await pedidoDoExtrato;

      if (!mounted) {
        return;
      }
      setState(() {
        _saldo = saldo;
        _extrato = extrato;
        _erro = null;
        _carregando = false;
      });
    } on ApiException catch (erro) {
      if (!mounted) {
        return;
      }
      // 401 = o token venceu (ele dura 30 minutos). Precisa entrar de novo.
      if (erro.status == 401) {
        _sair();
        return;
      }
      setState(() {
        _erro = erro.mensagem;
        _carregando = false;
      });
    }
  }

  void _tentarDeNovo() {
    setState(() {
      _carregando = true;
    });
    _carregar();
  }

  // Esquecer o token é sair: ele só existe na memória, dentro desta tela.
  void _sair() {
    Navigator.pushReplacement<void, void>(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void _abrirDetalhe(LancamentoDTO lancamento) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) => LancamentoPage(lancamento: lancamento),
      ),
    );
  }

  Future<void> _abrirTransferencia() async {
    final lancamento = await Navigator.push<LancamentoDTO>(
      context,
      MaterialPageRoute(builder: (context) => TransferenciaPage(saldo: _saldo)),
    );
    if (lancamento == null || !mounted) {
      return;
    }

    // Não mexemos no extrato: ele é da carteira, e ela ainda não sabe de nada.
    // Mostrar um lançamento que não existe seria mentir para a pessoa.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Simulação: o envio de verdade chega na etapa 9'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Só dá para transferir depois de saber o saldo.
    final pronto = !_carregando && _erro == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha carteira'),
        // actions = os botões do lado direito da barra
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: _sair,
          ),
        ],
      ),
      // Nulo = sem botão.
      floatingActionButton: pronto
          ? FloatingActionButton.extended(
              onPressed: _abrirTransferencia,
              icon: const Icon(Icons.send),
              label: const Text('Transferir'),
            )
          : null,
      body: _montarCorpo(),
    );
  }

  // Toda tela que busca dados tem três caras: carregando, erro e pronta.
  Widget _montarCorpo() {
    if (_carregando) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Carregando'),
      );
    }

    final erro = _erro;
    if (erro != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(erro),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _tentarDeNovo,
              child: const Text('Tentar de novo'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        SaldoCard(saldo: _saldo),
        // A carteira manda só os 20 mais novos, então o resumo é só deles.
        const Text('Nos últimos lançamentos'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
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
              // Puxar a lista para baixo chama o _carregar de novo.
              : RefreshIndicator(
                  onRefresh: _carregar,
                  child: ListView.builder(
                    // Deixa puxar mesmo quando a lista é curta e não rola.
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: _extrato.length,
                    itemBuilder: (context, indice) {
                      final lancamento = _extrato[indice];
                      return LancamentoItem(
                        lancamento: lancamento,
                        onTap: () => _abrirDetalhe(lancamento),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
