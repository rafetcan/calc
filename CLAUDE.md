# Hesap Makinesi (com.akidesoft.calc)

Flutter hesap makinesi, yalnızca Android olarak Google Play'de yayında (AkideSoft). Kullanıcıyla Türkçe konuş; kod yorumları ve CHANGELOG Türkçe, commit mesajları İngilizce.

## Yapı
- `lib/core/` (DI: `get_it`, tema, Firebase), `lib/features/{calculator,feedback,support}/`.
- **Tuş davranışı `calculator_view.dart` içindeki `_CalculatorViewState`'tedir** (`_onButtonPressed`); hesap `services/expression_evaluator.dart`, ekrandaki gösterim `services/number_display.dart` içindedir. `CalculatorViewModel` `main.dart`'ta sağlanır ama hesap ekranı onu kullanmaz.
- İç ifade `*`, `/` ve ondalık için `.` kullanır; geçmiş de böyle kaydedilir. Ekranda `×` `÷` ve cihazın bölgesine göre ayraç gösterilir (`NumberDisplay`: tr_TR `1.234,5`, en_US `1,234.5`). Yazılan sayı `double`'a çevrilmeden gösterilir: `5.` ve `5.0` kaybolmamalı. Sonuçlar 10 haneye yuvarlanır. 10^15 ve üstü sonuçlar bilimsel gösterimle yazılır (double'ın son basamakları kesin değil).
- Yüzde: `a+b%` ve `a-b%` soldaki sayının yüzdesidir (`200+5%` = 210); başka her yerde `b%` = b/100.
- Bilimsel işaretler iç ifadede de aynıdır: önek `√`, sabit `π`, sonek `²` ve `⁻¹` (1/x, iki karakter, tek tuşla silinir), üs `^` (sağdan birleşir). `-3²` = -9; ama negatif **sonuçtan** sonra x² basılınca sonuç paranteze alınır.
- Aylık soru (`features/poll`): soru Remote Config `calc_poll` JSON'undan gelir, boşsa görünmez. Oy `calculator_feedback`'e `[anket <id>] <seçenek>` mesajıyla yazılır. Denemek için debug build'de `--dart-define=POLL_TEST=true` (canlı Firestore'a yazmaz). Aylık rutin ve `id` kuralı PLAN.md'de ("Aylık soru rutini").
- Uygulama kısayolları (`shortcuts.xml`, `calc://history|feedback`): `MainActivity` → kanal → `CalculatorView.route`. Manifest'te `calc://` için filtre bilerek yok (web'den açılamasın) ve `flutter_deeplinking_enabled` kapalıdır; açılırsa ikinci bir hesap ekranı çıkar.
- Ara değerler yuvarlanmaz, yalnızca sonuç yuvarlanır (`1/3*3` = 1).
- Ekran iki satırlıdır: yazarken ifade + altında canlı sonuç, `=` sonrası üstte ifade + sonuç (`Key('display')` büyük satır, `Key('display_secondary')` küçük satır).
- Metinler `easy_localization`: `assets/translations/*.json`, **20 dil** (liste `lib/core/localization/app_locales.dart`; `zh` Basitleştirilmiş, `zh-Hant` Geleneksel, `pt` Brezilya). Yeni her metin **20 dosyaya da** eklenir, kodda `.tr()` kullanılır (`test/localization_test.dart` eksiği yakalar). Dil eklenince `locales_config.xml` ve `values-*/strings.xml` de güncellenir. Üslup ve terimler `l10n/` içinde.
- Arapça/Urducada arayüz sağdan sola, tuş takımı ve işlemler her zaman soldan sağadır; rakamlar her dilde 0-9.
- Ödüllü reklam (`AdService`): kalp önce ödülü söyleyen onay penceresini açar, reklam yalnızca kabul edilince yüklenir; reklam sonuna kadar izlenirse renk teması kalıcı olarak açılır (`ThemeService`, `core/theme/color_themes.dart`). **AdMob politikası:** ödülsüz, onaysız ya da "reklam izleyerek destek ol" dilinde reklam gösterilmez. Satın alma penceresi menüden açılır. Reklamdan önce UMP onayı `AdService._prepare` içinde, kullanıcı reklamı kabul ettiğinde alınır (açılışta değil); AB'de form çıkması için AdMob'da GDPR mesajı yayınlanmış olmalı. Debug'da AB'yi denemek: `--dart-define=UMP_TEST_DEVICE_ID=<hashed id>`. Web/masaüstü için `*_stub.dart` dosyaları bozulmamalı.

