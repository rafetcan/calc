import 'dart:convert';
import 'dart:io';

import 'package:calc/core/localization/app_locales.dart';
import 'package:calc/core/di/locator.dart';
import 'package:calc/core/services/theme_service.dart';
import 'package:calc/features/calculator/services/history_service.dart';
import 'package:calc/features/calculator/views/calculator_view.dart';
import 'package:calc/features/poll/services/poll_service.dart';
import 'package:calc/features/poll/views/poll_card.dart';
import 'package:calc/features/support/services/support_state_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _json(String id) => '{"id":"$id","options":['
    '{"id":"vat","en":"VAT","tr":"KDV"},{"id":"copy","en":"Copy"}]}';

class _Env {
  _Env(this.prefs);

  final SharedPreferences prefs;
  DateTime now = DateTime(2027, 1, 1, 12);
  String config = _json('2027-01');
  final sent = <String>[];

  Future<PollService> open() async {
    final s = PollService(
      prefs,
      fetch: () async => Poll.fromJson(config),
      submit: (m) async => sent.add(m),
      now: () => now,
    );
    await s.recordUse();
    await s.load();
    return s;
  }

  /// Her gün bir kez açılmış gibi [days] gün ilerletir.
  Future<PollService> use(int days) async {
    late PollService s;
    for (var i = 0; i < days; i++) {
      now = now.add(const Duration(days: 1));
      s = await open();
    }
    return s;
  }
}

Future<_Env> _env() async {
  SharedPreferences.setMockInitialValues({});
  return _Env(await SharedPreferences.getInstance());
}

void main() {
  _planPoll();
  group('Poll.fromJson', () {
    test('geçerli soru ve dil seçimi', () {
      final poll = Poll.fromJson(_json('2027-01'))!;
      expect(poll.options.first.label('tr'), 'KDV');
      expect(poll.options.last.label('tr'), 'Copy');
    });

    test('boş ya da hatalı değerde soru yok', () {
      for (final bad in [
        '',
        'x',
        '[]',
        '{"id":"a b","options":[]}',
        '{"id":"a","options":[{"id":"x","en":"X"}]}',
        '{"id":"a","options":[{"id":"x","tr":"X"},{"id":"y","en":"Y"}]}',
      ]) {
        expect(Poll.fromJson(bad), isNull, reason: bad);
      }
    });
  });

  group('PollService', () {
    test('yeni kullanıcıya sorulmaz', () async {
      final env = await _env();
      var s = await env.open();
      s.onResult();
      expect(s.visiblePoll, isNull);
      s = await env.use(5);
      s.onResult();
      expect(s.visiblePoll, isNull, reason: '7 gün dolmadı');
    });

    test('8 gün geçse de yalnızca 2 gün açana sorulmaz', () async {
      final env = await _env();
      await env.open();
      env.now = env.now.add(const Duration(days: 8));
      final s = await env.open();
      s.onResult();
      expect(s.visiblePoll, isNull);
    });

    test('oy etiketli gönderilir, aynı soru tekrar sorulmaz', () async {
      final env = await _env();
      var s = await env.use(10);
      s.onResult();
      expect(s.visiblePoll, isNotNull);
      s.answer(optionId: 'vat');
      expect(env.sent, ['[anket 2027-01] vat']);
      expect(s.visiblePoll, isNull);
      s = await env.use(40);
      s.onResult();
      expect(s.visiblePoll, isNull);
    });

    test('yeni soru 30 gün dolmadan gelmez', () async {
      final env = await _env();
      var s = await env.use(10);
      s.onResult();
      s.answer(text: ' kur ');
      expect(env.sent, ['[anket 2027-01] other: kur']);
      env.config = _json('2027-02');
      s = await env.use(29);
      s.onResult();
      expect(s.visiblePoll, isNull);
      s = await env.use(1);
      s.onResult();
      expect(s.visiblePoll!.id, '2027-02');
    });

    test('iki kez yanıtsız kalınca bir daha sorulmaz', () async {
      final env = await _env();
      var s = await env.use(10);
      for (final id in ['a', 'b']) {
        env.config = _json(id);
        s = await env.use(31);
        s.onResult();
        expect(s.visiblePoll, isNotNull);
        s.dismiss();
      }
      env.config = _json('c');
      s = await env.use(31);
      s.onResult();
      expect(s.visiblePoll, isNull);
    });
  });

  testWidgets('kart "=" sonrası çıkar, tuşları kaydırmaz, oy gönderir',
      (tester) async {
    final env = await _env();
    final service = await env.use(10);
    getIt.registerSingleton<PollService>(service);
    addTearDown(getIt.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<HistoryService>.value(
            value: HistoryService(env.prefs)),
        ChangeNotifierProvider<ThemeService>(
            create: (_) => ThemeService(env.prefs)),
        Provider<SupportStateService>.value(
            value: SupportStateService(env.prefs)),
      ],
      child: const MaterialApp(home: CalculatorView()),
    ));
    final before = tester.getCenter(find.text('7'));
    for (final k in ['2', '+', '3']) {
      await tester.tap(find.text(k).last);
    }
    await tester.pumpAndSettle();
    expect(find.text('poll.question'), findsNothing);

    await tester.tap(find.text('='));
    await tester.pumpAndSettle();
    expect(find.text('poll.question'), findsOneWidget);
    expect(tester.getCenter(find.text('7')), before);

    await tester.tap(find.descendant(
        of: find.byType(PollCard), matching: find.text('poll.question')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('VAT'));
    await tester.pumpAndSettle();
    expect(env.sent, ['[anket 2027-01] vat']);
    expect(find.text('poll.question'), findsNothing);
    expect(find.text('poll.thanks'), findsOneWidget);
  });

  test('metinler 20 dilde var', () {
    for (final lang in AppLocales.supported.map((l) => l.toLanguageTag())) {
      final json = jsonDecode(
              File('assets/translations/$lang.json').readAsStringSync())
          as Map<String, dynamic>;
      for (final key in ['question', 'other', 'thanks']) {
        expect((json['poll'] as Map)[key], isNotEmpty, reason: '$lang $key');
      }
      expect((json['settings'] as Map)['vibration'], isNotEmpty);
    }
  });
}

void _planPoll() {
  test("PLAN.md'deki ilk soru uygulamada geçerli", () {
    final plan = File('PLAN.md').readAsStringSync();
    final json = RegExp(r'```json\s*(\{.*?\})\s*```', dotAll: true)
        .firstMatch(plan)!
        .group(1)!;
    final poll = Poll.fromJson(json)!;
    expect(poll.id, '2027-01');
    expect(poll.options.length, 4);
  });
}
