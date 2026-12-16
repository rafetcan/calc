import 'package:calc/core/di/locator.dart';
import 'package:calc/core/services/key_vibration_service.dart';
import 'package:calc/core/services/theme_service.dart';
import 'package:calc/features/calculator/services/expression_evaluator.dart';
import 'package:calc/features/calculator/services/history_service.dart';
import 'package:calc/features/calculator/services/number_display.dart';
import 'package:calc/features/calculator/views/calculator_view.dart';
import 'package:calc/features/support/services/support_state_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

double eval(String e) => ExpressionEvaluator.evaluate(e);

Future<SharedPreferences> _pump(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<HistoryService>.value(
            value: HistoryService(prefs)),
        ChangeNotifierProvider<ThemeService>(
            create: (_) => ThemeService(prefs)),
        Provider<SupportStateService>.value(value: SupportStateService(prefs)),
      ],
      child: const MaterialApp(home: CalculatorView()),
    ),
  );
  return prefs;
}

/// Boşlukla ayrılmış tuşlara basar.
Future<void> _press(WidgetTester tester, String keys) async {
  for (final key in keys.split(' ')) {
    await tester.tap(find.text(key).last);
    await tester.pump();
  }
}

String _main(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('display'))).data!;

String _secondary(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('display_secondary'))).data!;

void main() {
  _copyAndHistory();
  group('hesap', () {
    test('karekök', () {
      expect(eval('√9'), 3);
      expect(eval('√(9+16)'), 5);
      expect(eval('2√9'), 6);
      expect(eval('√√16'), 2);
      expect(eval('√2²'), 2);
      expect(() => eval('√(-4)'), throwsFormatException);
    });

    test('kare, üs ve ters', () {
      expect(eval('5²'), 25);
      expect(eval('2^10'), 1024);
      expect(eval('2^3^2'), 512);
      expect(eval('2^-1'), 0.5);
      expect(eval('4^0.5'), 2);
      expect(eval('4⁻¹'), 0.25);
      expect(eval('3*3⁻¹'), 1);
      expect(() => eval('0⁻¹'), throwsFormatException);
      expect(() => eval('10^999'), throwsFormatException);
    });

    test('üs eksiden ve çarpmadan önce gelir', () {
      expect(eval('-3²'), -9);
      expect(eval('(-3)²'), 9);
      expect(eval('2*3²'), 18);
      expect(eval('200+5²%'), 250);
    });

    test('π', () {
      expect(eval('π'), 3.1415926536);
      expect(eval('2π'), 6.2831853072);
      expect(eval('π*5²'), 78.5398163397);
    });

    test('yarım ifade tamamlanır', () {
      expect(ExpressionEvaluator.complete('5*√'), '5');
      expect(ExpressionEvaluator.complete('2^'), '2');
      expect(ExpressionEvaluator.complete('√(9'), '√(9)');
    });

    test('üslü sonuçta ondalık ayracı bölgeye uyar', () {
      expect(NumberDisplay.forLocale('tr_TR').number('1.5e+30'), '1,5e+30');
      expect(NumberDisplay.forLocale('en_US').number('1.5e+30'), '1.5e+30');
    });
  });

  group('tuşlar', () {
    testWidgets('√ ve canlı sonuç', (tester) async {
      await _pump(tester);
      await _press(tester, '√ 8 1');
      expect(_main(tester), '√81');
      expect(_secondary(tester), '9');
    });

    testWidgets('x², xʸ, 1/x, π', (tester) async {
      await _pump(tester);
      await _press(tester, '1 2 x² =');
      expect(_main(tester), '144');
      await _press(tester, 'C 2 xʸ 1 0 =');
      expect(_main(tester), '1,024');
      await _press(tester, 'C 8 1/x =');
      expect(_main(tester), '0.125');
      await _press(tester, 'C 2 π =');
      expect(_main(tester), '6.2831853072');
    });

    testWidgets('negatif sonucun karesi pozitiftir', (tester) async {
      await _pump(tester);
      await _press(tester, '2 - 5 = x² =');
      expect(_main(tester), '9');
    });

    testWidgets('sonuçtan sonra √ yeni hesap başlatır', (tester) async {
      await _pump(tester);
      await _press(tester, '2 + 3 = √ 9 =');
      expect(_main(tester), '3');
    });

    testWidgets('değersiz yere x², 1/x, xʸ yazılmaz', (tester) async {
      await _pump(tester);
      await _press(tester, 'x² 1/x xʸ');
      expect(_main(tester), '0');
      await _press(tester, '5 + x²');
      expect(_main(tester), '5+');
    });

    testWidgets('işaret değiştirme ve silme', (tester) async {
      await _pump(tester);
      await _press(tester, '5 xʸ +');
      expect(_main(tester), '5+');
      await _press(tester, 'C 5 1/x ⌫');
      expect(_main(tester), '5');
    });

    testWidgets('küçük ekranda taşma yok', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester);
      await _press(tester, '2 π =');
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('titreşim kapalı başlar, menüden açılır', (tester) async {
    var count = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') count++;
      return null;
    });
    addTearDown(getIt.reset);
    final prefs = await _pump(tester);
    getIt.registerSingleton(KeyVibrationService(prefs));

    await _press(tester, '5');
    expect(count, 0);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.vibration));
    await tester.pumpAndSettle();
    count = 0;
    await _press(tester, '5 +');
    expect(count, 2);
    expect(KeyVibrationService(prefs).enabled, isTrue);
  });
}

void _copyAndHistory() {
  group('kopyalama ve geçmiş', () {
    String? clip;
    setUp(() {
      clip = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          clip = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
    });

    testWidgets('ekrana uzun basınca sonuç ayraçsız kopyalanır',
        (tester) async {
      await _pump(tester);
      await _press(tester, '1 2 3 4 . 5 + 1 =');
      expect(_main(tester), '1,235.5');
      await tester.longPress(find.byKey(const Key('display')));
      await tester.pump();
      expect(clip, '1235.5');
      expect(find.text('common.copied'), findsOneWidget);
    });

    testWidgets('yazarken canlı sonuç kopyalanır', (tester) async {
      await _pump(tester);
      await _press(tester, '2 + 3');
      await tester.longPress(find.byKey(const Key('display')));
      expect(clip, '5');
    });

    testWidgets('geçmiş: uzun basınca kopyalar, onayla tümü silinir',
        (tester) async {
      await _pump(tester);
      await _press(tester, '2 + 3 = C 4 x² =');
      await tester.tap(find.byIcon(Icons.history));
      await tester.pumpAndSettle();
      await tester.longPress(find.text('4²'));
      await tester.pump();
      expect(clip, '16');

      await tester.tap(find.byIcon(Icons.delete_sweep_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('common.cancel'));
      await tester.pumpAndSettle();
      expect(find.text('4²'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_sweep_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(find.text('history.empty'), findsOneWidget);
      expect(find.byIcon(Icons.delete_sweep_outlined), findsNothing);
    });
  });
}
