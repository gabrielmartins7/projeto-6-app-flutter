// O pacote intl sabe escrever dinheiro e data no formato de cada país.
import 'package:intl/intl.dart';

// O "_" deixa o formatador privado deste arquivo. Criado uma vez e reaproveitado.
final _formatoReal = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

// Centavos -> texto. Exemplos: 123456 vira "R$ 1.234,56"; -5000 vira "-R$ 50,00".
String formatarCentavos(int centavos) => _formatoReal.format(centavos / 100);

// Texto digitado -> centavos. Exemplos: "10" vira 1000; "10,5" vira 1050.
// Devolve int? porque pode dar errado: "abc" vira null, e quem chamou decide o que fazer.
int? lerCentavos(String texto) {
  // trim tira os espaços das pontas. O ponto vira vírgula porque, com o celular em
  // inglês, o teclado de números só oferece o ponto: "10.50" também deve valer.
  final limpo = texto.trim().replaceAll('.', ',');

  // r'...' = texto cru, em que \ e $ não têm significado especial. Bom para regex.
  // Aceita: 1 a 9 números e, se quiser, uma vírgula com 1 ou 2 números.
  final formatoValido = RegExp(r'^\d{1,9}(,\d{1,2})?$');
  if (!formatoValido.hasMatch(limpo)) {
    return null;
  }

  final partes = limpo.split(','); // "10,5" vira ['10', '5']
  final reais = int.parse(partes[0]);

  // padRight completa com zero à direita: '5' vira '50', porque ,5 são 50 centavos.
  final centavos = partes.length == 2
      ? int.parse(partes[1].padRight(2, '0'))
      : 0;

  return reais * 100 + centavos;
}
