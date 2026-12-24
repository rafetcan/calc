# Yol Haritası

Her güncellemede bir yenilik olması hedeflenir. Sıra, kullanıcı geri bildirimine göre belirlenir.

## 1.1.7'ye kadar gelen geri bildirimler

Kaynak: destek panelindeki `calculator_feedback` kayıtları, 27.01.2026 – 11.11.2026, yaklaşık 290 kayıt (sürüm 1.1.1 – 1.1.7). Adetler elle sayıldı, yaklaşıktır. Kayıtların 70'ten fazlası anlamsız metin, selam ya da övgüdür.

### Açık konular

| Konu | Adet | Hedef sürüm |
|---|---|---|
| Bilimsel, karekök, üs | 5 | Temel 1.2.0, gelişmiş 1.3.0 (Plus) |
| Büyük tuş, titreşim, tuş sesi | 4 | Titreşim 1.2.0 |
| Bellek (M+) | 4 | Sonraya (aylık soruda) |
| Ondalık hane sayısı ("9 hane çıkıyor, 2 olsun") | 3 | Sonraya |

### Çözülenler (listeden çıkarıldı)

| Konu | Adet | Çözüldüğü sürüm |
|---|---|---|
| × ve ÷ işareti yok (`*` ve `/` görünüyordu) | ~90 | 1.1.4 |
| % tuşu yok | ~22 | 1.1.4 |
| Yanlış sonuç (`6×1.2 = 7.1999`, `129.6+51.8 = 181.3999`) | ~9 | 1.1.4 |
| Nokta iki kez basılıyor, baştaki sıfır silinmiyor | ~3 | 1.1.5 |
| Sayılar ekrana sığmıyor | 2 | 1.1.8 |
| Nokta/virgül karışıklığı: binlik ve ondalık ayracı ikisi de noktaydı (`1234.5` → `1.234.5`) | 13 | 1.1.8 |
| Sonucu yazarken göster / işlemi ekranda tut | 12 | 1.1.8 |
| "Error" çıkıyor (sonda kalan işaret, kapanmamış parantez, art arda işaret) | 5 | 1.1.8 |
| Yüzde: `200+5%` 210 çıkmıyordu | 1–2 | 1.1.8 |
| Renk / tema | 8 | 1.1.9 |
| Geçmişi silme, sonucu kopyalama | 2 | 1.2.0 |
| Yavaş, geç açılıyor | 6 | 1.1.9 (gerçek cihazda doğrulanmadı) |

### Kapsam dışı

- Reklam şikâyeti (3 kayıt): reklam yalnızca kalbe basınca açılır, değişiklik yapılmayacak.
- Tuş boyutu ayarı: tek kişi istedi; tema işinde tuş yazısını büyütmek yeterli.

## Sürüm planı

### 1.1.9 — Renk temaları ve AdMob uyumu
- ~~Renk temaları: Yeşil ücretsiz, 4 tema ödüllü reklamla kalıcı olarak açılır~~ ✅
- ~~Kalpte ödülü söyleyen onay penceresi, "reklam izleyerek destek ol" seçeneğinin kaldırılması~~ ✅
- ~~Daha hızlı açılış~~ ✅

### 1.1.8 — Play'e yüklendi
- ~~Canlı sonuç: iki satırlı ekran, yazarken güncellenen sonuç~~ ✅
- ~~Ondalık ve binlik ayracı cihazın bölgesine göre (tr_TR `1.234,5`, en_US / es_MX `1,234.5`)~~ ✅
- ~~Yüzde: `200+5%` = 210, `200−5%` = 190~~ ✅
- ~~"Error" durumları: sonda kalan işaret, kapanmamış parantez, art arda işaret~~ ✅
- ~~Uzun sonucun ekrana sığması~~ ✅
- ~~Uzaktan yönetilen uygulama tanıtımı, reklamın isteğe bağlı yüklenmesi~~ ✅

Not: negatif sayı şikâyeti (`−140 × −5`) yeniden üretilemedi; eski sürümde de 700 veriyordu, teste bağlandı. Örnek verilmeyen "yanlış hesap" kayıtları için somut bir hata bulunamadı.

