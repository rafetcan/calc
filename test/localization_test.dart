// 20 dil: dosyalar eksiksiz mi, doğru dil seçiliyor mu, ekranlar taşıyor mu.
import 'dart:convert';
import 'dart:io';

import 'package:calc/core/localization/app_locales.dart';
import 'package:calc/core/services/theme_service.dart';
import 'package:calc/core/theme/color_themes.dart';
import 'package:calc/features/calculator/services/history_service.dart';
import 'package:calc/features/calculator/services/number_display.dart';
import 'package:calc/features/calculator/views/calculator_view.dart';
import 'package:calc/features/feedback/services/feedback_service.dart';
import 'package:calc/features/feedback/views/feedback_dialog.dart';
import 'package:calc/features/poll/services/poll_service.dart';
import 'package:calc/features/support/services/support_state_service.dart';
import 'package:calc/features/themes/views/color_theme_dialogs.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

String tag(Locale l) => l.toLanguageTag();

Map<String, String> _flat(Locale locale) {
  final out = <String, String>{};
  void walk(String prefix, Map map) => map.forEach((k, v) {
        final key = prefix.isEmpty ? '$k' : '$prefix.$k';
        v is Map ? walk(key, v) : out[key] = v as String;
      });
  walk(
      '',
      jsonDecode(File('assets/translations/${tag(locale)}.json')
          .readAsStringSync()) as Map);
  return out;
}

/// Kodda gerçekten kullanılan anahtarlar.
Set<String> _usedKeys() {
  final keys = <String>{
    for (final t in ['bug', 'feature', 'other']) 'feedback.type.$t',
    for (final o in ColorThemes.all) o.nameKey,
  };
  final pattern = RegExp(r"'([a-z_]+(?:\.[a-z_]+)+)'\s*\.tr\(");
  for (final f in Directory('lib').listSync(recursive: true)) {
    // CalculatorViewModel hiçbir ekranda kullanılmıyor.
    if (f is! File || f.path.contains('calculator_viewmodel')) continue;
    keys.addAll(
        pattern.allMatches(f.readAsStringSync()).map((m) => m.group(1)!));
  }
  return keys;
}

class _NoFeedback implements FeedbackService {
  @override
  Future<bool> canSubmitFeedback() async => true;
  @override
  Future<void> submitFeedback(
      {required String type, required String message, String? email}) async {}
}

