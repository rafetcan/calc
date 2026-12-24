import 'dart:convert';
import 'dart:io';

import 'package:calc/core/localization/app_locales.dart';
import 'package:calc/core/di/locator.dart';
import 'package:calc/core/services/theme_service.dart';
import 'package:calc/core/theme/app_theme.dart';
import 'package:calc/core/theme/color_themes.dart';
import 'package:calc/features/calculator/services/history_service.dart';
import 'package:calc/features/calculator/views/calculator_view.dart';
import 'package:calc/features/support/services/ad_service.dart';
import 'package:calc/features/support/services/support_state_service.dart';
import 'package:calc/features/themes/views/color_theme_dialogs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reklamın nasıl biteceğini test belirler.
class _FakeAdService implements AdService {
  _FakeAdService({this.earnsReward = true, this.loads = true});

  final bool earnsReward;
  final bool loads;
  int loadCount = 0;
  int showCount = 0;

  @override
  Future<bool> privacyOptionsRequired() async => false;

  @override
  Future<void> showPrivacyOptions() async {}

  @override
  bool get isReady => false;

  @override
  bool get isLoading => false;

  @override
  Future<bool> loadRewardedAd() async {
    loadCount++;
    return loads;
  }

  @override
  Future<bool> showRewardedAd({
    required void Function() onRewarded,
    required void Function(String) onError,
    void Function()? onDismissed,
  }) async {
    showCount++;
    if (earnsReward) onRewarded();
    onDismissed?.call();
    return true;
  }
}

