# Yerelleştirme profili: Hesap Makinesi (com.akidesoft.calc)

## Uygulama
- Tür: araç uygulaması (hesap makinesi), Flutter, yalnızca Android
- Kitle: herkes; üslup kısa, sade, sakin
- İçerik: arayüz, geri bildirim formu, aylık soru, ödüllü reklam onayı, destek satın alması

## Yerelleştirme sistemi
- `easy_localization`: `assets/translations/<kod>.json`, kaynak dil İngilizce
- Dil listesi: `lib/core/localization/app_locales.dart`; Android: `res/xml/locales_config.xml` ve `res/values-*/strings.xml`
- Mağaza: `store/<mağaza kodu>/`
- Denetim: `flutter test test/localization_test.dart`

## Diller (20/20)
| Standart kod | Dosya | Android | Çeviri durumu |
|---|---|---|---|
| en | en | values | kaynak |
| tr | tr | values-tr | kaynak |
| zh-CN | zh | values-zh | makine |
| zh-TW | zh-Hant | values-b+zh+Hant | makine |
| pt-BR | pt | values-pt | makine |
| id | id | values-in | makine |
| hi es ar fr bn ur ru de ja vi ko it th pl | aynı | aynı | makine |

Hiçbir çeviri ana dili konuşan biri tarafından gözden geçirilmedi.
Yayından önce insan gözüyle bakılması gerekenler: `support.*` (satın alma), `themes.offer_*` (reklam ödülü), `common.privacy`, `common.ad_privacy`.

## Hitap
tr siz · de du · fr vous · es tú · it tu · pt-BR você · pl nötr · ru вы · ja です・ます · ko 해요체 · id Anda · vi bạn · th ekleri yok · ur آپ · bn আপনি · hi आप · ar nötr/isim ağırlıklı · zh 您 · zh-TW 您

## Rakam ve yön
- Her dilde 0-9; ayraçlar cihazın bölgesinden (`NumberDisplay`)
- ar, ur: arayüz sağdan sola; tuş takımı, ekran ve geçmişteki işlemler soldan sağa
- Urduca sistem yazı tipiyle (ek yazı tipi yok)

## Karar kaydı
| Tarih | Karar |
|---|---|
| 2026-12-22 | 5 dilden 20 dile çıkıldı. |
| 2026-12-22 | Mağaza metinlerinde "reklamsız" ve "uygulama içi satın alma yok" kullanılmaz: isteğe bağlı ödüllü reklam ve destek satın alması var. |
