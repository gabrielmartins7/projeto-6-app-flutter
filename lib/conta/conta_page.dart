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
import 'package:carteira_app/comum/data_utils.dart';
import 'package:carteira_app/conta/conta_dto.dart';
import 'package:carteira_app/conta/conta_repository.dart';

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
  bool _saindo = false; // true depois do toque em Sair
  String? _erro;
  ContaDTO? _conta; // nulo enquanto não houver nada para mostrar

  // ?. = "se _conta for nula, pare e devolva nulo". Aí o ?? dá o valor padrão.
  int get _saldo => _conta?.saldo ?? 0;
  List<LancamentoDTO> get _extrato => _conta?.extrato ?? const [];

  int get _entrou => _extrato
      .where((lancamento) => lancamento.entrou)
      .fold(0, (total, lancamento) => total + lancamento.centavos);

  int get _saiu => _extrato
      .where((lancamento) => !lancamento.entrou)
      .fold(0, (total, lancamento) => total + lancamento.centavos);

  // initState = o ngOnInit do Angular: roda UMA vez, quando a tela nasce.
  // Não pode ser async, então ele só dispara o _carregar e segue.
  @override
  @override
  void initState() {
    super.initState();
    _contaService = ContaService(
      ApiClient(token: widget.sessao.token),
      const ContaRepository(),
    );
    _carregar();
  }

  Future<void> _carregar() async {
    final usuarioId = widget.sessao.usuarioId;
    try {
      // 1. O que está no celular aparece na hora.
      if (_conta == null) {
        final guardada = await _contaService.buscarGuardada(usuarioId);
        if (!mounted) {
          return;
        }
        setState(() {
          _conta = guardada;
        });
      }

      // 2. Enquanto a pessoa já lê, buscamos o que há de novo.
      final nova = await _contaService.buscarNova(usuarioId);
      // Saiu durante a espera? Não grave: o Sair acabou de apagar tudo.
      if (!mounted || _saindo) {
        return;
      }
      setState(() {
        _conta = nova;
        _erro = null;
        _carregando = false;
      });

      // 3. Guarda para a próxima vez.
      await _contaService.guardar(usuarioId, nova);
    } on ApiException catch (erro) {
      if (!mounted || _saindo) {
        return;
      }
      // 401 = o token venceu (ele dura 30 minutos). Precisa entrar de novo.
      if (erro.status == 401) {
        _irParaLogin();
        return;
      }
      // _conta fica como está: melhor um dado velho, com aviso, do que nada.
      setState(() {
        _erro = erro.mensagem;
        _carregando = false;
      });
    }
  }

  void _tentarDeNovo() {
    setState(() {
      _carregando = true;
      _erro = null; // sem erro e sem conta, a tela mostra o "carregando"
    });
    _carregar();
  }

  // Sair apaga os dados do celular. O token some junto com esta tela.
  Future<void> _sair() async {
    _saindo = true; // sem setState, porque nada muda na tela
    await _contaService.esquecerTudo();
    if (mounted) {
      _irParaLogin();
    }
  }

  void _irParaLogin() {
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
    final conta = _conta;
    final erro = _erro;

    // Nada para mostrar ainda: ou está carregando, ou deu erro.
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
              onPressed: _tentarDeNovo,
              child: const Text('Tentar de novo'),
            ),
          ],
        ),
      );
    }

    // Há dados, novos ou guardados. A data diz de quando eles são.

    return Column(
      children: [
        SaldoCard(saldo: _saldo),
        if (erro != null)
          Text(
            '$erro. Puxe para tentar de novo',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        Text(
          _carregando
              ? 'Atualizando... Dados de ${formatarDataHora(conta.atualizadoEm)}'
              : 'Atualizado em ${formatarDataHora(conta.atualizadoEm)}',
        ),
        const SizedBox(height: 8),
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
