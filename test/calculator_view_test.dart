import 'package:calc/features/calculator/services/history_service.dart';
import 'package:calc/features/calculator/views/calculator_view.dart';
import 'package:calc/features/support/services/support_state_service.dart';
import 'package:calc/core/services/theme_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pump(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<HistoryService>.value(
          value: HistoryService(prefs),
        ),
        ChangeNotifierProvider<ThemeService>(create: (_) => ThemeService(prefs)),
        Provider<SupportStateService>.value(value: SupportStateService(prefs)),
      ],
      child: const MaterialApp(home: CalculatorView()),
    ),
  );
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pump();
}

Future<void> _type(WidgetTester tester, String keys) async {
  for (final k in keys.split('')) {
    await _tap(tester, k);
  }
}

void main() {
  testWidgets('tuşlar × ÷ % olarak görünür, * ve / görünmez',
      (tester) async {
    await _pump(tester);
    expect(find.text('×'), findsOneWidget);
    expect(find.text('÷'), findsOneWidget);
    expect(find.text('%'), findsOneWidget);
    expect(find.text('*'), findsNothing);
    expect(find.text('/'), findsNothing);
  });

  testWidgets('6.13 + 8.54 = 14.67', (tester) async {
    await _pump(tester);
    await _type(tester, '6.13+8.54=');
    expect(find.text('14.67'), findsOneWidget);
  });

  testWidgets('129.6 + 51.8 = 181.4', (tester) async {
    await _pump(tester);
    await _type(tester, '129.6+51.8=');
    expect(find.text('181.4'), findsOneWidget);
  });

  testWidgets('6 × 1.2 = 7.2', (tester) async {
    await _pump(tester);
    await _type(tester, '6');
    await _tap(tester, '×');
    await _type(tester, '1.2=');
    expect(find.text('7.2'), findsOneWidget);
  });

  testWidgets('48 ÷ 6 = 8', (tester) async {
    await _pump(tester);
    await _type(tester, '48');
    await _tap(tester, '÷');
    await _type(tester, '6=');
    expect(find.text('8'), findsWidgets);
  });

  testWidgets('50% = 0.5', (tester) async {
    await _pump(tester);
    await _type(tester, '50');
    await _tap(tester, '%');
    await _tap(tester, '=');
    expect(find.text('0.5'), findsOneWidget);
  });

  testWidgets('200 × 10% = 20', (tester) async {
    await _pump(tester);
    await _type(tester, '200');
    await _tap(tester, '×');
    await _type(tester, '10');
    await _tap(tester, '%');
    await _tap(tester, '=');
    expect(find.text('20'), findsWidgets);
  });

  testWidgets('% boş ifadeye eklenmez', (tester) async {
    await _pump(tester);
    await _tap(tester, '%');
    expect(find.text('0'), findsWidgets);
    expect(find.text('%'), findsOneWidget);
  });

  group('girilen sayı ekranda olduğu gibi çizilir', () {
    testWidgets('"5." sonundaki nokta görünür', (tester) async {
      await _pump(tester);
      await _type(tester, '5.');
      expect(find.text('5.'), findsOneWidget);
    });

    testWidgets('"5.0" sondaki sıfır görünür', (tester) async {
      await _pump(tester);
      await _type(tester, '5.0');
      expect(find.text('5.0'), findsOneWidget);
    });

    testWidgets('"0.05" doğru çizilir', (tester) async {
      await _pump(tester);
      await _type(tester, '0.05');
      expect(find.text('0.05'), findsOneWidget);
    });

    testWidgets('"1234.50" binlik ayraç ve sıfır korunur', (tester) async {
      await _pump(tester);
      await _type(tester, '1234.50');
      expect(find.text('1,234.50'), findsOneWidget);
    });

    testWidgets('aynı sayıda ikinci nokta yok sayılır', (tester) async {
      await _pump(tester);
      await _type(tester, '1.2.3');
      expect(find.text('1.23'), findsOneWidget);
    });

    testWidgets('"." ile başlayınca 0. olur', (tester) async {
      await _pump(tester);
      await _type(tester, '.5');
      expect(find.text('0.5'), findsOneWidget);
    });

    testWidgets('baştaki sıfırlar yığılmaz', (tester) async {
      await _pump(tester);
      await _type(tester, '007');
      expect(find.text('7'), findsWidgets);
      expect(find.text('007'), findsNothing);
    });

    testWidgets('19 haneli sayı bozulmadan çizilir', (tester) async {
      await _pump(tester);
      await _type(tester, '1234567890123456789');
      expect(find.text('1,234,567,890,123,456,789'), findsOneWidget);
    });
  });

  group('ekrana sığdırma', () {
    // Telefon genişliği: 360 dp, ekran alanı 312 dp (24 dp kenar boşluğu).
    Future<void> pumpPhone(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await _pump(tester);
    }

    Text display(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('display')));

    testWidgets('kısa sayı tam boyda çizilir', (tester) async {
      await pumpPhone(tester);
      await _type(tester, '123');
      expect(display(tester).style!.fontSize, 48);
    });

    testWidgets('sığmayan sayı küçülür ve ekrana sığar', (tester) async {
      await pumpPhone(tester);
      await _type(tester, '1234567');
      expect(display(tester).style!.fontSize, lessThan(48));
      expect(tester.getSize(find.byKey(const Key('display'))).width,
          lessThanOrEqualTo(312));
    });

    testWidgets('uzun ondalık sonuç küçülür, en küçük boyun altına inmez',
        (tester) async {
      await pumpPhone(tester);
      await _type(tester, '500');
      await _tap(tester, '÷');
      await _type(tester, '3=');
      expect(display(tester).data, '166.6666666667');
      expect(display(tester).style!.fontSize, inInclusiveRange(28, 47));
    });
  });

  group('canlı sonuç', () {
    String main(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('display'))).data!;
    String secondary(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('display_secondary'))).data!;

    testWidgets('yazarken altta sonuç görünür', (tester) async {
      await _pump(tester);
      await _type(tester, '12');
      expect(secondary(tester), '');
      await _type(tester, '+3');
      expect(main(tester), '12+3');
      expect(secondary(tester), '15');
      await _tap(tester, '×');
      expect(main(tester), '12+3×');
      expect(secondary(tester), '15');
      await _type(tester, '2');
      expect(secondary(tester), '18');
    });

    testWidgets('= sonrası işlem üstte, sonuç büyük satırda', (tester) async {
      await _pump(tester);
      await _type(tester, '12+3=');
      expect(main(tester), '15');
      expect(secondary(tester), '12+3');
      await _type(tester, '+1');
      expect(main(tester), '15+1');
      expect(secondary(tester), '16');
    });

    testWidgets('= sonrası rakam yeni hesap başlatır', (tester) async {
      await _pump(tester);
      await _type(tester, '12+3=7');
      expect(main(tester), '7');
      expect(secondary(tester), '');
    });

    testWidgets('kapanmamış parantez hesaplanır', (tester) async {
      await _pump(tester);
      await _type(tester, '2');
      await _tap(tester, '×');
      await _type(tester, '(3+4');
      expect(secondary(tester), '14');
      await _tap(tester, '=');
      expect(main(tester), '14');
      expect(secondary(tester), '2×(3+4)');
    });
  });

  group('yüzde ve hata durumları', () {
    String main(WidgetTester tester) =>
        tester.widget<Text>(find.byKey(const Key('display'))).data!;

    testWidgets('200 + 5% = 210, 200 - 5% = 190', (tester) async {
      await _pump(tester);
      await _type(tester, '200+5');
      await _tap(tester, '%');
      await _tap(tester, '=');
      expect(main(tester), '210');
      await _tap(tester, 'C');
      await _type(tester, '200-5');
      await _tap(tester, '%');
      await _tap(tester, '=');
      expect(main(tester), '190');
    });

    testWidgets('sonda kalan işaret hata vermez', (tester) async {
      await _pump(tester);
      await _type(tester, '5+3+=');
      expect(main(tester), '8');
    });

    testWidgets('art arda işaret: sonuncusu geçerli', (tester) async {
      await _pump(tester);
      await _type(tester, '5+');
      await _tap(tester, '×');
      expect(main(tester), '5×');
      await _type(tester, '-3=');
      expect(main(tester), '-15');
    });

    testWidgets('başta × ve ÷ yazılmaz, - yazılır', (tester) async {
      await _pump(tester);
      await _tap(tester, '×');
      expect(main(tester), '0');
      await _type(tester, '-140');
      await _tap(tester, '×');
      await _type(tester, '-5=');
      expect(main(tester), '700');
    });

    testWidgets('sıfıra bölme Error gösterir, sonra yeni hesap yapılır',
        (tester) async {
      await _pump(tester);
      await _type(tester, '5');
      await _tap(tester, '÷');
      await _type(tester, '0=');
      expect(main(tester), 'calculator.error');
      await _type(tester, '2+2=');
      expect(main(tester), '4');
    });
  });

  group('bölgeye göre ayraç', () {
    testWidgets('tr_TR: ondalık virgül, binlik nokta', (tester) async {
      tester.platformDispatcher.localeTestValue = const Locale('tr', 'TR');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      await _pump(tester);
      expect(find.text(','), findsOneWidget);
      await _type(tester, '1234');
      await _tap(tester, ',');
      await _type(tester, '5');
      expect(find.text('1.234,5'), findsOneWidget);
      await _tap(tester, '×');
      await _type(tester, '2=');
      expect(find.text('2.469'), findsOneWidget);
      expect(find.text('1.234,5×2'), findsOneWidget);
    });
  });
}
