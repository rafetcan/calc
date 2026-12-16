import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Ödüllü reklam. Uygulama açılışında yüklenmez; kullanıcı reklam istediğinde
/// yüklenir (açılışta yüklenen reklamların ~%99'u hiç gösterilmiyordu).
class AdService {
  /// Google'a göre yüklenen ödüllü reklam ~1 saat sonra geçersiz olur.
  static const _adLifetime = Duration(minutes: 55);

  RewardedAd? _rewardedAd;
  DateTime? _loadedAt;
  Completer<bool>? _loading;

  bool get isReady =>
      _rewardedAd != null &&
      _loadedAt != null &&
      DateTime.now().difference(_loadedAt!) < _adLifetime;

  bool get isLoading => _loading != null;

  static String get _rewardedAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-4634689499659793/1731776532'; // support_rewarded
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/1712485313'; // Test ID - iOS için AdMob'dan alın
    }
    return '';
  }

  /// Reklam hazırsa ya da yükleniyorsa yeni istek atmaz. Yükleme bitince
  /// başarılıysa `true` döner.
  Future<bool> loadRewardedAd() {
    if (isReady) return Future.value(true);
    if (_loading != null) return _loading!.future;
    if (_rewardedAdUnitId.isEmpty) return Future.value(false);

    // Süresi dolmuş reklamı at.
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _loadedAt = null;

    final completer = Completer<bool>();
    _loading = completer;

    void finish(bool loaded) {
      _loading = null;
      if (!completer.isCompleted) completer.complete(loaded);
    }

    _prepare().then((canRequest) {
      if (canRequest) {
        _load(finish);
      } else {
        finish(false);
      }
    }).catchError((Object _) => finish(false));

    return completer.future;
  }

  /// Reklam altyapısı açılışta değil, ilk reklam isteğinde bir kez başlatılır;
  /// böylece reklam izlemeyen kullanıcının açılışı yavaşlamaz.
  static Future<void>? _initialization;

  /// Debug'da AB'deymiş gibi onay formunu denemek için:
  /// `--dart-define=UMP_TEST_DEVICE_ID=<logcat'teki kimlik>`. Release'de boş.
  static const _umpTestDevice = String.fromEnvironment('UMP_TEST_DEVICE_ID');

  /// Bu oturumda onay bilgisi alındı mı (her açılışta bir kez sorulur).
  static Future<void>? _consentUpdate;

  /// AB/İngiltere gibi yerlerde reklamdan önce Google'ın onay formu (UMP)
  /// gösterilir; gerekmiyorsa form çıkmaz. Onay yoksa reklam isteği hiç
  /// gönderilmez. Kullanıcı reklamı kabul ettiğinde çağrılır.
  static Future<bool> _prepare() async {
    try {
      await (_consentUpdate ??= _requestConsent());
    } catch (_) {
      // Ağ hatası: önceki oturumdaki onay geçerliyse yine de devam edilir.
      _consentUpdate = null;
    }
    final canRequest = await ConsentInformation.instance.canRequestAds();
    if (!canRequest) return false;
    await _initialize();
    return true;
  }

  static Future<void> _requestConsent() {
    final done = Completer<void>();
    final params = kDebugMode && _umpTestDevice.isNotEmpty
        ? ConsentRequestParameters(
            consentDebugSettings: ConsentDebugSettings(
              debugGeography: DebugGeography.debugGeographyEea,
              testIdentifiers: [_umpTestDevice],
            ),
          )
        : ConsentRequestParameters();
    ConsentInformation.instance.requestConsentInfoUpdate(params, () {
      ConsentForm.loadAndShowConsentFormIfRequired((FormError? _) {
        if (!done.isCompleted) done.complete();
      });
    }, (FormError error) {
      if (!done.isCompleted) done.completeError(error.message);
    });
    return done.future;
  }

  /// Onay verilen yerlerde menüde "Reklam gizlilik seçenekleri" gösterilmeli
  /// (kullanıcı onayını değiştirebilsin). Durum bir önceki onaydan bilinir;
  /// ağ isteği yapmaz.
  Future<bool> privacyOptionsRequired() async {
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  Future<void> showPrivacyOptions() {
    final done = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((FormError? _) {
      if (!done.isCompleted) done.complete();
    });
    return done.future;
  }

  static Future<void> _initialize() => _initialization ??= MobileAds.instance
      .initialize()
      .then((_) {})
      // Başlatma hata verse de yükleme denenir; asıl sonucu o belirler.
      .catchError((Object _) {});

  /// Reklam bu sürede yüklenmezse vazgeçilir (onay formu süresi sayılmaz).
  static const _loadTimeout = Duration(seconds: 10);

  void _load(void Function(bool loaded) finish) {
    final timer = Timer(_loadTimeout, () => finish(false));
    void done(bool loaded) {
      timer.cancel();
      finish(loaded);
    }

    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          _loadedAt = DateTime.now();
          done(true);
        },
        onAdFailedToLoad: (LoadAdError error) {
          done(false);
        },
      ),
    ).catchError((Object _) => done(false));
  }

  Future<bool> showRewardedAd({
    required void Function() onRewarded,
    required void Function(String) onError,
    void Function()? onDismissed,
  }) async {
    if (!isReady) {
      onError('Ad not ready');
      return false;
    }

    final ad = _rewardedAd!;
    _rewardedAd = null;
    _loadedAt = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        ad.dispose();
        onDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        ad.dispose();
        onError(error.message);
      },
    );

    await ad.show(onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
      onRewarded();
    });
    return true;
  }
}
