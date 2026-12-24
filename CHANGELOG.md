# Changelog

Tüm önemli değişiklikler bu dosyada belgelenecektir.

Format [Keep a Changelog](https://keepachangelog.com/tr/1.0.0/) standardına uygundur,
ve bu proje [Semantic Versioning](https://semver.org/lang/tr/) kullanmaktadır.

## [Unreleased]

## [1.3.0] - 2026-12-22

### Added
- **15 yeni dil** (toplam 20): Geleneksel Çince, Arapça, Fransızca, Bengalce, Portekizce (Brezilya), Endonezce, Urduca, Rusça, Almanca, Japonca, Vietnamca, Korece, İtalyanca, Tayca, Lehçe. Uygulama adı ve kısayollar da çevrildi
- Android 13 ve üstünde Ayarlar'dan uygulamaya özel dil seçimi
- Arapça ve Urducada sağdan sola yerleşim; tuş takımı ve işlemler soldan sağa kalır

### Changed
- Tayvan, Hong Kong ve Makao'da Basitleştirilmiş yerine Geleneksel Çince
- Telefonun ilk dili desteklenmiyorsa listesindeki sonraki desteklenen dil kullanılır
- Hindistan ve Bangladeş biçimindeki telefonlarda sayı grupları 12,34,567
- Geçmişteki tarih, dilin kendi sırasıyla yazılır
- İspanyolca, Çince, Hintçe ve Türkçede bazı metinler düzeltildi

### Fixed
- Küçük ekranda ve büyük yazıda menü satırları taşmıyor

## [1.2.1] - 2026-12-21

### Security
- Web sayfaları uygulamayı artık `calc://` adresiyle açamaz; yalnızca bilinen kısayol adresleri işlenir
- Geçmiş ve ayarlar Google yedeğine yalnızca uçtan uca şifreliyse girer; Firebase kimlikleri ve sıradaki geri bildirimler yedeklenmez
- CI iş akışı salt okunur; eylemler commit'e sabitlendi, üçüncü taraf Codecov yüklemesi kaldırıldı

### Fixed
- Ara adımlar yuvarlanmaz: `1÷3×3` artık 0,9999999999 yerine 1
- Uygulama simgesine uzun basınca çıkan kısayollar (Geçmiş, Geri Bildirim) hiç görünmüyor ve çalışmıyordu
- İnternet yokken geri bildirim formu sonsuza dek beklemez; mesajın bağlantı gelince gönderileceği söylenir
- Satın alma hatasında teknik Türkçe metin yerine kullanıcının dilinde kısa mesaj; satın alma sürerken pencere kapatılırsa destek yine kaydedilir
- Bozuk bir geçmiş kaydı uygulamanın açılmasını engellemez

### Added
- `feedback.queued`, `support.purchase_error` çevirileri (TR/EN/ZH/ES/HI)

## [1.2.0] - 2026-12-16

### Added
- **Temel bilimsel tuşlar:** √, x², xʸ, 1/x, π (tuş takımının üstünde ince bir satır)
- **Tuş titreşimi:** menüden açılır, varsayılan kapalı
- **Aylık soru:** `=` sonrasında ekranın üstünde kapatılabilir küçük kart; hazır seçenekler ya da serbest metin. En fazla 30 günde bir, en az 7 gündür ve 3 ayrı günde kullananlara sorulur; iki kez üst üste yanıtsız kalırsa bir daha sorulmaz. Remote Config `calc_poll` boşken hiç görünmez
- **Kopyalama:** ekrandaki sonuca ya da geçmişteki satıra uzun basınca sonuç kopyalanır (binlik ayracı olmadan)
- **Geçmişi temizle:** geçmiş ekranında onaylı "tümünü sil"
- `poll.*`, `settings.vibration`, `common.copied`, `history.clear_confirm` çevirileri (TR/EN/ZH/ES/HI)
- **AB reklam onayı (UMP):** AB/İngiltere gibi yerlerde reklamdan önce Google'ın onay formu çıkar; onay yoksa reklam isteği gönderilmez. Form, kullanıcı reklamı kabul ettiğinde sorulur (açılışı yavaşlatmaz). Gerektiğinde menüde "Reklam gizlilik seçenekleri" görünür
- **Gizlilik Politikası** bağlantısı menüde ve tanıtım sayfasında (`site/`)
- **App Check** (Play Integrity) istemci tarafı: Firestore'a yalnızca gerçek uygulama yazabilsin diye. Zorunlu kılma Firebase konsolunda ayrıca yapılır
- `feedback.error.wait/send_failed`, `common.privacy/delete/locked/ad_privacy` çevirileri (TR/EN/ZH/ES/HI)

### Changed
- `google_mobile_ads` 5.3.1 → 9.3.0
- Reklam yükleme süre sınırı (10 sn) servise taşındı; onay formunu okuma süresi sayılmaz
- Release'de hata ayıklama kayıtları logcat'e yazılmaz

### Fixed
- Çok büyük sonuçlarda ondalık ayracı da bölgeye göre gösterilir (`1,5e+30`)
- Koyu temada (Yeşil) işlem tuşlarının yazısı siyahtı, artık beyaz
- Yatay ekranda tuş yazıları yarıdan kesiliyordu; artık tuşa sığana dek küçülür, ekran alanı da yatayda daralır
- Büyük sistem yazısında alttaki küçük satır kırpılıyordu
- 10^15 üstü sonuçlar uydurma son basamaklarla tam sayı gibi gösteriliyordu (1234567890×9999999999 = …432.832); artık bilimsel gösterim (`1,2345678899e+19`)
- Geçmişten geri çağrılıp aynen yeniden hesaplanan işlem geçmişe ikinci kez yazılıyordu
- Geri bildirim çok hızlı tekrar gönderilince İngilizce ham hata metni çıkıyordu; artık çevrilmiş mesaj. Diğer hatalarda da teknik metin gösterilmez
- Ekran okuyucu: geçmişteki sil düğmesinin adı, titreşimin açık/kapalı durumu, seçili ve kilitli tema söylenir

## [1.1.9] - 2026-11-18

### Added
- **Renk temaları:** Yeşil ücretsiz; Okyanus, Gün Batımı, Mor ve Gül temaları ödüllü reklam izlenerek kalıcı olarak açılır. Açılan temalar menüdeki "Renk temaları" listesinden reklamsız seçilir
- `themes.*` çevirileri (TR/EN/ZH/ES/HI)

### Changed
- **Ödüllü reklam AdMob politikasına uyarlandı:** kalp artık reklamı doğrudan açmaz; önce ödülü söyleyen onay penceresi çıkar (**Reklamı izle** / **Vazgeç**). Reklam yalnızca kabul edilince yüklenir, ödül reklam sonuna kadar izlenince verilir. Tüm temalar açıksa kalp reklam yerine tema listesini açar
- Reklam sonrası tanıtım kartının başlığı açılan temayı söyler
- İzlenen reklamdan sonra yeni reklam önceden yüklenmez
- **Daha hızlı açılış:** reklam altyapısı açılışta değil ilk reklam isteğinde başlatılır, Firebase bir kez başlatılır, açılış işleri paralel yürür. Emülatörde soğuk açılış ~1.050 ms → ~670 ms
- Reklam SDK'sının `OPTIMIZE_INITIALIZATION` ve `OPTIMIZE_AD_LOADING` bayrakları açıldı

### Removed
- Kullanılmayan `firebase_analytics` (projede Analytics kapalı) ve `hive` paketleri

### Removed
- Destek penceresindeki "Reklam izleyerek destek ol" seçeneği ve `support.watch_ad`, `support.watch_ad_support` çevirileri (AdMob, "reklam izleyerek bizi destekle" dilini yasaklıyor)

### Fixed
- Koyu temada kalp simgesi siyah görünüyordu

## [1.1.8] - 2026-11-12

### Added
- **Canlı sonuç:** ekran iki satırlı. Yazarken büyük satırda işlem, altında o anki sonuç görünür; `=` basınca sonuç büyük satıra geçer, işlem üstünde kalır
- **Kendi uygulamalarımızın tanıtımı:** Firebase Remote Config ile uzaktan açılıp kapanır (`calc_promo_enabled`, `calc_promo_package`, `calc_promo_name`; varsayılan kapalı). Kampanya açıkken menüde tanıtım satırı ve menü simgesinde nokta görünür; kalpten izlenen reklamdan sonra teşekkür kartında "Play'de aç" düğmesi çıkar (kampanya başına en fazla 3 kez). Kalp yine doğrudan reklamı açar, araya soru girmez
- `promo_shown` ve `promo_open` Analytics olayları (projede Analytics kapalı olduğu için şimdilik sayılmaz)
- Play bağlantısında `referrer=utm_source=calc&utm_medium=promo`: tanıtılan uygulamanın Play Console edinme raporunda bu uygulamadan gelenler ayrı görünür
- `promo.*` çevirileri (TR/EN/ZH/ES/HI)

### Fixed
- **Nokta/virgül karışıklığı:** binlik ve ondalık ayracı ikisi de noktaydı (`1234.5` → `1.234.5`). Ayraçlar artık cihazın bölgesine göre seçilir (tr_TR, es_ES `1.234,5`; en_US, es_MX `1,234.5`); ondalık tuşu ve geçmiş ekranı da buna uyar. İç ifade ve kayıtlı geçmiş noktayla kalır
- **Sonda kalan işaret "Error" veriyordu:** `5+3+` `=` artık 8 verir; kapanmamış parantez kendiliğinden kapanır (`2×(3+4` = 14)
- **Art arda işaret:** `5+×` yazınca son işaret geçerli olur (`5×`); ifade `×`, `÷`, `+` ile başlayamaz. `5×-3` gibi negatif sayılar çalışmaya devam eder
- `5.` `=` hata vermez; geçmişte saat `11:6` yerine `11:06` görünür
- **Ekrana sığmayan sonuç:** uzun sayılar (örn. `500÷3` = `166.6666666667`) soldan kesiliyordu; yazı artık sığana kadar küçülür (48 → en az 28), en küçük boyda da sığmazsa yatay kaydırılır

### Changed
- **Yüzde, toplama ve çıkarmada soldaki sayının yüzdesidir:** `200+5%` = 210, `200-5%` = 190 (önceden 200,05 / 199,95). Çarpma, bölme ve tek başına kullanımda değişiklik yok (`200×10%` = 20, `50%` = 0,5)
- Hesap mantığı view'dan ayrıldı: `ExpressionEvaluator` (özyinelemeli ayrıştırıcı) ve `NumberDisplay` (gösterim); `intl` doğrudan bağımlılık oldu
- Tek sayıya `=` basmak geçmişe kayıt eklemez
- **Ödüllü reklam isteğe bağlı yüklenir:** reklam artık her açılışta değil, kalbe ya da "reklam izle"ye basılınca yüklenir (10 sn zaman aşımı, yüklenirken kalp yerine ilerleme göstergesi). AdMob'da gösterime dönüşmeyen istekler azalır
- Yüklenen reklam 55 dakika sonra geçersiz sayılır; art arda basışlar tek istek üretir
- Firebase paketleri güncellendi (`firebase_core` 4.15, `firebase_analytics` 12.6, `firebase_crashlytics` 5.4, `cloud_firestore` 6.10); `firebase_remote_config` eklendi

## [1.1.7] - 2026-10-24

### Fixed
- **Geri bildirim `permission-denied`:** Firestore kuralı `calculator_feedback.type` için yalnızca `bug` ve `suggestion` kabul eder; yeni form `feature`/`other` gönderiyordu. Hata dışındaki türler artık `suggestion` olarak kaydedilir

## [1.1.6] - 2026-10-24

### Changed
- **Geri bildirim formu:** yıldız ekranı ve puana göre yönlendirme kaldırıldı. Menüdeki "Geri Bildirim" satırı herkese tür (hata/özellik/diğer) + mesaj formu açar; formun altında herkese görünen, kullanıcının kendi isteğiyle açtığı "Google Play'de puan ver" bağlantısı vardır. Firestore gönderimi aynı

### Removed
- **Otomatik "puan ver" istemi:** uygulama artık kendiliğinden puan/geri bildirim penceresi göstermez (`RatingPromptService` ve açılış sayacı kaldırıldı)
- Kullanılmayan yıldız arayüzü ve `feedback.rate_prompt`, `feedback.rate_thanks`, `feedback.tell_us_more` çevirileri (TR/EN/ZH/ES/HI)
- Menüdeki ayrı "Hata Bildirimi" satırı (form artık tür seçtiriyor)

## [1.1.5] - 2026-10-19

### Fixed
- **Ekranda çizilmeyen tuşlar:** yazılan sayı `double`'a çevrilip biçimlendirildiği için `5.` (sondaki nokta), `5.0` (sondaki sıfır) ve çok haneli sayılar yazılırken ekranda görünmüyordu; sayı artık yazıldığı gibi gösteriliyor, yalnızca binlik ayracı ekleniyor
- **Nokta:** aynı sayıda ikinci nokta yok sayılır; sayı `.` ile başlarsa `0.` olur
- **Baştaki sıfır:** `0` sonrası rakam yazınca sıfır yığılmaz (`007` → `7`)


## [1.1.4] - 2026-10-18

### Added
- **`%` tuşu:** sonek yüzde (`50%` = 0.5, `200×10%` = 20)
- **Ayarlar menüsü:** Tema satırının altında **hata bildirimi** (`feedback.type.bug`); tıklanınca yıldız ekranı atlanır, doğrudan mesaj formu açılır
- **`FeedbackDialog`:** `directMessageForm` ve `submissionType` (örn. menüden `bug` ile Firestore’a gönderim)

### Changed
- **Kalp butonu:** ödüllü reklamı doğrudan açar (pencere yok); reklam hazır değilse kısa hata mesajı gösterir. Destek penceresi menüden erişilebilir
- **Tuş etiketleri:** `*` ve `/` yerine `×` ve `÷` gösterilir (ekran ve geçmiş); iç ifade değişmedi
- **Sonuç yuvarlama:** kayan nokta artıkları 10 haneye yuvarlanır (`6.13+8.54` = 14.67, `6×1.2` = 7.2)
- **Play Billing:** `in_app_purchase` 3.3.1 (Google Play Billing Library 8.0.0)
- **`=` sonrası geçmiş:** `HistoryService.addToHistory` artık `setState` içinde değil; `addPostFrameCallback` ile bir sonraki karede çalışır (ekran önce güncellenir, I/O ana iş parçacığını bloklamaz)
- **Tuşlar:** `InkWell` altında `SizedBox.expand` ile dokunma alanı tüm hücreyi kaplar (kenar vuruşları)

### Fixed
- **Çeviriler (`easy_localization`):** `feedback.type` ile `feedback.type.bug` aynı düzende çakışıyordu; menüde yanlışlıkla **"Type"** görünüyordu. `feedback.type` artık nesne: `label`, `bug`, `feature`, `other` (TR, EN, ES, HI, ZH JSON güncellendi)

## [1.1.3] - 2026-02-28

### Added
- **Geri bildirim / mağaza puanlama akışı**
  - Önce 5 yıldızlı oylama ekranı; **5 yıldız** → Google Play (`in_app_review`: release’te `requestReview` + yedek `openStoreListing`; **debug**’da doğrudan mağaza listesi)
  - **4 yıldız ve altı** → yalnızca mesaj formu (e-posta alanı kaldırıldı), Firestore’a gönderim
  - Paket: `in_app_review`
- **Otomatik puan / geri bildirim isteği (sürüm bazlı)**
  - `RatingPromptService` + `SharedPreferences` (`calc_rating_prompt_last_version`, açılış sayacı)
  - Her `versionName` için **en fazla bir kez**; aynı sürümde **en az 3 uygulama açılışı** sonrası ve diyalogdan önce **4 sn** gecikme (soğuk açılışta hemen sormaz)
  - Web’de otomatik diyalog yok (`kIsWeb`)
  - `main.dart` içinde `Provider<RatingPromptService>`
- **Yıldız arayüzü**
  - Dokunma/hover sırasında seçilen yıldıza kadar önizleme
  - Taşma önleme: `FittedBox`, diyalogda `ConstrainedBox`
- **Çeviriler:** `feedback.rate_prompt`, `feedback.rate_thanks`, `feedback.tell_us_more` (TR, EN, ZH, ES, HI)

### Changed
- **AppBar:** Geçmiş doğrudan ikon olarak; tema ve (isteğe bağlı) geri bildirim **menü** (`PopupMenuButton`) altında
- **Menüdeki manuel geri bildirim** satırı geçici olarak gizli (`_showFeedbackMenuItem = false`); `true` yapılarak tekrar açılabilir
- **Geri bildirim ikonu:** menüde `Icons.star_border` (yıldız teması)
- **Hesap makinesi gösterge performansı:** `ValueNotifier` ile yalnızca ekran metni güncellenir; tüm `Scaffold`/`AppBar`/tuş ızgarası her tuşta yeniden kurulmaz

### Fixed
- Play Store / uygulama içi değerlendirme: dialog kapanmadan önce `requestReview` için `await` ve gecikme; `isAvailable` false iken `openStoreListing` yedekleri

## [1.1.2] - 2026-02-27

### Added
- **Destek Sistemi**
  - AppBar'a kalp ikonu ile destek butonu eklendi
  - AkideSoft Uygulamaları dialog'u (Hikayeler ve Masallar, Diğer uygulamalar)
  - Reklam izleyerek destek ol (ödüllü reklam - AdMob)
  - Projeyi Destekle (tek seferlik Google Play in-app purchase)
  - Destek sonrası kalbin kalıcı kırmızı görünmesi
- **Reklam Entegrasyonu**
  - Google Mobile Ads SDK entegrasyonu
  - Ödüllü reklam (support_rewarded)
- **Ödeme Sistemi**
  - in_app_purchase ile tek seferlik satın alma (support_project)
  - Android BILLING izni eklendi
- **= Sonrası İşlem Devamı**
  - Sonuç üzerinden işlem yapılabilmesi (C veya ⌫ basılmadığı sürece)
  - Operatör/parantez: sonuca eklenir
  - Rakam: yeni hesaplama başlar
- **Sayı butonları görsel iyileştirmesi**
  - Gölge (elevation)
  - Yuvarlatılmış köşe (20px)
  - İnce border
  - Splash ve highlight efektleri

### Changed
- Kalp butonu: varsayılan siyah, tıklayınca/destek sonrası kırmızı
- Uygulama linkleri AkideSoft Play Store geliştirici sayfasına yönlendiriliyor
- Proje yapısı Clean Architecture prensiplerine göre yeniden düzenlendi
- MVVM pattern implementasyonu iyileştirildi
- Dependency Injection yapısı GetIt ile güncellendi
- Localization dosyaları JSON formatına geçirildi

### Fixed
- IAP channel-error PlatformException için hata yakalama eklendi
- Android Gradle Plugin 8.9.1 ve Gradle 8.11.1 güncellemesi (build uyumluluğu)

### Removed
- Eski model dosyaları (`calculator_model.dart`, `feedback_model.dart`)
- Eski provider dosyaları (`theme_provider.dart`)
- Eski service dosyaları (`ad_service.dart`, `feedback_service.dart`)
- Eski view dosyaları (`calculator_view.dart`, `feedback_dialog.dart`)
- Eski viewmodel dosyaları (`calculator_viewmodel.dart`)
- Eski localization dosyaları (`app_en.arb`, `app_tr.arb`)



## [1.1.1] - 2026-25-01
- [Yeni] Çinçe, Hintçe, İspanyolca

- [Düzeltildi] Parantez işlemlerinde hataya neden olan sorun düzeltildi.
- [Düzeltildi] Binlik ve virgül ayraçları iyileştirildi.

- [Kaldırıldı] Kopyala / Yapıştır özelliği (Kullanıcı isteği)
- [Kaldırıldı] % alma kaldıldı.


## [1.1.0] - 2025-12-04
- [Yeni] Tema
- [Yeni] Android için hızlı erişim (App Shortcuts) eklendi. (Kullanıcı isteği)
- [Yeni] İcon
- [Yeni] Kopyala / Yapıştır özelliği (Kullanıcı isteği)

- [Düzeltme] Rota işlemleri iyileiştirildi.



## [1.0.2] - 2025-10-20
- [New] calculator_prd.md ile Yol Haritası
- [New] TestUnit eklendi.

- [Edit] .cursorrules ile uygulamaya uygun kurallar
- [Edit]  README.md ile uygulama içeriği, yapısı, yapılanları eklendi.
- [Edit] Performans iyileştirmesi yapıldı.
- [Edit] Geçmiş sayfası düzenlendi.
- [Edit] Arkaplan ve button renkleri düzenlendi.

- [Fix] Çıkarma işlemi düzeltildi.

## [1.0.1] - 2025-02-25

### Added
- **Mimari Yapı**
  - Clean Architecture prensipleri ile proje yapısı oluşturuldu
  - MVVM (Model-View-ViewModel) pattern implementasyonu
  - Dependency Injection (GetIt) entegrasyonu
  - Repository pattern ile veri yönetimi
  - Core modülü (DI, services, theme)
  - Features modülü (calculator, feedback)

- **Hesap Makinesi Özellikleri**
  - Temel matematiksel işlemler (toplama, çıkarma, çarpma, bölme)
  - İşlem önceliği desteği
  - Hata kontrolü ve validasyon
  - İşlem geçmişi görüntüleme ve yönetimi
  - Geçmiş işlemlerden tekrar kullanım özelliği

- **Kullanıcı Arayüzü**
  - Responsive tasarım (minimum 320px ekran desteği)
  - Portrait ve landscape mod desteği
  - Modern ve kullanıcı dostu UI tasarımı
  - Accessibility standartlarına uyumlu elementler

- **Tema Sistemi**
  - Dark/Light mode desteği
  - Sistem teması entegrasyonu
  - Tema tercihlerinin kalıcı saklanması
  - Tema değiştirme özelliği

- **Çoklu Dil Desteği**
  - Türkçe ve İngilizce dil desteği
  - Easy Localization entegrasyonu
  - Cihaz diline göre otomatik dil seçimi
  - Manuel dil değiştirme özelliği
  - Tüm string'lerin localize edilmesi

- **Firebase Entegrasyonu**
  - Firebase Core entegrasyonu
  - Firebase Crashlytics implementasyonu
  - Firebase Analytics entegrasyonu
  - Hata yakalama ve raporlama sistemi
  - Firebase güvenlik kuralları

- **Geri Bildirim Sistemi**
  - Kullanıcı geri bildirimi formu
  - Feedback servisi implementasyonu
  - Firestore entegrasyonu

- **Veri Yönetimi**
  - SharedPreferences ile local storage
  - Hive entegrasyonu hazırlığı
  - İşlem geçmişi persistence
  - Kullanıcı tercihlerinin saklanması

- **Test Altyapısı**
  - Unit test framework'ü
  - Widget test framework'ü
  - Mockito entegrasyonu
  - Test coverage raporlama

- **CI/CD Pipeline**
  - GitHub Actions workflow'ları
  - Otomatik test çalıştırma
  - Kod analizi
  - Otomatik build ve release
  - Test coverage raporlama

- **Dokümantasyon**
  - README.md dosyası
  - PRD (Product Requirements Document)
  - Mockup tasarım dokümantasyonu
  - Proje kurulum rehberi

### Changed
- Android build konfigürasyonu güncellendi
- iOS konfigürasyonu güncellendi
- Firebase options yapılandırması eklendi

### Technical Details
- **Flutter SDK**: >=3.0.0 <4.0.0
- **State Management**: Provider ^6.1.1
- **Dependency Injection**: GetIt ^7.6.7
- **Local Storage**: SharedPreferences ^2.2.2, Hive ^2.2.3
- **Localization**: Easy Localization ^3.0.3
- **Firebase**: Core ^2.24.2, Crashlytics ^3.4.9, Analytics ^10.8.0, Firestore ^4.17.5
- **Testing**: Mockito ^5.4.4, Build Runner ^2.4.8

---

## Versiyonlama Notları

- **Major** (X.0.0): Geriye dönük uyumsuz API değişiklikleri
- **Minor** (0.X.0): Geriye dönük uyumlu yeni özellikler
- **Patch** (0.0.X): Geriye dönük uyumlu hata düzeltmeleri

[Unreleased]: https://github.com/username/calculator-app/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/username/calculator-app/releases/tag/v1.0.0

