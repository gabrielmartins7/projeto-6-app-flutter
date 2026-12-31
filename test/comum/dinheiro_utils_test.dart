import 'package:carteira_app/comum/dinheiro_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // group junta testes do mesmo assunto. É o describe do Jasmine.
  group('lerCentavos', () {
    // Uma tabela de exemplos: o que foi digitado -> o que deve sair.
    // É o @ParameterizedTest do JUnit, feito com um for.
    const exemplos = {
      '10': 1000,
      '10,5': 1050, // ,5 são 50 centavos, e não 5
      '10,05': 1005,
      '10.50': 1050, // teclado em inglês
      ' 7 ': 700,
      '0,01': 1,
      '': null,
      'abc': null,
      '-5': null,
      '1,234': null, // três casas: seria 1,23 ou 1.234?
      '1.000,00': null,
    };

    for (final MapEntry(key: texto, value: centavos) in exemplos.entries) {
      test('"$texto" vira $centavos', () {
        expect(lerCentavos(texto), centavos);
      });
    }
  });

  test('formatarCentavos escreve no padrão brasileiro', () {
    // O intl separa o "R$" do número com um espaço especial, que não quebra a
    // linha (\u00A0). Trocamos pelo comum só para comparar.
    String escrever(int centavos) =>
        formatarCentavos(centavos).replaceAll('\u00A0', ' ');

    expect(escrever(123456), r'R$ 1.234,56');
    expect(escrever(-5000), r'-R$ 50,00');
    expect(escrever(0), r'R$ 0,00');
  });
}
