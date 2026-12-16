import 'package:calc/features/calculator/services/expression_evaluator.dart';
import 'package:calc/features/calculator/services/number_display.dart';
import 'package:flutter_test/flutter_test.dart';

double eval(String e) => ExpressionEvaluator.evaluate(e);

void main() {
  group('dört işlem', () {
    test('öncelik ve parantez', () {
      expect(eval('2+3*4'), 14);
      expect(eval('(2+3)*4'), 20);
      expect(eval('10-4-3'), 3);
      expect(eval('48/6'), 8);
      expect(eval('2*(3+(4-1))'), 12);
    });

    test('kayan nokta artığı kalmaz', () {
      expect(eval('6.13+8.54'), 14.67);
      expect(eval('129.6+51.8'), 181.4);
      expect(eval('6*1.2'), 7.2);
      expect(eval('0.1+0.2'), 0.3);
      expect(eval('5200/3'), 1733.3333333333);
    });

    test('negatif sayılar', () {
      expect(eval('-140*-5'), 700);
      expect(eval('-140+-5'), -145);
      expect(eval('5--3'), 8);
      expect(eval('(-140)*(-5)'), 700);
      expect(eval('-(2+3)'), -5);
    });

    test('örtük çarpma', () {
      expect(eval('2(3)'), 6);
      expect(eval('(2)3'), 6);
      expect(eval('(2)(3)'), 6);
    });

    test('"5." ve ".5" sayı sayılır', () {
      expect(eval('5.+1'), 6);
      expect(eval('.5+1'), 1.5);
    });

    test('önceki sonuçtan gelen bilimsel gösterim', () {
      expect(eval('1e+30*2'), 2e30);
      expect(eval('1.5e-7+0'), 1.5e-7);
    });
  });

  group('yüzde', () {
    test('tek başına ve çarpmada 100\'e böler', () {
      expect(eval('50%'), 0.5);
      expect(eval('200*10%'), 20);
      expect(eval('200/10%'), 2000);
      expect(eval('10%*200'), 20);
    });

    test('toplama ve çıkarmada soldaki sayının yüzdesidir', () {
      expect(eval('200+5%'), 210);
      expect(eval('200-5%'), 190);
      expect(eval('100+10%+10%'), 121);
      expect(eval('1500-18%'), 1230);
    });

    test('yüzdeli terim çarpım içindeyse 100\'e böler', () {
      expect(eval('200+5%*2'), 200.1);
      expect(eval('5%+10'), 10.05);
    });
  });

  group('hatalar', () {
    test('sıfıra bölme ve bozuk ifade hata verir', () {
      for (final e in ['1/0', '0/0', '5+', '()', '(2+3', '2+*3', '*5']) {
        expect(() => eval(e), throwsFormatException, reason: e);
      }
    });
  });

  group('complete', () {
    test('yarım ifadeyi tamamlar', () {
      expect(ExpressionEvaluator.complete('5+'), '5');
      expect(ExpressionEvaluator.complete('5*-'), '5');
      expect(ExpressionEvaluator.complete('2*(3+4'), '2*(3+4)');
      expect(ExpressionEvaluator.complete('2*('), '2');
      expect(ExpressionEvaluator.complete('((1+2)*3'), '((1+2)*3)');
      expect(ExpressionEvaluator.complete('-'), '');
      expect(ExpressionEvaluator.complete('5.'), '5');
    });
  });

  group('resultToString', () {
    test('tam ve ondalık sonuç', () {
      expect(ExpressionEvaluator.resultToString(8), '8');
      expect(ExpressionEvaluator.resultToString(-145), '-145');
      expect(ExpressionEvaluator.resultToString(14.67), '14.67');
      expect(ExpressionEvaluator.resultToString(eval('500/3')),
          '166.6666666667');
    });
  });

  group('NumberDisplay', () {
    test('bölgeye göre ayraç', () {
      expect(NumberDisplay.forLocale('tr_TR').number('1234.5'), '1.234,5');
      expect(NumberDisplay.forLocale('es_ES').number('1234.5'), '1.234,5');
      expect(NumberDisplay.forLocale('es-MX').number('1234.5'), '1,234.5');
      expect(NumberDisplay.forLocale('en_US').number('1234.5'), '1,234.5');
      expect(NumberDisplay.forLocale('hi_IN').number('1234.5'), '1,234.5');
      expect(NumberDisplay.forLocale('zh_CN').number('1234.5'), '1,234.5');
    });

    test('bilinmeyen bölge varsayılana düşer', () {
      expect(NumberDisplay.forLocale('xx_YY').number('1234.5'), '1,234.5');
    });

    test('yazılan sayı bozulmaz', () {
      const d = NumberDisplay(decimal: ',', group: '.');
      expect(d.number('5.'), '5,');
      expect(d.number('5.0'), '5,0');
      expect(d.number('0.05'), '0,05');
      expect(d.number('-1234567'), '-1.234.567');
      expect(d.number('1234567890123456789'), '1.234.567.890.123.456.789');
      expect(d.number('1e+30'), '1e+30');
    });

    test('ifade: işaretler ve sayılar', () {
      const d = NumberDisplay(decimal: ',', group: '.');
      expect(d.expression('1234.5*2/(3-1)'), '1.234,5×2÷(3-1)');
      expect(d.expression('200+5%'), '200+5%');
      expect(d.expression(''), '0');
      expect(d.symbol('.'), ',');
    });
  });
}