### 1.2.0 — Temel bilimsel tuşlar ve aylık soru
Hepsi ücretsizdir.
- ~~√, x², xʸ, 1/x, π~~ ✅
- ~~Tuş titreşimi (menüden aç/kapa, varsayılan kapalı)~~ ✅
- ~~Aylık soru: `=` sonrasında kapatılabilir küçük kart, "Sırada ne olsun?" ve hazır seçenekler~~ ✅ (soru Remote Config'e henüz girilmedi)
  - En fazla 30 günde bir; yeni kullanıcıya sorulmaz; iki kez üst üste yanıtsız kalırsa bir daha sorulmaz
  - Soru Remote Config'den yönetilir (`calc_poll`); oy `calculator_feedback`'e `[anket <id>]` etiketiyle yazılır
  - En çok istenen tek özellik sonraki sürüme girer; "Yenilikler" metninde "siz istediniz" diye duyurulur
- ~~Geçmiş: uzun basınca sonucu kopyalama, onaylı "tümünü sil"~~ ✅
- ~~Ekrandaki sonuca uzun basınca kopyalama (binlik ayracı olmadan, tr_TR `1234,5`)~~ ✅

### 1.3.0 — Plus (tek seferlik satın alma, abonelik değil)
İlke: bugün ücretsiz olan hiçbir şey Plus'a taşınmaz. Plus "reklamsızlık" satmaz; zaten zorla çıkan reklam yok.
- Tüm renk temaları (gelecektekiler dahil) ve Plus'a özel temalar (ör. tam siyah)
- Kayıtlı KDV / indirim oranları
- Gelişmiş bilimsel panel: sin, cos, tan, log, ln, derece/radyan, faktöriyel (ayrı panel; ana tuş takımında kilitli tuş olmaz)
- Satın almayı geri yükleme (şu an yok, yeniden kuran hakkını kaybediyor)
- Mevcut `support_project` ürünü Plus'a çevrilir; daha önce destek olanlar Plus'ı almış sayılır
- İlgi görürse: geçmişte arama, not, dışa aktarma

### Sonraya
Ondalık hane ayarı, bellek tuşları, tanıtım kampanyalarını destek panelinden yönetme, hızlı ayarlar kutucuğu.
Mağaza sayfası (kod gerektirmez): "zorla reklam yok" vurgusu. "Reklamsız" denmez; isteğe bağlı ödüllü reklam var.

## Aylık soru rutini

`id`, **güncelleme değil soru** değiştiğinde değişir. Kullanıcı aynı `id`'yi bir kez görür; `id` aynı kalırsa güncelleme çıksa da yeniden sorulmaz. Soru uygulamadan bağımsızdır: Remote Config'den açılıp kapanır, güncelleme gerektirmez.

Her ay (ayın ilk haftası):
1. **Önceki ayın oylarını say:** destek panelinde `calculator_feedback` içinde `[anket <önceki id>]` ile başlayan kayıtlar. `<id> <seçenek>` başına adet; `other:` ile başlayanları ayrıca oku.
2. **Kazananı plana yaz:** en çok oy alan tek özellik bir sonraki sürüm başlığına girer. Hata ve hız sorunları her zaman öne geçer; güçlü bir istek yoksa o ay güncelleme şart değil.
3. **Yeni soruyu hazırla:** kazanan ve yapılmış olan seçenekleri çıkar, yerine "Sonraya" ya da geri bildirimden yenilerini koy. 2–5 seçenek; her birinde en az `en`, tercihen 20 dil (eksik dil İngilizce görür).
4. **`id`'yi değiştir** (`2027-02` gibi, ay ay) ve Remote Config'de `calc_poll` değerini güncelleyip yayınla. Soruyu kapatmak için değeri boş bırak.
5. **Güncelleme çıkınca:** "Yenilikler" metninde kazanan özellik için "Sizin oylarınızla eklendi" yaz.

Kurallar (kodda sabit, `PollService`): en az 7 gündür ve 3 ayrı günde kullanan, 30 günde en fazla bir kez, iki kez üst üste yanıtlamayana bir daha sorulmaz.

İlk soru (`2027-01`), Remote Config'e 2026-12-16'da girildi ve yayınlandı (Version 3):

```json
{"id":"2027-01","options":[
{"id":"vat","tr":"KDV ve indirim kısayolu","en":"Tax and discount shortcut","es":"Atajo de impuestos y descuentos","zh":"税费和折扣快捷键","hi":"टैक्स और छूट शॉर्टकट"},
{"id":"decimals","tr":"Ondalık hane sayısı ayarı","en":"Choose number of decimals","es":"Elegir número de decimales","zh":"设置小数位数","hi":"दशमलव अंकों की संख्या चुनें"},
{"id":"trig","tr":"sin, cos, tan, log","en":"sin, cos, tan, log"},
{"id":"memory","tr":"Bellek tuşları (M+)","en":"Memory keys (M+)","es":"Teclas de memoria (M+)","zh":"记忆键 (M+)","hi":"मेमोरी बटन (M+)"}]}
```

## Bekleyen diğer işler
- ~~İlk soruyu Remote Config'e gir~~ ✅ 2026-12-16 (1.2.0 açık testte taslak). 1.2.0'daki kullanıcılar ilk kez en erken 7 gün sonra görür.
- ~~UMP / GDPR rıza akışı~~ ✅ (1.2.0+14, kodda). ~~AdMob GDPR mesajı~~ ✅ 2026-12-16: "Hesap Makinesi AB Onay" yayında (İngilizce + de, fr, es, it, nl, pl, pt-PT; "İzin vermeyin" tüm ülkelerde açık). Akide Blok: Block Puzzle, Bedtime Stories for Kids ve BMI'de de AB mesajı yok.
- App Check: ~~calc'ı Play Integrity ile kaydet~~ ✅ 2026-12-16 (Play imza SHA-256). **Zorunlu kılma (Enforce) açık değil:** `feedback-appss` paylaşılan proje; Firestore için Enforce yalnızca o projeye yazan diğer uygulamalar da App Check gönderir hale gelince açılmalı, yoksa onların geri bildirimi kesilir. Metrikler bölümünden doğrulanmamış istek oranına bakılarak karar verilir.
- **Firebase API anahtarı:** Android anahtarı zaten 26 Firebase API'siyle sınırlı; uygulama kısıtı (paket + SHA-1) bilerek eklenmedi. Anahtarı calc, Stories And Tales ve WorkTime paylaşıyor; eksik parmak izi (upload/debug imzalı APK'lar dahil) üçünün de Firebase çağrılarını keser. Asıl koruma App Check.
- **Gizlilik politikası:** güncel metin `site/privacy-policy.html` (2026-12-16; Analytics çıkarıldı, App Check/Remote Config, AB onay formu ve aylık soru eklendi). 16 Aralık metni yayında. 2026-12-21: şifreli Android yedeğini anlatan bir cümle eklendi; bu hali `akidesoft.com/calc/privacy-policy.html` yerine elle yüklenecek.
- Firebase projesinde Analytics kapalı; tanıtım olayları sayılmıyor, ölçüm Play bağlantısındaki `referrer` ile yapılıyor.
