import 'package:flutter/widgets.dart';

/// Uygulamanın 20 dili. Her biri `assets/translations/<kod>.json` dosyasıdır;
/// Android tarafında `locales_config.xml` ile aynı kalmalıdır.
class AppLocales {
  AppLocales._();

  static const english = Locale('en');

  /// `zh` Basitleştirilmiş Çince, `pt` Brezilya Portekizcesidir.
  static const traditionalChinese =
      Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');

  static const supported = [
    english,
    traditionalChinese,
    Locale('zh'),
    Locale('hi'),
    Locale('es'),
    Locale('ar'),
    Locale('fr'),
    Locale('bn'),
    Locale('pt'),
    Locale('id'),
    Locale('ur'),
    Locale('ru'),
    Locale('de'),
    Locale('ja'),
    Locale('tr'),
    Locale('vi'),
    Locale('ko'),
    Locale('it'),
    Locale('th'),
    Locale('pl'),
  ];

  static const _traditionalRegions = {'TW', 'HK', 'MO'};

  /// Cihazın dil listesindeki desteklenen ilk dil; hiçbiri yoksa İngilizce.
  static Locale resolve(List<Locale> preferred) {
    for (final locale in preferred) {
      final language = locale.languageCode;
      if (language == 'zh') {
        final traditional = locale.scriptCode == 'Hant' ||
            (locale.scriptCode == null &&
                _traditionalRegions.contains(locale.countryCode));
        return traditional ? traditionalChinese : const Locale('zh');
      }
      for (final candidate in supported) {
        if (candidate.languageCode == language) return candidate;
      }
    }
    return english;
  }
}
