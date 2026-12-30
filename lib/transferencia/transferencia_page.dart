import 'package:carteira_app/comum/api_client.dart';
import 'package:carteira_app/comum/dinheiro_utils.dart';
import 'package:carteira_app/login/sessao_notifier.dart';
import 'package:carteira_app/transferencia/transferencia_dto.dart';
import 'package:carteira_app/transferencia/transferencia_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TransferenciaPage extends ConsumerStatefulWidget {
  final int saldo; // em centavos, para não deixar transferir mais do que tem

  const TransferenciaPage({super.key, required this.saldo});

  @override
  ConsumerState<TransferenciaPage> createState() => _TransferenciaPageState();
}

class _TransferenciaPageState extends ConsumerState<TransferenciaPage> {
  // A chave dá acesso ao formulário de fora dele, para mandar validar tudo de uma vez.
  final _formKey = GlobalKey<FormState>();

  // O controller guarda o que foi digitado no campo. Para ler: _valorController.text
  final _contaController = TextEditingController();
  final _valorController = TextEditingController();

  bool _enviando = false;
  String? _erro;

  // dispose = o ngOnDestroy do Angular: roda quando a tela sai de vez.
  @override
  void dispose() {
    _contaController.dispose();
    _valorController.dispose();
    super.dispose();
  }

  // Regra do validator: devolve o texto do erro, ou null quando está tudo certo.
  String? _validarConta(String? texto) {
    // tryParse tenta virar número e devolve null se não der, sem estourar erro.
    final conta = int.tryParse(texto ?? '');
    if (conta == null || conta <= 0) {
      return 'Informe o número da conta';
    }
    return null;
  }

  String? _validarValor(String? texto) {
    final centavos = lerCentavos(texto ?? '');
    if (centavos == null || centavos == 0) {
      return 'Informe um valor, como 10,50';
    }
    if (centavos > widget.saldo) {
      return 'O valor é maior que o seu saldo';
    }
    return null;
  }

  // O primeiro envio: valida, pergunta e cria o pagamento.
  Future<void> _transferir() async {
    if (!_formKey.currentState!.validate()) {
      return; // algum campo está errado: não continua
    }

    // Aqui o "!" é seguro, porque o validator já recusou o valor nulo.
    final centavos = lerCentavos(_valorController.text)!;
    final conta = int.parse(_contaController.text);

    // showDialog abre uma janelinha e devolve o que o botão mandar no pop.
    // <bool> = esperamos true ou false.
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar transferência?'),
        content: Text('${formatarCentavos(centavos)} para a conta $conta'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    // Tocar fora da janelinha devolve null. Por isso "!= true", e não "== false".
    if (confirmou != true || !mounted) {
      return;
    }

    final sessao = ref.read(sessaoProvider);
    if (sessao == null) {
      return; // a sessão acabou com a janelinha aberta: o app já vai ao login
    }

    // A chave nasce aqui, UMA vez, depois do "Confirmar".
    await _enviar(
      TransferenciaDTO.nova(
        pagadorId: sessao.usuarioId,
        recebedorId: conta,
        centavos: centavos,
      ),
    );
  }

  Future<void> _enviar(TransferenciaDTO transferencia) async {
    setState(() {
      _enviando = true;
      _erro = null;
    });

    try {
      final paga = await ref
          .read(transferenciaServiceProvider)
          .transferir(transferencia);
      if (!mounted) {
        return;
      }
      // Fecha nos dois casos. A dúvida não trava mais a tela: o pagamento está
      // guardado na fila, com a chave dele.
      context.pop(paga);
    } on ApiException catch (erro) {
      // A carteira disse "não": nada foi pago. Pode corrigir e enviar outro.
      _mostrarErro(erro.mensagem);
    } catch (_) {
      // Exemplo: o celular está sem espaço, e o banco não conseguiu gravar.
      _mostrarErro(
        'Algo deu errado. Confira o extrato antes de tentar de novo',
      );
    }
  }

  void _mostrarErro(String mensagem) {
    if (!mounted) {
      return;
    }
    setState(() {
      _enviando = false;
      _erro = mensagem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final erro = _erro;

    // PopScope = controla o botão voltar. Enquanto envia, ele não sai da tela.
    return PopScope(
      canPop: !_enviando,
      child: Scaffold(
        appBar: AppBar(title: const Text('Transferir')),
        body: Form(
          key: _formKey,
          // ListView, e não Column, para a tela rolar quando o teclado abrir.
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _contaController,
                enabled: !_enviando,
                decoration: const InputDecoration(
                  labelText: 'Conta de destino',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number, // abre o teclado de números
                validator: _validarConta,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _valorController,
                enabled: !_enviando,
                decoration: const InputDecoration(
                  labelText: 'Valor',
                  // Aparece no campo, mas não entra no texto.
                  prefixText: 'R\$ ',
                  border: OutlineInputBorder(),
                ),
                // decimal: true = teclado de números com vírgula ou ponto
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: _validarValor,
              ),
              if (erro != null) ...[
                const SizedBox(height: 16),
                Text(
                  erro,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton(
                // onPressed nulo = botão desabilitado. Evita dois toques seguidos.
                onPressed: _enviando ? null : _transferir,
                child: Text(_enviando ? 'Enviando...' : 'Transferir'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
