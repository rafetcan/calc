"""Mağaza metinlerini üretir ve sınırlarını denetler: python store/metinler.py
Her dil: başlık | kısa açıklama | giriş | 8 madde | reklam/satın alma | sürüm notu 4 madde | 5 görsel yazısı"""
import io, json, os
R = os.path.dirname(os.path.abspath(__file__))
T = {}
T['en-US'] = '''Calculator: History & Themes
No ads while you calculate. Scientific keys, history, dark mode, color themes.
A clean calculator for everyday math. Large keys, readable numbers, and the result right in front of you while you type.
Basic operations, parentheses and percent: 200 + 5% = 210
Scientific keys: √, x², xʸ, 1/x and π
The result appears as you type
History of your last 100 calculations: tap to reuse, press and hold to copy
Light and dark mode, plus color themes
Numbers are shown in your region’s format
Optional key vibration
Calculates without an internet connection
No ads interrupt your calculations. The app shows an ad only if you choose to watch one to unlock an extra color theme. An optional purchase lets you support the project.
FEATURES|ADS AND PURCHASES
The app is now available in 20 languages.|You can choose the app’s language in Android settings (Android 13 and later).|Menu text no longer gets cut off on small screens.|More accurate results: 1 ÷ 3 × 3 is now exactly 1.
See the result as you type|Scientific keys at hand|Reuse past calculations|Easy on the eyes at night|Pick your color'''
T['tr-TR'] = '''Hesap Makinesi: Geçmiş, Tema
Hesap yaparken reklam yok. Bilimsel tuşlar, geçmiş, koyu mod, renk temaları.
Günlük hesaplar için sade bir hesap makinesi. Büyük tuşlar, okunaklı rakamlar ve siz yazarken görünen sonuç.
Dört işlem, parantez ve yüzde: 200 + %5 = 210
Bilimsel tuşlar: √, x², xʸ, 1/x ve π
Sonuç siz yazarken görünür
Son 100 işlemin geçmişi: dokunup yeniden kullanın, basılı tutup kopyalayın
Açık ve koyu mod, renk temaları
Sayılar bölgenizin biçiminde yazılır
İsteğe bağlı tuş titreşimi
İnternet olmadan da hesaplar
Hesap yaparken araya reklam girmez. Reklam yalnızca ek bir renk temasını açmak için siz izlemek isterseniz gösterilir. Dileyenler isteğe bağlı bir satın almayla projeyi destekleyebilir.
ÖZELLİKLER|REKLAM VE SATIN ALMA
Uygulama artık 20 dilde kullanılabiliyor.|Uygulamanın dilini Android ayarlarından seçebilirsiniz (Android 13 ve üstü).|Küçük ekranlarda menü yazıları artık kesilmiyor.|Sonuçlar daha doğru: 1 ÷ 3 × 3 artık tam 1.
Yazarken sonucu görün|Bilimsel tuşlar elinizin altında|Geçmiş işlemleri yeniden kullanın|Gece gözü yormayan koyu mod|Renginizi seçin'''
T['es-ES'] = '''Calculadora: historial y temas
Sin anuncios mientras calculas. Teclas científicas, historial y modo oscuro.
Una calculadora sencilla para las cuentas de cada día. Teclas grandes, números fáciles de leer y el resultado a la vista mientras escribes.
Operaciones básicas, paréntesis y porcentajes: 200 + 5 % = 210
Teclas científicas: √, x², xʸ, 1/x y π
El resultado aparece mientras escribes
Historial de las últimas 100 operaciones: toca para reutilizar, mantén pulsado para copiar
Modo claro y oscuro, además de temas de color
Los números siguen el formato de tu región
Vibración de teclas opcional
Calcula sin conexión a internet
Ningún anuncio interrumpe tus cálculos. Solo se muestra un anuncio si decides verlo para desbloquear un tema de color adicional. Una compra opcional permite apoyar el proyecto.
FUNCIONES|ANUNCIOS Y COMPRAS
La aplicación ya está disponible en 20 idiomas.|Puedes elegir el idioma de la aplicación en los ajustes de Android (Android 13 o posterior).|Los textos del menú ya no se cortan en pantallas pequeñas.|Resultados más precisos: 1 ÷ 3 × 3 ahora da exactamente 1.
El resultado, mientras escribes|Teclas científicas a mano|Reutiliza cálculos anteriores|Modo oscuro para la noche|Elige tu color'''
T['zh-CN'] = '''计算器：历史记录与主题
计算时无广告。支持科学计算按键、历史记录、深色模式和主题颜色。
适合日常使用的简洁计算器。按键大、数字清晰，输入时即可看到结果。
四则运算、括号和百分比：200 + 5% = 210
科学计算按键：√、x²、xʸ、1/x 和 π
输入时实时显示结果
保存最近 100 条历史记录：点按可再次使用，长按可复制结果
浅色与深色模式，以及多种主题颜色
数字按所在地区的格式显示
可选的按键振动
没有网络也能计算
计算过程中不会弹出广告。只有当您选择观看广告来解锁额外的主题颜色时，才会显示广告。您也可以通过可选的购买来支持本项目。
功能|广告与购买
应用现已支持 20 种语言。|可在 Android 设置中选择应用语言（Android 13 及更高版本）。|小屏幕上的菜单文字不再被截断。|计算更准确：1 ÷ 3 × 3 现在正好等于 1。
边输入边看结果|常用科学计算按键|随时调用历史记录|夜间使用更舒适|选择您喜欢的颜色'''
T['zh-TW'] = '''計算機：歷史記錄與主題
計算時無廣告。提供科學計算按鍵、歷史記錄、深色模式和色彩主題。
適合日常使用的簡潔計算機。按鍵大、數字清楚，輸入時就能看到結果。
四則運算、括號和百分比：200 + 5% = 210
科學計算按鍵：√、x²、xʸ、1/x 和 π
輸入時即時顯示結果
保留最近 100 筆歷史記錄：輕觸可再次使用，長按可複製結果
淺色與深色模式，以及多種色彩主題
數字依照所在地區的格式顯示
可選用的按鍵震動
沒有網路也能計算
計算過程中不會跳出廣告。只有在您選擇觀看廣告來解鎖額外的色彩主題時，才會顯示廣告。您也可以透過選擇性購買來支持這個專案。
功能|廣告與購買
應用程式現在支援 20 種語言。|可在 Android 設定中選擇應用程式語言（Android 13 以上版本）。|小螢幕上的選單文字不再被截斷。|計算更準確：1 ÷ 3 × 3 現在正好等於 1。
邊輸入邊看結果|常用科學計算按鍵|隨時取用歷史記錄|夜間使用更舒適|選擇您喜歡的顏色'''
T['zh-HK'] = T['zh-TW']
T['hi-IN'] = '''कैलकुलेटर: इतिहास और थीम
हिसाब करते समय विज्ञापन नहीं। साइंटिफ़िक बटन, इतिहास, डार्क मोड, रंग थीम।
रोज़ के हिसाब के लिए एक सरल कैलकुलेटर। बड़े बटन, साफ़ अंक और लिखते समय ही दिखता नतीजा।
जोड़, घटाव, गुणा, भाग, कोष्ठक और प्रतिशत: 200 + 5% = 210
साइंटिफ़िक बटन: √, x², xʸ, 1/x और π
लिखते समय ही नतीजा दिखता है
पिछले 100 हिसाब का इतिहास: टैप करके दोबारा इस्तेमाल करें, दबाकर रखें और कॉपी करें
लाइट और डार्क मोड, साथ में रंग थीम
अंक आपके क्षेत्र के फ़ॉर्मैट में दिखते हैं
चाहें तो बटन कंपन चालू करें
इंटरनेट के बिना भी हिसाब करता है
हिसाब के बीच में कोई विज्ञापन नहीं आता। विज्ञापन तभी दिखता है जब आप कोई अतिरिक्त रंग थीम अनलॉक करने के लिए उसे देखना चुनें। चाहें तो वैकल्पिक खरीदारी से प्रोजेक्ट को सपोर्ट कर सकते हैं।
सुविधाएँ|विज्ञापन और खरीदारी
ऐप अब 20 भाषाओं में उपलब्ध है।|Android सेटिंग्स में ऐप की भाषा चुनी जा सकती है (Android 13 और उसके बाद)।|छोटी स्क्रीन पर मेन्यू के शब्द अब नहीं कटते।|नतीजे और सटीक: 1 ÷ 3 × 3 अब ठीक 1 आता है।
लिखते ही नतीजा देखें|साइंटिफ़िक बटन हमेशा पास|पुराने हिसाब दोबारा इस्तेमाल करें|रात में आँखों को आराम|अपना रंग चुनें'''
T['ar'] = '''الآلة الحاسبة: سجل ومظاهر
لا إعلانات أثناء الحساب. أزرار علمية وسجل للعمليات ومظهر داكن ومظاهر ألوان.
آلة حاسبة بسيطة للحسابات اليومية. أزرار كبيرة وأرقام واضحة، والنتيجة أمامك أثناء الكتابة.
العمليات الأساسية والأقواس والنسبة المئوية
أزرار علمية: الجذر التربيعي والتربيع والأس والمقلوب وπ
تظهر النتيجة أثناء الكتابة
سجل لآخر 100 عملية: اضغط لإعادة الاستخدام، واضغط مطولًا للنسخ
مظهر فاتح ومظهر داكن ومظاهر ألوان
تُعرض الأرقام بتنسيق منطقتك
اهتزاز اختياري للأزرار
تعمل الحسابات بدون إنترنت
لا تقاطع الإعلانات حساباتك. لا يظهر إعلان إلا إذا اخترت مشاهدته لفتح مظهر ألوان إضافي. ويمكن دعم المشروع بعملية شراء اختيارية.
المزايا|الإعلانات وعمليات الشراء
يتوفر التطبيق الآن بـ 20 لغة.|يمكن اختيار لغة التطبيق من إعدادات Android (الإصدار 13 والأحدث).|لم تعد نصوص القائمة تُقتطع على الشاشات الصغيرة.|نتائج أدق في العمليات التي تجمع القسمة والضرب.
النتيجة أثناء الكتابة|أزرار علمية في متناولك|سجل يعيد استخدام عملياتك|مظهر داكن مريح ليلًا|اختر لونك'''
T['fr-FR'] = '''Calculatrice : historique
Sans pub pendant vos calculs. Touches scientifiques, historique, mode sombre.
Une calculatrice simple pour les calculs du quotidien. De grandes touches, des chiffres lisibles et le résultat sous vos yeux pendant la saisie.
Opérations de base, parenthèses et pourcentages : 200 + 5 % = 210
Touches scientifiques : √, x², xʸ, 1/x et π
Le résultat s’affiche pendant la saisie
Historique des 100 derniers calculs : touchez pour réutiliser, appuyez longuement pour copier
Modes clair et sombre, et thèmes de couleur
Les nombres suivent le format de votre région
Vibration des touches en option
Calcule sans connexion Internet
Aucune annonce n’interrompt vos calculs. Une annonce ne s’affiche que si vous choisissez de la regarder pour débloquer un thème de couleur supplémentaire. Un achat facultatif permet de soutenir le projet.
FONCTIONS|ANNONCES ET ACHATS
L’application est désormais disponible en 20 langues.|Vous pouvez choisir la langue de l’application dans les paramètres Android (Android 13 et versions ultérieures).|Les textes du menu ne sont plus coupés sur les petits écrans.|Résultats plus précis : 1 ÷ 3 × 3 donne maintenant exactement 1.
Le résultat pendant la saisie|Les touches scientifiques à portée|Réutilisez vos calculs|Un mode sombre pour le soir|Choisissez votre couleur'''
T['bn-BD'] = '''ক্যালকুলেটর: হিস্ট্রি ও থিম
হিসাবের সময় বিজ্ঞাপন নেই। সায়েন্টিফিক বোতাম, হিস্ট্রি, ডার্ক মোড ও থিম।
প্রতিদিনের হিসাবের জন্য একটি সহজ ক্যালকুলেটর। বড় বোতাম, স্পষ্ট সংখ্যা, আর লেখার সময়ই ফলাফল।
যোগ, বিয়োগ, গুণ, ভাগ, বন্ধনী ও শতাংশ: 200 + 5% = 210
সায়েন্টিফিক বোতাম: √, x², xʸ, 1/x ও π
লেখার সময়ই ফলাফল দেখা যায়
শেষ 100টি হিসাবের হিস্ট্রি: ট্যাপ করে আবার ব্যবহার করুন, চেপে ধরে কপি করুন
লাইট ও ডার্ক মোড, সঙ্গে রঙের থিম
সংখ্যা আপনার অঞ্চলের নিয়মে দেখানো হয়
চাইলে বোতামের কম্পন চালু করা যায়
ইন্টারনেট ছাড়াই হিসাব করে
হিসাবের মাঝে কোনো বিজ্ঞাপন আসে না। বাড়তি রঙের থিম আনলক করতে আপনি নিজে দেখতে চাইলেই কেবল বিজ্ঞাপন দেখানো হয়। চাইলে ঐচ্ছিক কেনাকাটার মাধ্যমে প্রকল্পে সহযোগিতা করতে পারেন।
সুবিধা|বিজ্ঞাপন ও কেনাকাটা
অ্যাপটি এখন 20টি ভাষায় পাওয়া যাচ্ছে।|Android সেটিংস থেকে অ্যাপের ভাষা বেছে নেওয়া যায় (Android 13 ও পরের সংস্করণ)।|ছোট স্ক্রিনে মেনুর লেখা আর কেটে যায় না।|আরও নির্ভুল ফলাফল: 1 ÷ 3 × 3 এখন ঠিক 1 হয়।
লেখার সময়ই ফলাফল|হাতের কাছে সায়েন্টিফিক বোতাম|আগের হিসাব আবার ব্যবহার করুন|রাতে চোখের আরাম|পছন্দের রং বেছে নিন'''
T['pt-BR'] = '''Calculadora: histórico e temas
Sem anúncios durante os cálculos. Teclas científicas, histórico, modo escuro.
Uma calculadora simples para as contas do dia a dia. Teclas grandes, números fáceis de ler e o resultado à vista enquanto você digita.
Operações básicas, parênteses e porcentagem: 200 + 5% = 210
Teclas científicas: √, x², xʸ, 1/x e π
O resultado aparece enquanto você digita
Histórico dos últimos 100 cálculos: toque para reutilizar, mantenha pressionado para copiar
Modo claro e escuro, além de temas de cores
Os números seguem o formato da sua região
Vibração das teclas opcional
Calcula sem conexão com a internet
Nenhum anúncio interrompe seus cálculos. Um anúncio só aparece se você escolher assistir para desbloquear um tema de cor extra. Uma compra opcional permite apoiar o projeto.
RECURSOS|ANÚNCIOS E COMPRAS
O app agora está disponível em 20 idiomas.|Você pode escolher o idioma do app nas configurações do Android (Android 13 ou mais recente).|Os textos do menu não são mais cortados em telas pequenas.|Resultados mais precisos: 1 ÷ 3 × 3 agora dá exatamente 1.
O resultado enquanto você digita|Teclas científicas à mão|Reutilize cálculos anteriores|Modo escuro para a noite|Escolha sua cor'''
T['id'] = '''Kalkulator: Riwayat & Tema
Tanpa iklan saat menghitung. Tombol ilmiah, riwayat, mode gelap, tema warna.
Kalkulator sederhana untuk hitungan sehari-hari. Tombol besar, angka mudah dibaca, dan hasil langsung terlihat saat Anda mengetik.
Operasi dasar, tanda kurung, dan persen: 200 + 5% = 210
Tombol ilmiah: √, x², xʸ, 1/x, dan π
Hasil muncul saat Anda mengetik
Riwayat 100 hitungan terakhir: ketuk untuk memakai lagi, tekan lama untuk menyalin
Mode terang dan gelap, serta tema warna
Angka mengikuti format wilayah Anda
Getaran tombol opsional
Tetap bisa menghitung tanpa internet
Tidak ada iklan yang menyela hitungan Anda. Iklan hanya tampil jika Anda memilih menontonnya untuk membuka tema warna tambahan. Pembelian opsional tersedia untuk mendukung proyek ini.
FITUR|IKLAN DAN PEMBELIAN
Aplikasi kini tersedia dalam 20 bahasa.|Bahasa aplikasi bisa dipilih di setelan Android (Android 13 dan yang lebih baru).|Teks menu tidak lagi terpotong di layar kecil.|Hasil lebih akurat: 1 ÷ 3 × 3 kini tepat 1.
Lihat hasil saat mengetik|Tombol ilmiah siap pakai|Pakai lagi hitungan lama|Nyaman di mata saat malam|Pilih warna Anda'''
T['ur'] = '''کیلکولیٹر: ہسٹری اور تھیمز
حساب کے دوران کوئی اشتہار نہیں۔ سائنسی بٹن، ہسٹری، ڈارک موڈ، رنگین تھیمز۔
روزمرہ حساب کے لیے ایک سادہ کیلکولیٹر۔ بڑے بٹن، صاف ہندسے، اور لکھتے ہی نتیجہ سامنے۔
جمع، تفریق، ضرب، تقسیم، قوسین اور فیصد
سائنسی بٹن: جذر، مربع، قوت، معکوس اور π
لکھتے وقت ہی نتیجہ نظر آتا ہے
آخری 100 حسابات کی ہسٹری: دوبارہ استعمال کے لیے ٹیپ کریں، کاپی کے لیے دبا کر رکھیں
لائٹ اور ڈارک موڈ، ساتھ میں رنگین تھیمز
اعداد آپ کے علاقے کے انداز میں دکھائے جاتے ہیں
بٹنوں کی وائبریشن اختیاری ہے
انٹرنیٹ کے بغیر بھی حساب کرتا ہے
حساب کے دوران کوئی اشتہار نہیں آتا۔ اشتہار صرف تب دکھایا جاتا ہے جب آپ اضافی رنگین تھیم اَن لاک کرنے کے لیے خود اسے دیکھنا چاہیں۔ اختیاری خریداری کے ذریعے پروجیکٹ سے تعاون کیا جا سکتا ہے۔
خصوصیات|اشتہارات اور خریداری
ایپ اب 20 زبانوں میں دستیاب ہے۔|ایپ کی زبان Android کی ترتیبات سے منتخب کی جا سکتی ہے (Android 13 اور بعد کے ورژن)۔|چھوٹی اسکرین پر مینو کے الفاظ اب نہیں کٹتے۔|تقسیم اور ضرب والے حسابات کے نتائج اب زیادہ درست ہیں۔
لکھتے ہی نتیجہ دیکھیں|سائنسی بٹن ہر وقت سامنے|پرانے حسابات دوبارہ استعمال کریں|رات میں آنکھوں کو آرام|اپنا رنگ چنیں'''
T['ru-RU'] = '''Калькулятор: история и темы
Без рекламы во время расчётов. Научные клавиши, история, тёмный режим, темы.
Простой калькулятор для повседневных расчётов. Крупные клавиши, чёткие цифры и результат прямо во время ввода.
Основные действия, скобки и проценты: 200 + 5 % = 210
Научные клавиши: √, x², xʸ, 1/x и π
Результат виден во время ввода
История последних 100 расчётов: нажмите, чтобы использовать снова, удерживайте, чтобы скопировать
Светлый и тёмный режимы, цветовые темы
Числа отображаются в формате вашего региона
Вибрация клавиш по желанию
Считает без подключения к интернету
Реклама не прерывает расчёты. Она показывается, только если вы сами решите посмотреть её, чтобы открыть дополнительную цветовую тему. Проект можно поддержать необязательной покупкой.
ВОЗМОЖНОСТИ|РЕКЛАМА И ПОКУПКИ
Приложение теперь доступно на 20 языках.|Язык приложения можно выбрать в настройках Android (Android 13 и новее).|Текст меню больше не обрезается на маленьких экранах.|Более точные результаты: 1 ÷ 3 × 3 теперь ровно 1.
Результат во время ввода|Научные клавиши под рукой|Возвращайтесь к расчётам|Тёмный режим для вечера|Выберите свой цвет'''
T['de-DE'] = '''Taschenrechner: Verlauf & Stil
Keine Werbung beim Rechnen. Wissenschaftstasten, Verlauf, Dunkelmodus.
Ein übersichtlicher Taschenrechner für den Alltag. Große Tasten, gut lesbare Zahlen und das Ergebnis schon beim Tippen.
Grundrechenarten, Klammern und Prozent: 200 + 5 % = 210
Wissenschaftliche Tasten: √, x², xʸ, 1/x und π
Das Ergebnis erscheint schon beim Tippen
Verlauf der letzten 100 Rechnungen: antippen zum Wiederverwenden, gedrückt halten zum Kopieren
Heller und dunkler Modus sowie Farbdesigns
Zahlen im Format deiner Region
Tastenvibration nach Wunsch
Rechnet ohne Internetverbindung
Keine Werbung unterbricht deine Rechnungen. Werbung erscheint nur, wenn du sie selbst ansehen möchtest, um ein weiteres Farbdesign freizuschalten. Mit einem freiwilligen Kauf kannst du das Projekt unterstützen.
FUNKTIONEN|WERBUNG UND KÄUFE
Die App ist jetzt in 20 Sprachen verfügbar.|Die Sprache der App lässt sich in den Android-Einstellungen wählen (ab Android 13).|Menütexte werden auf kleinen Bildschirmen nicht mehr abgeschnitten.|Genauere Ergebnisse: 1 ÷ 3 × 3 ergibt jetzt genau 1.
Das Ergebnis schon beim Tippen|Wissenschaftliche Tasten griffbereit|Rechnungen wiederverwenden|Angenehm für die Augen am Abend|Wähle deine Farbe'''
T['ja-JP'] = '''電卓：履歴とカラーテーマ
計算中に広告は出ません。関数キー、計算履歴、ダークモード、カラーテーマを搭載。
毎日の計算に使える、シンプルな電卓です。大きなキーと読みやすい数字で、入力しながら結果を確認できます。
四則演算、かっこ、パーセント：200 + 5% = 210
関数キー：√、x²、xʸ、1/x、π
入力中に結果を表示
直近100件の計算履歴：タップで再利用、長押しでコピー
ライトモードとダークモード、カラーテーマ
お住まいの地域の形式で数字を表示
キーの振動はオン・オフを選択可能
インターネットに接続していなくても計算可能
計算中に広告が割り込むことはありません。広告が表示されるのは、追加のカラーテーマを使うために広告を見ることを選んだ場合だけです。任意の購入でプロジェクトを支援することもできます。
主な機能|広告と購入について
20の言語に対応しました。|Android の設定でアプリの言語を選べるようになりました（Android 13以降）。|小さい画面でメニューの文字が切れないようにしました。|計算の精度を改善しました。1 ÷ 3 × 3 がちょうど 1 になります。
入力しながら結果を確認|よく使う関数キー|履歴からすぐに再利用|夜も見やすいダークモード|好きな色を選べる'''
T['vi'] = '''Máy tính: Lịch sử & Chủ đề
Không quảng cáo khi tính toán. Phím khoa học, lịch sử, chế độ tối, chủ đề màu.
Máy tính đơn giản cho các phép tính hằng ngày. Phím lớn, số dễ đọc và kết quả hiện ngay khi bạn nhập.
Phép tính cơ bản, dấu ngoặc và phần trăm: 200 + 5% = 210
Phím khoa học: √, x², xʸ, 1/x và π
Kết quả hiện ngay khi bạn nhập
Lịch sử 100 phép tính gần nhất: chạm để dùng lại, nhấn giữ để sao chép
Chế độ sáng và tối, cùng các chủ đề màu
Số hiển thị theo định dạng khu vực của bạn
Tùy chọn rung khi nhấn phím
Tính toán không cần Internet
Không có quảng cáo làm gián đoạn phép tính của bạn. Quảng cáo chỉ hiện khi bạn chọn xem để mở khóa thêm một chủ đề màu. Bạn có thể ủng hộ dự án bằng một giao dịch mua tùy chọn.
TÍNH NĂNG|QUẢNG CÁO VÀ GIAO DỊCH MUA
Ứng dụng nay đã có 20 ngôn ngữ.|Bạn có thể chọn ngôn ngữ của ứng dụng trong phần cài đặt Android (Android 13 trở lên).|Chữ trong menu không còn bị cắt trên màn hình nhỏ.|Kết quả chính xác hơn: 1 ÷ 3 × 3 giờ bằng đúng 1.
Xem kết quả ngay khi nhập|Phím khoa học trong tầm tay|Dùng lại phép tính cũ|Dịu mắt khi trời tối|Chọn màu bạn thích'''
T['ko-KR'] = '''계산기: 계산 기록과 색상 테마
계산 중 광고 없음. 공학용 키, 계산 기록, 어두운 모드, 색상 테마를 갖춘 계산기
매일 쓰기 좋은 간단한 계산기예요. 큼직한 키와 읽기 쉬운 숫자로, 입력하는 동안 바로 결과를 볼 수 있어요.
사칙연산, 괄호, 퍼센트: 200 + 5% = 210
공학용 키: √, x², xʸ, 1/x, π
입력하는 동안 결과 표시
최근 계산 100개 기록: 탭하면 다시 사용, 길게 누르면 복사
밝은 모드와 어두운 모드, 색상 테마
사용 지역 형식에 맞춘 숫자 표시
키 진동 선택 가능
인터넷 연결 없이도 계산 가능
계산 중에 광고가 끼어들지 않아요. 추가 색상 테마를 열기 위해 직접 광고 보기를 선택할 때만 광고가 나와요. 원하시면 선택 구매로 프로젝트를 후원할 수 있어요.
주요 기능|광고 및 구매
이제 20개 언어로 사용할 수 있어요.|Android 설정에서 앱 언어를 선택할 수 있어요(Android 13 이상).|작은 화면에서 메뉴 글자가 잘리지 않아요.|계산이 더 정확해졌어요. 1 ÷ 3 × 3의 결과가 정확히 1이에요.
입력하면서 결과 확인|자주 쓰는 공학용 키|지난 계산 다시 사용|밤에도 편안한 어두운 모드|원하는 색상 선택'''
T['it-IT'] = '''Calcolatrice: cronologia, temi
Niente annunci mentre calcoli. Tasti scientifici, cronologia, tema scuro.
Una calcolatrice semplice per i conti di ogni giorno. Tasti grandi, numeri leggibili e il risultato in vista mentre scrivi.
Operazioni di base, parentesi e percentuali: 200 + 5% = 210
Tasti scientifici: √, x², xʸ, 1/x e π
Il risultato appare mentre scrivi
Cronologia degli ultimi 100 calcoli: tocca per riutilizzare, tieni premuto per copiare
Tema chiaro e scuro, più temi colore
I numeri seguono il formato della tua regione
Vibrazione dei tasti facoltativa
Calcola senza connessione a Internet
Nessun annuncio interrompe i tuoi calcoli. Un annuncio compare solo se scegli di guardarlo per sbloccare un tema colore in più. Un acquisto facoltativo permette di sostenere il progetto.
FUNZIONI|ANNUNCI E ACQUISTI
L’app è ora disponibile in 20 lingue.|Puoi scegliere la lingua dell’app nelle impostazioni di Android (Android 13 e versioni successive).|I testi del menu non vengono più tagliati sugli schermi piccoli.|Risultati più precisi: 1 ÷ 3 × 3 ora dà esattamente 1.
Il risultato mentre scrivi|Tasti scientifici a portata di mano|Riutilizza i calcoli precedenti|Tema scuro per la sera|Scegli il tuo colore'''
T['th'] = '''เครื่องคิดเลข: ประวัติและธีม
ไม่มีโฆษณาขณะคำนวณ มีปุ่มวิทยาศาสตร์ ประวัติ โหมดมืด และธีมสี
เครื่องคิดเลขเรียบง่ายสำหรับการคำนวณในทุกวัน ปุ่มใหญ่ ตัวเลขอ่านง่าย และเห็นผลลัพธ์ทันทีขณะพิมพ์
บวก ลบ คูณ หาร วงเล็บ และเปอร์เซ็นต์: 200 + 5% = 210
ปุ่มวิทยาศาสตร์: √, x², xʸ, 1/x และ π
แสดงผลลัพธ์ขณะพิมพ์
ประวัติการคำนวณ 100 รายการล่าสุด แตะเพื่อใช้ซ้ำ กดค้างเพื่อคัดลอก
โหมดสว่างและโหมดมืด พร้อมธีมสี
แสดงตัวเลขตามรูปแบบของภูมิภาค
เลือกเปิดการสั่นเมื่อกดปุ่มได้
คำนวณได้โดยไม่ต้องใช้อินเทอร์เน็ต
ไม่มีโฆษณาคั่นระหว่างการคำนวณ โฆษณาจะแสดงเมื่อคุณเลือกดูเพื่อปลดล็อกธีมสีเพิ่มเติมเท่านั้น และสามารถสนับสนุนโปรเจกต์ได้ด้วยการซื้อแบบไม่บังคับ
คุณสมบัติ|โฆษณาและการซื้อ
แอปรองรับ 20 ภาษาแล้ว|เลือกภาษาของแอปได้ในการตั้งค่า Android (Android 13 ขึ้นไป)|ข้อความในเมนูไม่ถูกตัดบนหน้าจอขนาดเล็กแล้ว|ผลลัพธ์แม่นยำขึ้น: 1 ÷ 3 × 3 ได้ 1 พอดี
เห็นผลลัพธ์ขณะพิมพ์|ปุ่มวิทยาศาสตร์พร้อมใช้|นำการคำนวณเดิมมาใช้ซ้ำ|โหมดมืดสบายตา|เลือกสีที่ชอบ'''
T['pl-PL'] = '''Kalkulator: historia i motywy
Bez reklam podczas liczenia. Klawisze naukowe, historia, tryb ciemny, kolory.
Prosty kalkulator do codziennych obliczeń. Duże klawisze, czytelne cyfry i wynik widoczny już podczas wpisywania.
Podstawowe działania, nawiasy i procenty: 200 + 5% = 210
Klawisze naukowe: √, x², xʸ, 1/x i π
Wynik pojawia się podczas wpisywania
Historia ostatnich 100 obliczeń: dotknij, aby użyć ponownie, przytrzymaj, aby skopiować
Tryb jasny i ciemny oraz motywy kolorów
Liczby w formacie Twojego regionu
Opcjonalne wibracje klawiszy
Liczy bez połączenia z internetem
Reklamy nie przerywają obliczeń. Reklama pojawia się tylko wtedy, gdy zdecydujesz się ją obejrzeć, aby odblokować dodatkowy motyw kolorów. Projekt można wesprzeć opcjonalnym zakupem.
FUNKCJE|REKLAMY I ZAKUPY
Aplikacja jest teraz dostępna w 20 językach.|Język aplikacji można wybrać w ustawieniach Androida (Android 13 i nowszy).|Teksty w menu nie są już ucinane na małych ekranach.|Dokładniejsze wyniki: 1 ÷ 3 × 3 daje teraz dokładnie 1.
Wynik podczas wpisywania|Klawisze naukowe pod ręką|Użyj obliczeń ponownie|Tryb ciemny na wieczór|Wybierz swój kolor'''
cap, bad = {}, 0
for lang, t in T.items():
    l = t.split('\n')
    assert len(l) == 15, (lang, len(l))
    h, notes, caps = l[12].split('|'), l[13].split('|'), l[14].split('|')
    assert (len(h), len(notes), len(caps)) == (2, 4, 5), lang
    full = l[2] + '\n\n' + h[0] + '\n' + '\n'.join('• ' + x for x in l[3:11]) + '\n\n' + h[1] + '\n' + l[11]
    n = '\n'.join('• ' + x for x in notes)
    ok = len(l[0]) <= 30 and len(l[1]) <= 80 and len(full) <= 4000 and len(n) <= 500
    bad += not ok
    print(lang, len(l[0]), len(l[1]), len(full), len(n), '' if ok else '<<< SINIR')
    d = os.path.join(R, lang); os.makedirs(d, exist_ok=True)
    for name, text in (('title', l[0]), ('short_description', l[1]), ('full_description', full), ('release_notes', n)):
        io.open(os.path.join(d, name + '.txt'), 'w', encoding='utf-8', newline='\n').write(text)
    cap[lang] = {'title': l[0], 'captions': caps}
io.open(os.path.join(R, 'captions.json'), 'w', encoding='utf-8', newline='\n').write(json.dumps(cap, ensure_ascii=False, indent=1))
raise SystemExit(bad)