Future<ThemeService> _themes([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  return ThemeService(await SharedPreferences.getInstance());
}

void main() {
  group('ThemeService', () {
    test('başlangıçta yalnızca yeşil açık', () async {
      final s = await _themes();
      expect(s.colorTheme, ColorThemes.green);
      expect(s.isUnlocked(ColorThemes.green), isTrue);
      expect(s.isUnlocked(ColorThemes.ocean), isFalse);
      expect(s.nextLockedColorTheme, ColorThemes.ocean);
    });

    test('kilitli tema seçilemez', () async {
      final s = await _themes();
      await s.selectColorTheme(ColorThemes.ocean);
      expect(s.colorTheme, ColorThemes.green);
    });

    test('ödül temayı açar, uygular ve kalıcıdır', () async {
      final s = await _themes();
      await s.unlockColorTheme(ColorThemes.ocean);
      expect(s.colorTheme, ColorThemes.ocean);
      expect(s.nextLockedColorTheme, ColorThemes.sunset);

      final reopened = ThemeService(await SharedPreferences.getInstance());
      expect(reopened.colorTheme, ColorThemes.ocean);
      expect(reopened.isUnlocked(ColorThemes.ocean), isTrue);
    });

    test('hepsi açılınca teklif kalmaz', () async {
      final s = await _themes();
      for (final option in ColorThemes.all) {
        await s.unlockColorTheme(option);
      }
      expect(s.nextLockedColorTheme, isNull);
    });

    test('elle yazılmış kilitli kayıt yeşile döner', () async {
      final s = await _themes({'color_theme': 'rose'});
      expect(s.colorTheme, ColorThemes.green);
    });
  });

  test('tema renkleri açık ve koyu temaya uygulanır', () {
    for (final option in ColorThemes.all) {
      expect(AppTheme.light(option).colorScheme.primary, option.primary);
      expect(AppTheme.dark(option).colorScheme.primary, option.primary);
    }
  });

  test('tema metinleri 20 dilde var, destek için reklam metni yok', () {
    for (final lang in AppLocales.supported.map((l) => l.toLanguageTag())) {
      final json = jsonDecode(
        File('assets/translations/$lang.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final themes = json['themes'] as Map<String, dynamic>;
      for (final key in [
        'title',
        'offer_title',
        'offer_body',
        'watch',
        'not_now',
        'unlocked',
        'not_completed',
        ...ColorThemes.all.map((o) => o.id),
      ]) {
        expect(themes[key], isNotEmpty, reason: '$lang: $key');
      }
      final support = json['support'] as Map<String, dynamic>;
      expect(support.containsKey('watch_ad'), isFalse, reason: lang);
      expect(support.containsKey('watch_ad_support'), isFalse, reason: lang);
    }
  });

  group('kalp', () {
    tearDown(() => getIt.reset());

    Future<ThemeService> pump(
      WidgetTester tester,
      _FakeAdService ads, {
      Map<String, Object> values = const {},
    }) async {
      final themes = await _themes(values);
      getIt.registerSingleton<AdService>(ads);
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<HistoryService>.value(
                value: HistoryService(prefs)),
            ChangeNotifierProvider<ThemeService>.value(value: themes),
            Provider<SupportStateService>.value(
                value: SupportStateService(prefs)),
          ],
          child: const MaterialApp(home: CalculatorView()),
        ),
      );
      return themes;
    }

    Future<void> tapHeart(WidgetTester tester) async {
      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pumpAndSettle();
    }

    testWidgets('kalp reklamı açmaz, önce teklif gösterir', (tester) async {
      final ads = _FakeAdService();
      await pump(tester, ads);
      await tapHeart(tester);
      expect(find.byType(ColorThemeOfferDialog), findsOneWidget);
      expect(ads.loadCount, 0);
      expect(ads.showCount, 0);
    });

    testWidgets('vazgeçilirse reklam istenmez, tema açılmaz', (tester) async {
      final ads = _FakeAdService();
      final themes = await pump(tester, ads);
      await tapHeart(tester);
      await tester.tap(find.byType(TextButton));
      await tester.pumpAndSettle();
      expect(ads.loadCount, 0);
      expect(ads.showCount, 0);
      expect(themes.isUnlocked(ColorThemes.ocean), isFalse);
    });

    testWidgets('reklam bitince tema açılır ve uygulanır', (tester) async {
      final ads = _FakeAdService();
      final themes = await pump(tester, ads);
      await tapHeart(tester);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(ads.showCount, 1);
      expect(themes.colorTheme, ColorThemes.ocean);
      expect(find.text('themes.unlocked'), findsOneWidget);
    });

    testWidgets('reklam yarıda kapanırsa tema açılmaz', (tester) async {
      final ads = _FakeAdService(earnsReward: false);
      final themes = await pump(tester, ads);
      await tapHeart(tester);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(themes.isUnlocked(ColorThemes.ocean), isFalse);
      expect(themes.colorTheme, ColorThemes.green);
      expect(find.text('themes.not_completed'), findsOneWidget);
    });

    testWidgets('reklam yüklenemezse hata çıkar, tema açılmaz', (tester) async {
      final ads = _FakeAdService(loads: false);
      final themes = await pump(tester, ads);
      await tapHeart(tester);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(ads.showCount, 0);
      expect(themes.isUnlocked(ColorThemes.ocean), isFalse);
      expect(find.text('support.ad_error'), findsOneWidget);
    });

    testWidgets('tüm temalar açıksa kalp reklam değil liste açar',
        (tester) async {
      final ads = _FakeAdService();
      await pump(tester, ads, values: {
        'unlocked_color_themes': ['ocean', 'sunset', 'violet', 'rose'],
      });
      await tapHeart(tester);
      expect(find.byType(ColorThemePickerDialog), findsOneWidget);
      expect(find.byType(ColorThemeOfferDialog), findsNothing);
      expect(ads.loadCount, 0);
    });

    testWidgets('menüden açık tema reklamsız seçilir, kilitli tema teklif açar',
        (tester) async {
      final ads = _FakeAdService();
      final themes = await pump(tester, ads, values: {
        'unlocked_color_themes': ['ocean'],
      });

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.palette_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('themes.ocean'));
      await tester.pumpAndSettle();
      expect(themes.colorTheme, ColorThemes.ocean);
      expect(ads.showCount, 0);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.palette_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('themes.rose'));
      await tester.pumpAndSettle();
      expect(find.byType(ColorThemeOfferDialog), findsOneWidget);
      expect(ads.showCount, 0);
    });
  });
}
