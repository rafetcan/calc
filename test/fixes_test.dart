// 1.2.0 kullanıcı testinde bulunan hataların düzeltmeleri.
import 'dart:convert';
import 'dart:io';

import 'package:calc/core/localization/app_locales.dart';
import 'package:calc/core/services/theme_service.dart';
import 'package:calc/features/calculator/models/calculation_history.dart';
import 'package:calc/features/calculator/services/expression_evaluator.dart';
import 'package:calc/features/calculator/services/history_service.dart';
import 'package:calc/features/calculator/views/calculator_view.dart';
import 'package:calc/features/feedback/services/feedback_service.dart';
import 'package:calc/features/feedback/views/feedback_dialog.dart';
import 'package:calc/features/support/services/support_state_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpCalculator(WidgetTester tester) async {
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
}

class _ThrowingFeedbackService implements FeedbackService {
  _ThrowingFeedbackService(this.error);
  final Object error;

  @override
  Future<bool> canSubmitFeedback() async => true;

  @override
  Future<void> submitFeedback({
    required String type,
    required String message,
    String? email,
  }) async =>
      throw error;
}

void main() {
  group('çok büyük sonuç', () {
    test('10^15 üstü uydurma basamak yerine bilimsel gösterim', () {
      final r = ExpressionEvaluator.evaluate('1234567890*9999999999');
      expect(ExpressionEvaluator.resultToString(r), '1.2345678899e+19');
    });

    test('10^15 altı tam sayı olduğu gibi kalır', () {
      expect(ExpressionEvaluator.resultToString(999999999999999),
          '999999999999999');
    });

    test('bilimsel sonuç sonraki hesapta kullanılabilir', () {
      final r = ExpressionEvaluator.evaluate('1.2345678899e+19/1e+19');
      expect(r, closeTo(1.2345678899, 1e-9));
    });
  });

  test('aynı işlem art arda geçmişe ikinci kez yazılmaz', () async {
    SharedPreferences.setMockInitialValues({});
    final history = HistoryService(await SharedPreferences.getInstance());
    CalculationHistory item(String e, String r) =>
        CalculationHistory(expression: e, result: r, timestamp: DateTime.now());
    await history.addToHistory(item('9/3', '3'));
    await history.addToHistory(item('9/3', '3'));
    expect(history.getHistory(), hasLength(1));
    await history.addToHistory(item('2+2', '4'));
    await history.addToHistory(item('9/3', '3'));
    expect(history.getHistory(), hasLength(3));
  });

  group('geri bildirim hatası', () {
    Future<void> send(WidgetTester tester, Object error) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body:
              FeedbackDialog(feedbackService: _ThrowingFeedbackService(error)),
        ),
      ));
      await tester.enterText(find.byType(TextFormField), 'deneme');
      await tester.tap(find.text('feedback.submit'));
      await tester.pump();
    }

    testWidgets('bekleme sınırı çevrilmiş mesajla söylenir', (tester) async {
      await send(tester, const FeedbackRateLimitException());
      expect(find.text('feedback.error.wait'), findsOneWidget);
    });

    testWidgets('ham hata metni gösterilmez', (tester) async {
      await send(tester, Exception('PERMISSION_DENIED secret detail'));
      expect(find.text('feedback.error.send_failed'), findsOneWidget);
      expect(find.textContaining('PERMISSION_DENIED'), findsNothing);
    });
  });

  testWidgets('yatay ekranda tuşlar ve ekran taşmaz', (tester) async {
    tester.view.physicalSize = const Size(915, 412);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpCalculator(tester);
    await tester.tap(find.text('9').last);
    await tester.tap(find.text('×').last);
    await tester.tap(find.text('3').last);
    await tester.pump();
    expect(tester.takeException(), isNull);
    // Tuş yazısı küçülerek tuşa sığar (ekrandaki, ölçeklenmiş boyut).
    final key = tester.getRect(find
        .ancestor(of: find.text('7').last, matching: find.byType(InkWell))
        .first);
    final label = tester.getRect(find.text('7').last);
    expect(label.height, lessThanOrEqualTo(key.height));
    expect(key.contains(label.center), isTrue);
  });

  testWidgets('büyük sistem yazısında küçük satır kırpılmaz', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpCalculator(tester);
    await tester.tap(find.text('9').last);
    await tester.tap(find.text('×').last);
    await tester.tap(find.text('3').last);
    await tester.pump();
    final line = tester.getSize(find.byKey(const Key('display_secondary')));
    expect(line.height, lessThanOrEqualTo(36));
    expect(tester.takeException(), isNull);
  });

  test('yeni metinler 20 dilde de var', () {
    const keys = [
      'feedback.error.wait',
      'feedback.error.send_failed',
      'common.privacy',
      'common.delete',
      'common.locked',
      'common.ad_privacy',
    ];
    for (final lang in AppLocales.supported.map((l) => l.toLanguageTag())) {
      final json =
          jsonDecode(File('assets/translations/$lang.json').readAsStringSync())
              as Map;
      for (final key in keys) {
        Object? node = json;
        for (final part in key.split('.')) {
          node = (node as Map)[part];
        }
        expect(node, isA<String>(), reason: '$lang: $key');
        expect((node as String).isNotEmpty, isTrue, reason: '$lang: $key');
      }
    }
  });
}
