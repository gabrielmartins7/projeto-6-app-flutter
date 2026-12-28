import 'package:carteira_app/comum/dinheiro_utils.dart';
import 'package:flutter/material.dart';

// O cartão do topo. Só ele redesenha ao mostrar ou esconder; a lista fica quieta.
class SaldoCard extends StatefulWidget {
  final int saldo; // em centavos

  const SaldoCard({super.key, required this.saldo});

  @override
  State<SaldoCard> createState() => _SaldoCardState();
}

class _SaldoCardState extends State<SaldoCard> {
  bool _visivel = false;

  void _alternarSaldo() {
    setState(() {
      _visivel = !_visivel;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16), // espaço por FORA, como o margin do CSS
      child: Padding(
        padding: const EdgeInsets.all(16), // espaço por DENTRO, como o padding
        // Row = lado a lado. Aqui: textos à esquerda, botão do olho à direita.
        child: Row(
          children: [
            // Expanded = "ocupe todo o espaço que sobrar". Empurra o botão para a ponta.
            Expanded(
              child: Column(
                // start = alinha os textos à esquerda
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saldo disponível'),
                  Text(
                    // widget.saldo = o valor recebido em SaldoCard, lido pelo State.
                    _visivel ? formatarCentavos(widget.saldo) : 'R\$ •••••',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              // tooltip também é o que o leitor de tela fala. É o aria-label daqui.
              tooltip: _visivel ? 'Esconder saldo' : 'Mostrar saldo',
              icon: Icon(_visivel ? Icons.visibility_off : Icons.visibility),
              onPressed: _alternarSaldo,
            ),
          ],
        ),
      ),
    );
  }
}
