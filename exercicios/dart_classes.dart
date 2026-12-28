// Um lançamento do extrato. É como um DTO do Java, sem getter nem setter.
class LancamentoDTO {
  final String descricao;
  final int centavos; // positivo = entrou; negativo = saiu

  // As chaves { } fazem os parâmetros terem NOME na chamada.
  // required = obrigatório. this.descricao = já guarda no atributo.
  // É assim que todo widget do Flutter recebe dados, por isso importa tanto.
  const LancamentoDTO({required this.descricao, required this.centavos});

  // get = método que se usa como atributo: lancamento.entrou, sem parênteses.
  // A seta => é o atalho para "return" quando só há uma expressão.
  bool get entrou => centavos > 0;
}

// Future = "o valor chega depois", como a Promise do TypeScript.
// Aqui fingimos uma API que demora 1 segundo. Na etapa 4 será a carteira de verdade.
Future<List<LancamentoDTO>> buscarExtrato() async {
  await Future.delayed(const Duration(seconds: 1));
  return const [
    LancamentoDTO(descricao: 'Depósito', centavos: 20000),
    LancamentoDTO(descricao: 'Mercado', centavos: -5000),
    LancamentoDTO(descricao: 'Cinema', centavos: -3000),
  ];
}

// Soma os centavos de todos os lançamentos e devolve o total.
// "int" antes do nome = o tipo que a função devolve, igual ao Java.
// Exemplo: [20000, -5000] devolve 15000, ou seja, R$ 150,00.
int somar(List<LancamentoDTO> lancamentos) {
  // var e não final, porque o total muda a cada volta do for.
  var total = 0;

  for (final lancamento in lancamentos) {
    // += é o atalho de: total = total + lancamento.centavos
    // As saídas já são negativas, então somar uma saída diminui o total.
    total += lancamento.centavos;
  }

  return total; // com a lista vazia, devolve 0
}

// async permite usar await, que espera o Future chegar sem travar o app.
Future<void> main() async {
  print('Buscando...');
  final extrato = await buscarExtrato();

  for (final lancamento in extrato) {
    print('${lancamento.descricao}: ${lancamento.centavos}');
  }

  // where = o filter do Java Stream e do TypeScript. toList() fecha a lista.
  final entradas = extrato.where((lancamento) => lancamento.entrou).toList();
  print('Entradas: ${entradas.length}'); // Entradas: 1

  print('Total: ${somar(extrato)}'); // Total: 12000
}