## Geri bildirim ve Firestore
- Form `calculator_feedback` koleksiyonuna yazar (paylaşılan `feedback-appss` projesi). Kural yalnızca `type` = `bug` veya `suggestion` kabul eder; `FeedbackService.firestoreType` formdaki türleri buna çevirir. Alan adları kuralla birebir aynı kalmalı (`test/feedback_rules_compat_test.dart` bunu sabitler).
- App Check (Play Integrity) istemcide açık; Firestore'da zorunlu kılmak paylaşılan projedeki tüm uygulamaları etkiler, kullanıcıya sormadan açılmaz.
- **Repodaki `firestore.rules` canlı kurallarla uyuşmuyor.** Canlı kuralları değiştirmeden ya da repodaki dosyayı yayınlamadan önce kullanıcıya sor; yanlış deploy diğer uygulamaların kurallarını bozar.

## Komutlar
```bash
flutter analyze lib test
flutter test                      # test/widget_test.dart eski ve başarısız; yeni testler geçmeli
flutter build appbundle --release # Play için; çıktı build/app/outputs/bundle/release/app-release.aab
flutter build apk --release       # build/app/outputs/flutter-apk/app-release.apk
flutter emulators --launch Medium_Phone_API_36.1
```
- Flutter komutları `analysis_options.yaml` ve `ios/Flutter/*` dosyalarını kendiliğinden değiştirir; commit'e alma, `git checkout analysis_options.yaml ios/Flutter` ile geri al. `ios/Flutter/ephemeral/` altındaki dosyalar commit edilmez.
- Release imzası `android/key.properties`'ten gelir (repoda yok, gizli). Emülatörde farklı imzalı sürüm varsa `adb uninstall com.akidesoft.calc` gerekir.

## Sürüm
- Play yüklemesi için `pubspec.yaml` `version` (ad+kod) her yüklemede artar; aynı `versionCode` reddedilir. Sürümle birlikte `CHANGELOG.md`'ye kayıt eklenir.
- Gradle, AGP ve Kotlin sürümleri Flutter'ın minimumuna bağlıdır; Flutter güncellenince build hata verirse `android/settings.gradle.kts` ve `gradle-wrapper.properties` kontrol edilir.

## Mağaza sayfası
- Metinler tek kaynaktan: `store/metinler.py` (21 mağaza kodu; zh-HK, zh-TW ile aynı). Çalışınca `store/<kod>/*.txt` yazılır ve sınırlar denetlenir. Görseller: `python store/araclar/uret.py <ham görüntü klasörü> phone|tablet|feature`.
- `store/araclar/play-gir.ps1` Play'e girer ama incelemeye göndermez; parametresiz çalışınca yalnızca doğrular. Kullanıcı Console'dan yayınlar. Eski sayfa: `store/_yedek-play-2026-12-22/`.
- "Reklamsız" ve "satın alma yok" yazılmaz (isteğe bağlı ödüllü reklam ve destek satın alması var). Kısa açıklama "Hesap yaparken reklam yok" diye başlar (doğru: reklam yalnızca tema için, kullanıcı isteyince çıkar). Başlık değişikliği önce kullanıcıya sorulur.

## Diğer
- `site/` tanıtım sayfasıdır (`index.html` + `assets/`, 5 dil). `web/index.html` Flutter web'e aittir, ona dokunma.
- Commit ve push yalnızca kullanıcı isteyince yapılır.
