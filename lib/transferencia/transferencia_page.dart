import 'package:carteira_app/comum/dinheiro_utils.dart';
import 'package:flutter/material.dart';

class TransferenciaPage extends StatefulWidget {
  final int saldo; // em centavos, para não deixar transferir mais do que tem

  const TransferenciaPage({super.key, required this.saldo});

  @override
  State<TransferenciaPage> createState() => _TransferenciaPageState();
}

class _TransferenciaPageState extends State<TransferenciaPage> {
  // A chave dá acesso ao formulário de fora dele, para mandar validar tudo de uma vez.
  final _formKey = GlobalKey<FormState>();

  // O controller guarda o que foi digitado no campo. Para ler: _valorController.text
  final _contaController = TextEditingController();
  final _valorController = TextEditingController();
  final _descricaoController = TextEditingController();

  // dispose = o ngOnDestroy do Angular: roda quando a tela sai de vez.
  // Todo controller criado precisa ser liberado aqui, senão fica ocupando memória.
  @override
  void dispose() {
    _contaController.dispose();
    _valorController.dispose();
    _descricaoController.dispose();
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

  // Campo opcional: vazio passa direto, porque 0 letras não é maior que 30.
  String? _validarDescricao(String? texto) {
    // trim tira os espaços das pontas, para eles não contarem como letra.
    final descricao = (texto ?? '').trim();
    if (descricao.length > 30) {
      return 'Use até 30 letras';
    }
    return null;
  }

  void _transferir() {
    // validate() chama todos os validators e mostra os erros embaixo dos campos.
    // O "!" diz ao compilador: "garanto que aqui não é nulo". Use com cuidado.
    if (!_formKey.currentState!.validate()) {
      return; // algum campo está errado: não continua
    }

    // Aqui o "!" é seguro, porque o validator já recusou o valor nulo.
    final centavos = lerCentavos(_valorController.text)!;

    // trim: quem digitou só espaços conta como "sem descrição".
    final descricao = _descricaoController.text.trim();

    // SnackBar = o aviso que sobe no rodapé e some sozinho.
    // Ainda não transfere de verdade: isso é a etapa 9.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          descricao.isEmpty
              ? '${formatarCentavos(centavos)} para a conta ${_contaController.text}'
              : '${formatarCentavos(centavos)} para a conta ${_contaController.text}: $descricao',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transferir')),
      body: Form(
        key: _formKey,
        // ListView, e não Column, para a tela rolar quando o teclado abrir.
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _contaController,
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
              decoration: const InputDecoration(
                labelText: 'Valor',
                prefixText: 'R\$ ', // aparece no campo, mas não entra no texto
                border: OutlineInputBorder(),
              ),
              // decimal: true = teclado de números com vírgula ou ponto
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: _validarValor,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descricaoController,
              decoration: const InputDecoration(
                labelText: 'Descrição (opcional)',
                border: OutlineInputBorder(),
              ),
              // Sem keyboardType: o padrão já é o teclado de letras.
              validator: _validarDescricao,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _transferir,
              child: const Text('Transferir'),
            ),
          ],
        ),
      ),
    );
  }
}
