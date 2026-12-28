// Todo programa Dart começa na função main, como o "public static void main" do Java.
// Aqui ela fica solta no arquivo: em Dart, função não precisa morar dentro de classe.
void main() {
  // ---------- 1. VARIÁVEIS ----------
  // final = recebe valor uma vez só (igual ao final do Java e ao const do TypeScript).
  // O tipo é descoberto sozinho: 'Ana' é String, então nome é String.
  final nome = 'Ana';

  // var = pode mudar de valor depois, mas NÃO pode mudar de tipo.
  // Dinheiro em centavos e inteiro: 15000 = R$ 150,00. Evita erro de arredondamento.
  var saldo = 15000;
  saldo = saldo - 5000; // agora vale 10000

  // $variavel coloca o valor dentro do texto; com conta ou método, use ${...}.
  // O "\$" escreve um cifrão de verdade.
  print('$nome tem R\$ ${saldo / 100}'); // Ana tem R$ 100.0

  // ---------- 2. NULO ----------
  // String  = nunca é nulo. String? = pode ser nulo. O compilador cobra a diferença.
  String? apelido;

  // ?? = "se for nulo, use este outro". Igual ao ?? do TypeScript.
  print(apelido ?? 'sem apelido'); // sem apelido
}
