// 1.2.1: ikinci gerçek kullanıcı testinde bulunan hataların düzeltmeleri.
import 'dart:async';
import 'dart:io';

import 'package:calc/core/services/theme_service.dart';
import 'package:calc/features/calculator/services/expression_evaluator.dart';
import 'package:calc/features/calculator/services/history_service.dart';
import 'package:calc/features/calculator/views/calculator_view.dart';
import 'package:calc/features/calculator/views/history_view.dart';
import 'package:calc/features/feedback/services/feedback_service.dart';
import 'package:calc/features/feedback/views/feedback_dialog.dart';
import 'package:calc/features/support/services/support_state_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeFeedbackService implements FeedbackService {
  _FakeFeedbackService([this.error]);
  final Object? error;

  @override
  Future<bool> canSubmitFeedback() async => true;

  @override
  Future<void> submitFeedback({
    required String type,
    required String message,
    String? email,
  }) async {
    if (error != null) throw error!;
  }
}

const _validItem =
    '{"expression":"9*3","result":"27","timestamp":"2026-12-21T10:00:00.000"}';

Future<void> _pump(WidgetTester tester, ValueNotifier<String?> route) async {
  SharedPreferences.setMockInitialValues({
    'calculator_history': [_validItem],
  });
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<HistoryService>.value(
            value: HistoryService(prefs)),
        ChangeNotifierProvider<ThemeService>(
            create: (_) => ThemeService(prefs)),
        Provider<SupportStateService>.value(value: SupportStateService(prefs)),
        Provider<FeedbackService>.value(value: _FakeFeedbackService()),
      ],
      child: MaterialApp(home: CalculatorView(route: route)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('ara adımlar yuvarlanmaz', () {
    const cases = {
      '1/3*3': '1',
      '2/3*3': '2',
      '1/7*7': '1',
      '5/9*9': '5',
      '100/7*7': '100',
      '1/3+1/3+1/3': '1',
      '0.00001*0.000001*1000000': '0.00001',
      '999999999999990+1-999999999999990': '1',
      '0.1+0.2': '0.3',
      '0.1+0.2-0.3': '0',
      '9.99*3': '29.97',
      '200*7%': '14',
      '200+5%': '210',
    };
    cases.forEach((expression, expected) {
      test('$expression = $expected', () {
        final value = ExpressionEvaluator.evaluate(expression);
        final text = ExpressionEvaluator.resultToString(value);
        expect(double.parse(text), double.parse(expected));
      });
    });

    test('kayan nokta artığına bölmek yine hatadır', () {
      expect(() => ExpressionEvaluator.evaluate('1/(0.1+0.2-0.3)'),
          throwsFormatException);
    });
  });

  group('uygulama kısayolları', () {
    testWidgets('geçmiş açılır, seçilen işlem ekrana gelir', (tester) async {
      final route = ValueNotifier<String?>('calc://history');
      await _pump(tester, route);
      expect(find.byType(HistoryView), findsOneWidget);
      await tester.tap(find.text('9×3'));
      await tester.pumpAndSettle();
      expect(find.byType(HistoryView), findsNothing);
      expect(
          tester.widget<Text>(find.byKey(const Key('display'))).data, '9×3');
    });

    testWidgets('uygulama açıkken gelen kısayol da çalışır, üst üste binmez',
        (tester) async {
      final route = ValueNotifier<String?>(null);
      await _pump(tester, route);
      for (final next in ['calc://history', 'calc://feedback']) {
        route.value = next;
        await tester.pumpAndSettle();
      }
      expect(find.byType(FeedbackDialog), findsOneWidget);
      expect(find.byType(HistoryView, skipOffstage: false), findsNothing);
    });

    testWidgets('tanınmayan adres yok sayılır', (tester) async {
      final route = ValueNotifier<String?>('calc://evil?x=1');
      await _pump(tester, route);
      expect(find.byType(HistoryView), findsNothing);
      expect(find.byType(FeedbackDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('internet yokken geri bildirim', () {
    test('yazma bitmezse sırada sayılır', () {
      expect(
        FeedbackService.sentOrQueued(Completer<void>().future,
            timeout: const Duration(milliseconds: 10)),
        throwsA(isA<FeedbackQueuedException>()),
      );
    });

    testWidgets('form kapanır ve sonra gönderileceği söylenir',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => FeedbackDialog(
                  feedbackService:
                      _FakeFeedbackService(const FeedbackQueuedException()),
                ),
              ),
              child: const Text('aç'),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('aç'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'deneme');
      await tester.tap(find.text('feedback.submit'));
      await tester.pumpAndSettle();
      expect(find.byType(FeedbackDialog), findsNothing);
      expect(find.text('feedback.queued'), findsOneWidget);
    });
  });

  test('bozuk geçmiş kaydı açılışı çökertmez', () async {
    SharedPreferences.setMockInitialValues({
      'calculator_history': ['{bozuk', '{"expression":1}', _validItem],
    });
    final history = HistoryService(await SharedPreferences.getInstance());
    expect(history.getHistory().single.expression, '9*3');
  });

  group('Android ayarları', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

    test('web sayfaları uygulamayı calc:// ile açamaz', () {
      expect(manifest, isNot(contains('android.intent.category.BROWSABLE')));
    });

    test('kısayollar açılış ekranına bağlı', () {
      final activity = manifest.substring(
          manifest.indexOf('<activity'), manifest.indexOf('</activity>'));
      expect(activity, contains('android.app.shortcuts'));
    });

    test('Flutter kısayol adresini ikinci kez işlemez', () {
      expect(
          manifest,
          matches(RegExp(
              r'flutter_deeplinking_enabled"\s+android:value="false"')));
    });

    test('bulut yedeği yalnızca uçtan uca şifreliyse alınır', () {
      expect(manifest, contains('@xml/data_extraction_rules'));
      expect(manifest, contains('@xml/backup_rules'));
      final rules = File(
              'android/app/src/main/res/xml/data_extraction_rules.xml')
          .readAsStringSync();
      expect(rules, contains('disableIfNoEncryptionCapabilities="true"'));
    });
  });
}