void main() {
  group('metinler', () {
    final used = _usedKeys();
    final english = _flat(AppLocales.english);
    final holes = RegExp(r'\{\w+\}');

    test('anahtar taraması çalışıyor', () => expect(used.length, greaterThan(50)));

    for (final locale in AppLocales.supported) {
      test('${tag(locale)} eksiksiz', () {
        final texts = _flat(locale);
        for (final key in used) {
          expect(texts[key]?.trim(), isNotEmpty, reason: key);
          expect(holes.allMatches(texts[key]!).map((m) => m[0]).toSet(),
              holes.allMatches(english[key]!).map((m) => m[0]).toSet(),
              reason: key);
        }
      });
    }

    test('Android listesi aynı 20 dil', () {
      final config = File('android/app/src/main/res/xml/locales_config.xml')
          .readAsStringSync();
      final names = RegExp('android:name="([^"]+)"')
          .allMatches(config)
          .map((m) => m[1]!)
          .toList();
      Locale parse(String name) {
        final p = name.split('-');
        return Locale(p[0], p.length > 1 ? p[1] : null);
      }

      expect(names.map((n) => AppLocales.resolve([parse(n)])).toSet(),
          AppLocales.supported.toSet());
    });
  });

  group('dil seçimi', () {
    Locale pick(String l, [String? script, String? country]) =>
        AppLocales.resolve([
          Locale.fromSubtags(
              languageCode: l, scriptCode: script, countryCode: country)
        ]);

    test('Çince: yazıya göre', () {
      expect(tag(pick('zh', 'Hant', 'TW')), 'zh-Hant');
      expect(tag(pick('zh', null, 'HK')), 'zh-Hant');
      expect(tag(pick('zh', 'Hans', 'CN')), 'zh');
      expect(tag(pick('zh')), 'zh');
      expect(tag(pick('zh', 'Hans', 'HK')), 'zh');
    });

    test('bölge türleri ve listedeki ikinci dil', () {
      expect(tag(pick('pt', null, 'PT')), 'pt');
      expect(tag(pick('es', null, 'MX')), 'es');
      expect(tag(pick('sv')), 'en');
      expect(
          tag(AppLocales.resolve(const [Locale('sv'), Locale('de')])), 'de');
      expect(tag(AppLocales.resolve(const [])), 'en');
    });
  });

  group('sayı biçimi', () {
    String show(String locale, String n) =>
        NumberDisplay.forLocale(locale).number(n);

    test('Hindistan ve Bangladeş gruplaması', () {
      expect(show('hi_IN', '1234567'), '12,34,567');
      expect(show('en_IN', '123456789.5'), '12,34,56,789.5');
      expect(show('bn_BD', '123'), '123');
      expect(show('hi_IN', '1000'), '1,000');
      expect(show('en_US', '1234567'), '1,234,567');
    });

    test('Mısır Arapçasında yabancı ayraç karışmaz', () {
      expect(show('ar_EG', '1234.5'), '1,234.5');
    });
  });

  test('anket: Geleneksel Çince yoksa Basitleştirilmiş', () {
    final poll = Poll.fromJson('{"id":"x","options":['
        '{"id":"a","en":"A","zh":"甲"},{"id":"b","en":"B"}]}')!;
    expect(poll.options.first.label('zh-Hant'), '甲');
    expect(poll.options.last.label('zh-Hant'), 'B');
  });

  group('ekranlar taşmaz', () {
    setUpAll(() {
      EasyLocalization.logger.enableBuildModes = [];
    });
    for (final locale in AppLocales.supported) {
      testWidgets(tag(locale), (tester) async {
        // Küçük telefon + büyük yazı.
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        SharedPreferences.setMockInitialValues({
          'calculator_history': [
            '{"expression":"9-3","result":"6","timestamp":"2026-12-22T10:05:00.000"}'
          ],
        });
        final prefs = await SharedPreferences.getInstance();
        final theme = ThemeService(prefs);
        final route = ValueNotifier<String?>(null);
        await tester.runAsync(() async {
          await tester.pumpWidget(EasyLocalization(
            supportedLocales: AppLocales.supported,
            startLocale: locale,
            saveLocale: false,
            path: 'assets/translations',
            child: MultiProvider(
              providers: [
                ChangeNotifierProvider<HistoryService>.value(
                    value: HistoryService(prefs)),
                ChangeNotifierProvider<ThemeService>.value(value: theme),
                Provider<SupportStateService>.value(
                    value: SupportStateService(prefs)),
                Provider<FeedbackService>.value(value: _NoFeedback()),
              ],
              child: Builder(
                builder: (context) => MaterialApp(
                  localizationsDelegates: context.localizationDelegates,
                  supportedLocales: context.supportedLocales,
                  locale: context.locale,
                  home: CalculatorView(route: route),
                ),
              ),
            ),
          ));
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pumpAndSettle();
        final texts = _flat(locale);
        expect(find.text(texts['app.title']!), findsOneWidget);
        // Tuş takımı aynalanmaz: 7, 9'un solunda.
        expect(tester.getCenter(find.text('7')).dx,
            lessThan(tester.getCenter(find.text('9')).dx));

        await tester.tap(find.byIcon(Icons.menu));
        await tester.pumpAndSettle();
        expect(find.text(texts['themes.title']!), findsOneWidget);
        await tester.tapAt(const Offset(5, 600));
        await tester.pumpAndSettle();

        route.value = 'calc://history';
        await tester.pumpAndSettle();
        expect(find.textContaining('9-3'), findsOneWidget);
        expect(find.textContaining('2026'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.delete_sweep_outlined));
        await tester.pumpAndSettle();
        expect(find.text(texts['history.clear_confirm']!), findsOneWidget);

        route.value = 'calc://feedback';
        await tester.pumpAndSettle();
        expect(find.byType(FeedbackDialog), findsOneWidget);

        final context = tester.element(find.byType(CalculatorView));
        Navigator.of(context).popUntil((r) => r.isFirst);
        showDialog<void>(
            context: context,
            builder: (_) =>
                ColorThemeOfferDialog(option: ColorThemes.all.last));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
