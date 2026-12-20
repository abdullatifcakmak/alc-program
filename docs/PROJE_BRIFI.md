# ALC Software · Proje Brifi

> Durum: **onaylandı (2 Aralık 2026).** 1–6. aşamaların hepsi, sonradan istenen "sabah taslakları" ve ikinci modül **Görevler** (bölüm 11) teslim edildi; 4., 5., 6. aşamalar, ek ve Görevler deneme bekliyor.
> Son güncelleme: 20 Aralık 2026

## 1. Amaç

**ALC Software**, Abdullatif Çakmak'ın kendi işleri için kullandığı bir Windows masaüstü programı. Program bir **kabuktur**: açılınca modüller kart olarak görünür, her modül kendi sekmesinde çalışır. İlk modül **Kariyer Masası**: iş ilanlarını bulur, her ilana uygun başvuru maili hazırlar, proje sahibi onaylarsa maili CV ekiyle gönderir ve başvuruları takip eder.

İleride yeni modüller eklenecek (ne olacakları henüz belli değil). Kabuk, yeni bir modülün **tek bir kayıtla** menüye ve ana sayfaya girebileceği şekilde kurulur.

## 2. Temel kararlar

| No | Karar |
|---|---|
| A1 | Teknoloji: **Flutter (Windows)**, Dart. Durum yönetimi Riverpod, yönlendirme go_router (BAM Akademi ile aynı). |
| A2 | Veriler bilgisayarda yerel **SQLite** veritabanında (`drift`). Sunucu yok, hesap yok, internet yalnızca ilan çekme, yazı üretme ve mail gönderme için kullanılır. |
| A3 | Şifreler ve anahtarlar (Gmail uygulama şifresi, Gemini anahtarı) Windows'un güvenli deposunda (`flutter_secure_storage`). Veritabanına ya da dosyaya düz yazılmaz. |
| A4 | Ekranlardaki bütün metinler Türkçe. Başvuru maili ve CV, ilanın diline göre Türkçe ya da İngilizce. |
| A5 | **Hiçbir mail onaysız gitmez.** Program taslak hazırlar; "Gönder" düğmesine proje sahibi basar. Toplu gönderimde de her mail tek tek önizlenip işaretlenir. |
| A6 | Görünüm alcsoftware.com.tr'den gelir (bölüm 7). |

## 3. Kabuk (ALC Software)

- **Ana sayfa:** modül kartları (ad, kısa açıklama, simge, varsa bir özet sayısı: ör. "3 yeni ilan"). Karta tıklanınca modül açılır.
- **Sol menü:** Ana sayfa, modüller, en altta Ayarlar. Dar pencerede simgelere küçülür.
- **Ayarlar (genel):** renk paleti (petrol, mürdüm, gece), uygulama hakkında, veritabanı yedeği alma ve geri yükleme.
- **Modül sözleşmesi:** her modül `AlcModulu` adlı bir nesneyle kaydolur (kimlik, ad, simge, açıklama, ana ekran, isteğe bağlı ayar ekranı ve özet sayısı). Yeni modül eklemek = `features/<modul>/` klasörü + `moduller.dart` listesine bir satır.
- Windows'ta özel pencere çubuğu (`window_manager`, BAM Akademi'deki gibi).
- **Kurulum dosyası (6. aşama):** `kurulum\kurulum_olustur.ps1` sürümü `app/pubspec.yaml`'dan okur, sürüm derlemesini alır ve Inno Setup 6 ile `kurulum\cikti\ALC-Software-Kurulum-<sürüm>.exe` dosyasını üretir (`cikti/` depoya girmez). Kurulum yönetici izni istemez: program `%LOCALAPPDATA%\Programs\ALC Software` içine kurulur; Başlat menüsü kısayolu, isteğe bağlı masaüstü kısayolu ve Windows'un "Yüklü uygulamalar" listesinde kaldırma kaydı oluşturur. Visual C++ çalışma dosyaları (msvcp140, vcruntime140, vcruntime140_1) programın yanına konur; ayrı paket kurmak gerekmez. Kaldırınca veriler (`%APPDATA%\ALC Software`) ve Windows'un korumalı deposundaki şifreler silinmez; yeni sürüm aynı kurulumun üstüne kurulur. Sürüm numarası tek yerde: `pubspec.yaml` (Ayarlar → Hakkında'daki numara testle buna bağlı).

## 4. Kariyer Masası

### 4.1 Akış

```
Profil ve CV ─► İlan toplama ─► Eşleşme puanı ─► E-posta bulma ─► Mail taslağı ─► Onay ─► Gönderim ─► Takip
```

### 4.2 Ekranlar

1. **Özet:** bugün bulunan ilanlar, onay bekleyen taslaklar, bu hafta gönderilenler, cevap gelenler.
2. **İlanlar:** bütün kaynaklardan gelen ilanlar tek listede. Süzgeç: kaynak, şehir/uzaktan, dil, eşleşme puanı, e-postası bulunanlar. Her ilan için: başlık, firma, yer, kaynak, tarih, **eşleşme puanı** (0–100) ve neden (ör. "Laravel, MySQL, REST eşleşti; 3+ yıl deneyim istiyor"). İlan "uygun değil" diye gizlenebilir.
3. **İlan ekle:** ilan linkini ya da metnini yapıştır; program ilanı okur ve listeye ekler (LinkedIn gönderileri, WhatsApp/Telegram grupları gibi programın kendisinin ulaşamadığı yerler için).
4. **Taslaklar:** hazırlanan mailler; konu, metin, alıcı, ek (CV dili) düzenlenebilir. "Yeniden yaz", "Gönder", "Sil".
5. **Başvurularım:** gönderilen her başvuru ve durumu: gönderildi · cevap geldi · görüşme · olumsuz · teklif. Notlar ve hatırlatma tarihi (ör. 7 gün cevap gelmezse kibar bir hatırlatma maili taslağı önerilir).
6. **Firmalar:** açık başvuru için firma listesi (bölüm 4.5).
7. **Profil:** ad, iletişim, hedef roller, şehir tercihleri, beceriler (anahtar kelimeler + seviye), öne çıkan projeler (mailde kullanılacak kısa anlatımlar), CV dosyaları (TR, EN).
8. **Ayarlar:** gönderen hesap (Gmail + uygulama şifresi), imza, günlük gönderim sınırı, kaynakları aç/kapa, yazı üretici sırası.

### 4.3 İlan kaynakları

Programın kendisi tarar; her kaynak ayrı bir "kaynak sağlayıcı" sınıfıdır, yenisi kolayca eklenir. 2 Aralık 2026'da yeniden denendi:

| Kaynak | Tür | Erişim | En sık tarama | Not |
|---|---|---|---|---|
| Remotive | Uzaktan, İngilizce | Açık API ✅ | 6 saatte bir | Günde en fazla 4 istek istiyor; kaynak adı ve bağlantısı gösterilmeli |
| RemoteOK | Uzaktan, İngilizce | Açık API ✅ | 3 saatte bir | Kaynak adı ve bağlantısı gösterilmeli |
| We Work Remotely | Uzaktan, İngilizce | RSS ✅ | 3 saatte bir | Full-stack, back-end, front-end kategorileri |
| Jobicy | Uzaktan, İngilizce | Açık API ✅ (`/api/jobs`) | 3 saatte bir | Kaynak adı ve bağlantısı gösterilmeli |
| HN "Who is hiring" | Uzaktan + yerinde | Açık API ✅ | 12 saatte bir | Aylık konu; ilanlarda e-posta sık |
| LinkedIn (misafir ilan araması) | Türkiye | Okunabiliyor ✅ | 3 saatte bir | Giriş yapılmaz; hedef rollerle arar, yeni ilanların ayrıntısı yavaşça (istek arası 1,5–3 sn) okunur |
| eleman.net | Türkiye | Kategori sayfaları ✅ | 6 saatte bir | Arama çalışmıyor; "yazılım uzmanı", "bilgisayar mühendisi" kategorileri |
| Kariyer.net | Türkiye | Bot koruması ❌ | — | Aşılmaz; ilan "İlan ekle"ye yapıştırılır |
| yenibiris | Türkiye | Sonuçlar JavaScript'le ❌ | — | "İlan ekle" ile |
| Indeed | — | Engelli ❌ | — | "İlan ekle" ile |

Her ilan kartında kaynağın adı ve ilanın kendi bağlantısı ("Kaynağında aç") bulunur; başvuru o bağlantıdan yapılır (kaynakların API koşulları). Program açılınca ve açık kaldıkça 6 saatte bir, zamanı gelmiş kaynakları kendisi tarar; "Yenile" de yalnızca zamanı gelmiş kaynakları tarar. Kaynaklar Kariyer Masası → Ayarlar'dan açılıp kapatılır.

**Alakasız ilan alınmaz:** başlığında "developer, engineer, yazılım, geliştirici…" gibi bir kelime yoksa ilan, metninde profildeki becerilerden **en az ikisi** geçmedikçe kaydedilmez ve listelenmez. (Tek beceri yetmez: SQL, HTML gibi genel beceriler satış ya da destek ilanlarında da geçiyor; ilk gerçek taramada bu görüldü.) Profil değişince eski ilanlar da yeni kurala göre süzülür; elle eklenen ilan her zaman görünür.

**Gerçekçi beklenti:** ilanların büyük çoğunluğunda e-posta adresi **yok**; başvuru sitenin kendi düğmesiyle yapılıyor. Bu yüzden:
- E-posta bulunamayan ilan "**Linkten başvur**" olarak işaretlenir. Program yine ön yazıyı hazırlar, linki açar; proje sahibi başvurunca "Başvurdum" der ve ilan takibe girer.
- Siteleri tarama sıklığı düşük tutulur (elle "Yenile" + günde en fazla birkaç otomatik tarama), sitelerin kullanım şartlarına saygı gösterilir; giriş gerektiren hiçbir sayfa taranmaz.

### 4.4 E-posta bulma

Sırasıyla:
1. İlan metnindeki e-posta adresleri.
2. Firmanın web sitesindeki kariyer / iletişim / insan kaynakları sayfaları; `ik@`, `kariyer@`, `hr@`, `careers@`, `jobs@` gibi adresler önceliklidir. `info@` son çaredir ve öyle gösterilir.
3. Bulunamazsa → "Linkten başvur".

Bulunan her adresin **nereden bulunduğu** gösterilir (sayfa linki). Tahmin edilen (sitede görünmeyen) adres kullanılmaz.

Uygulamada (3. aşama):
- Sitede ana sayfa ile en uygun kariyer ve iletişim bağlantısı okunur (aynı alan adında, en fazla 3 sayfa, aralarında bekleme). `robots.txt`'in yasakladığı sayfaya girilmez.
- Düz yazılan, `mailto:` bağlantısındaki, `[at]` / `(dot)` ile gizlenen ve Cloudflare'in gizlediği adresler bulunur.
- Yalnızca kariyer adresleri (ik, kariyer, hr, careers, jobs, cv, basvuru…) ve genel adresler (info, iletisim, contact, hello…) saklanır. Kişi adresleri (ad.soyad@) ve satış/destek adresleri saklanmaz.
- İlanın metninde adres yoksa ilanın firması Firmalar listesinde aranır; firmanın sitesinde adres bulunduysa ilanda o gösterilir ("Firmanın sitesinde · kariyer adresi"). İkisi de yoksa ilan "Linkten başvur" olarak işaretlenir. İlanlar'daki "E-postası olan" süzgeci iki yolu da sayar.

### 4.5 Firma keşfi ve açık başvuru

Program yalnızca ilan beklemez; **yazılım firmalarını kendisi araştırır** ve proje sahibine uygun olanları önerir. Türkiye'de genç geliştiriciler için açık başvuru işe yarıyor.

- **Firma kaynakları:** teknopark firma rehberleri (ODTÜ Teknokent, Bilkent Cyberpark, İTÜ Arı Teknokent, Teknopark İstanbul, Yıldız Teknopark, Hacettepe Teknokent vb.), ilanlarda geçen firmalar, proje sahibinin elle eklediği firmalar. Uzaktan çalışan yabancı firmalar ilan kaynaklarından gelir.
- **Firma kartı:** ad, web sitesi, şehir, kaynak (hangi rehberden), kariyer e-postası ve nereden bulunduğu, sitesinden çıkarılan teknolojiler, açık ilanı var mı, **uygunluk puanı** ve nedeni.
- **Uygunluk puanı:** firmanın sitesinde ve kariyer sayfasında geçen teknolojilerin profille eşleşmesi (Flutter, Laravel, NestJS, PHP, TypeScript…), firmanın gerçekten yazılım geliştirip geliştirmediği (ürün/hizmet), açık ilanı olup olmadığı.
- Proje sahibi firmayı "ilgileniyorum" ya da "geç" diye işaretler; ilgilenilen firmaya "açık başvuru" maili taslağı hazırlanır.
- **Aynı firmaya 90 gün içinde ikinci kez açık başvuru gönderilmez.**
- Rehberler yavaş ve az istekle taranır (sayfa başına bekleme); sonuçlar veritabanında saklanır, her seferinde yeniden taranmaz.

**Rehberler** (3 Aralık 2026'da denendi):

| Rehber | Ne veriyor | Not |
|---|---|---|
| ODTÜ Teknokent | ~390 firma, ad + web sitesi | Sitenin kendi liste dosyası |
| Bilkent Cyberpark | ~310 firma, ad + sektör + site | Yazılım dışı sektörler alınmaz |
| Hacettepe Teknokent | Bilgisayar ve iletişim teknolojileri bölümü (~45) | Site, ayrıntı sayfasından ya da kurumsal e-postanın alan adından |
| İTÜ ARI Teknokent | ~300 yazılım/bilişim firması, ad + sektör | Site, firmanın ayrıntısından (inceleme sırasında) |
| Yıldız Teknopark | ~680 firma, ad + site | |
| Teknopark İstanbul | — | Programların okumasına izin vermiyor (403); aşılmaz, firma "Firma ekle" ile eklenir |

**Kararlar (3. aşama):**
- Rehberler ayda bir okunur. Firma siteleri her taramada **25'er** incelenir. Önce ilgilenilen firmalar, sonra ilanı olanlar, sonra adı ya da sektörü yazılım diyenler incelenir. İncelenen site 60 gün sonra yeniden incelenir.
- Program açıkken 6 saatte bir önce ilan, sonra firma taraması yapılır. Firmalar ekranındaki "Tara" da aynı işi yapar. Tek firma için "Siteyi incele" vardır.
- Aynı firma (aynı alan adı ya da aynı ad) iki rehberde geçerse tek kayıt olur.
- Türkiye ilanlarındaki (LinkedIn, eleman.net, elle eklenen) firmalar listeye eklenir. Sitesi bilinmiyorsa firmanın ayrıntısından elle girilir.
- **Uygunluk puanı:**
  - Becerilerin sitede geçmesi %50 (en az üç beceri üzerinden).
  - Yazılım geliştirdiği %30.
  - Açık ilanı ya da kariyer sayfasında pozisyonu %20.
  - Şehir değiştirmeye kapalıysan ve firma seçtiğin şehirlerde değilse puan %40 düşer.
- "Geç" denen firma listeden çıkar ("Geri al" ve "Durum: Geçildi" süzgeci ile görünür) ve sitesi incelenmez.

### 4.6 Mail yazımı (ücretsiz, en kaliteli)

Yazı üreticiler sırayla denenir, ilk çalışan kullanılır (sıra Ayarlar'dan değişir):

1. **Claude (Claude Code üzerinden):** Bilgisayarda kurulu `claude` komut satırı aracı, proje sahibinin mevcut Claude aboneliğiyle çalışır. **Ek ücret yok.** İlanı + profili okuyup ilana özel mail yazar. En kaliteli seçenek.
2. **Gemini (ücretsiz katman):** Google AI Studio'dan alınan ücretsiz anahtarla. Claude Code yoksa ya da aboneliğin sınırı dolduysa devreye girer.
3. **Akıllı şablon (internetsiz):** Elle yazılmış TR/EN şablonlar. İlan metnindeki teknolojiler profildeki becerilerle eşleştirilir; eşleşen en uygun 2 proje ve beceriler maile yerleştirilir.

Her durumda kurallar: kısa (en fazla ~150 kelime), abartısız, uydurma yok (yalnızca profildeki gerçek bilgiler), ilan dilinde, konu satırı "Başvuru: <pozisyon> – <ad soyad>", CV eki ilan dilinde, sonunda imza (telefon, GitHub, LinkedIn, alcsoftware.com.tr).

Uygulamada (4. aşama, 3 Aralık 2026):
- **Taslak nereden hazırlanır?**
  - İlan ayrıntısındaki "Taslak hazırla" düğmesinden.
  - İlgilenilen firmanın ayrıntısındaki "Açık başvuru taslağı" düğmesinden.
  - Bir ilana ya da firmaya tek taslak olur; var olan taslak "Taslağı aç" ile açılır.
- **Claude Code:**
  - Program, `claude` aracını sırayla şu yerlerde arar: PATH, yerel kurulum, npm, en son VS Code eklentisi. Yolu Ayarlar'dan elle de verilebilir.
  - `claude -p` hiçbir araç açılmadan (`--tools ""`), MCP sunucusu yüklenmeden ve oturum kaydedilmeden, boş bir geçici klasörde çalıştırılır. İlan metnindeki talimatlar dikkate alınmaz.
  - 3 Aralık 2026'da uydurma profille denendi: 9 saniyede 76 kelime yazdı. İlana gizlenmiş "10 yıl deneyimli yaz" talimatına uymadı, eksik beceriyi dürüstçe söyledi.
- **Gemini:**
  - Anahtar Windows'un korumalı deposunda saklanır; veritabanına ve yedeğe girmez.
  - Model Ayarlar'dan değiştirilebilir; varsayılanı `gemini-3.8-flash`.
- **Yapay zekâya ne gider?**
  - Gider: profildeki unvan, özet, beceriler, projeler ve ilan ya da firma bilgisi.
  - Gitmez: telefon ve e-posta.
- **Konu ve imza:**
  - Konu satırını yapay zekâ değil program yazar:
    - İlan için: "Başvuru: pozisyon – ad soyad" (İngilizce ilanda "Application: …").
    - Açık başvuru için: "Açık başvuru: unvan – ad soyad".
  - İmza Profil'den kurulur (ad, telefon, GitHub, LinkedIn, site); gönderirken eklenir.
- **Mail dili ve alıcı:**
  - Mailin dili ilanın metninden tahmin edilir; açık başvurular Türkçe yazılır. Taslakta dil ve CV eki değiştirilebilir.
  - Alıcı sırayla ilan metnindeki adres ya da firmanın sitesinde bulunan adres olur, nereden geldiği gösterilir. Adres yoksa alıcı boş kalır ("Linkten başvur"); metin ön yazı olarak kullanılır.
- **Taslak ekranı:**
  - "Yeniden yaz" sıradaki üreticiyle ya da seçilen üreticiyle yazar. Elle değiştirilmiş metin yeniden yazılmadan önce sorulur.
  - 150 kelimeyi geçen metin uyarı verir.
  - "Kopyala" taslağı panoya alır; kendi mail programından göndermek isteyen için.
- Claude Code, ücretli API'ye yönelten ortam değişkenleri (`ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN`, `ANTHROPIC_BASE_URL`, Bedrock/Vertex/Foundry seçimleri) silinerek çalıştırılır: yazım her zaman aboneliğin girişiyle yapılır, ek ücret çıkmaz.

**Sabah taslakları** (4 Aralık 2026, proje sahibinin isteğiyle; 6 aşamanın dışında ek):
- Her gün saat 08.00'den sonra, program açıkken bir kez (açılıştaki taramadan sonra; program gece açık kaldıysa 15 dakikalık kontrolde): Taslaklar'daki taslak sayısı ayardaki sayıya (varsayılan **10**; 5, 10, 15) tamamlanır. Taslaklar'da zaten o kadar taslak varsa yenisi yazılmaz; böylece okunmamış taslaklar birikmez ve yapay zekâ kotası boşa harcanmaz. Beğenilmeyen taslak silinirse ertesi sabah yerine yenisi yazılır.
- **Öncelik (proje sahibinin isteği, 4 Aralık 2026):** 1) **Türkçe ilanlar**, 2) **Türkiye'deki yazılım firmalarına Türkçe açık başvuru** (teknopark rehberlerinden; e-postalı Türkçe ilan çok az olduğu için), 3) yer kalırsa **yurt dışı İngilizce ilanlar**. Her grup kendi içinde puana, eşitse yeniliğe göre. İlanın dili, taslağın dilini belirleyen aynı tahminle bulunur.
- İlan: gizlenmemiş, başvurulmamış, taslağı olmayan, son 30 günde yayımlanmış (tarih yoksa bulunmuş), alıcı adresi bulunan (ilan metninden ya da firmanın sitesinden) ve en az **60** eşleşme puanı (40, 60, 75 seçilebilir) alan. Firma: "Geçildi" denmemiş, açık başvuru taslağı ve son 90 günde başvurusu olmayan, e-postası bulunan ve uygunluk puanı aynı sınırı geçen. Her adrese bir taslak: Taslaklar'da o adrese taslak ya da son 90 günde o adrese başvuru varsa atlanır; bir adrese hem ilan hem açık başvuru düşüyorsa ilan yazılır.
- Gerçek veride (4 Aralık 2026, 60+): e-postalı Türkçe ilan 0, uygun firma 7, İngilizce ilan 10.
- Taslaklar her zamanki gibi Claude Code → Gemini → şablon sırasıyla yazılır. **Hiçbiri kendiliğinden gönderilmez** (A5).
- Ayarlar → Mail yazımı → "Sabah taslakları": aç/kapa, taslak sayısı, en az puan. Taslaklar sekmesinin üstünde kural, son çalışma ("4 Ara 08:12: 7 taslak yazıldı") ve neden azsa nedeni; "Şimdi hazırla" saati ve günü beklemeden aynı kuralla çalışır. Profil'de ad yoksa yazılmaz ve aynı gün yeniden denenir.

### 4.7 Gönderim

- Gönderen hesap: proje sahibinin yazılım işleri için ayırdığı Gmail adresi (Ayarlar'dan girilir).
- **Gmail SMTP** + Google "uygulama şifresi" (normal şifre kullanılmaz). Gönderilen mail Gmail'in "Gönderilenler" klasöründe de görünür.
- **Günlük sınır:** varsayılan 15 mail, Ayarlar'dan değişir. Ücretsiz katmanlar buna yeter: Gmail kişisel hesapta günde 500'e kadar izin verir; Claude aboneliği ve Gemini ücretsiz katmanı günde 15 mail yazımını rahat karşılar. Sınırın asıl nedeni spam sayılmamak ve hesabı korumak. Mailler arasında rastgele 1–3 dakika bekleme.
- Aynı adrese aynı pozisyon için ikinci mail gönderilmez; program uyarır.

Uygulamada (5. aşama, 3 Aralık 2026):
- **Ayarlar → Gönderim:** Gmail adresi, uygulama şifresi, gönderen adı (boşsa Profil'deki ad), günlük sınır (1–100), imza (boşsa Profil'deki ad, telefon, GitHub, LinkedIn ve siteden kurulur). Uygulama şifresi Gemini anahtarı gibi Windows'un korumalı deposunda durur; veritabanına ve yedeğe girmez, boşlukları atılır. "Kendine deneme maili gönder" ayarı dener; "Uygulama şifresi al" Google'ın sayfasını açar.
- **Gönder:** taslak penceresinde. Önce değişiklikler kaydedilir ve kurallar denetlenir; sorun varsa nedeni söylenir. Sonra Kimden, Kime, Konu, Ek ve bugünkü sayıyla onay sorulur. Hiçbir mail onaysız gitmez.
- **Gönderim sırası:** onaylanan mailler sıraya girer; ilki hemen, sonrakiler bir önceki gönderimden 1–3 dakika (rastgele) sonra gider. Sıradaki taslak "Sıradan çıkar" ile, bütün sıra "Sırayı durdur" ile bırakılır; taslaklar yerinde kalır. Gmail girişi reddedilirse sıra boşaltılır. Program kapanırsa sıradakiler taslak olarak kalır.
- **Kurallar** (sıraya alırken ve göndermeden hemen önce yeniden): Gmail ayarlı; alıcı geçerli bir adres; konu ve metin dolu; CV eki seçildiyse dosya bilgisayarda var ("Ek yok" seçilebilir); bugün giden + sıradaki < günlük sınır (hatırlatmalar dahil); aynı ilana, aynı adrese aynı pozisyon için ikinci mail yok; aynı firmaya 90 gün içinde ikinci açık başvuru yok.
- Mail düz metin: gövde + boş satır + imza; CV ilan diline göre (taslakta değiştirilebilir) PDF olarak eklenir. Gönderilen taslak silinir, yerine Başvurularım'a kayıt düşer (gönderilen metin ve ekin adı saklanır).
- **"Başvurdum":** alıcısı olmayan taslakta ve ilan ayrıntısında. Linkten yapılan başvuruyu kaydeder; ilanın taslağı varsa metni ön yazı olarak saklanır ve taslak silinir. Başvurulan ilan ve firmalar listede "Başvuruldu" rozetiyle görünür; ilan ayrıntısında "Taslak hazırla" yerine "Başvuruyu aç" çıkar.
- Kendi Message-ID başlığımız yazılmıyor (mail kütüphanesi bu başlığı geçerli biçimde yazamıyor); hatırlatma aynı yazışmaya "Re: <konu>" ile bağlanır. Gelen cevaplar 6. aşamada adres, alan adı ve konuyla eşleştirilir (bölüm 4.8).

### 4.8 Takip

- Durumlar elle değiştirilir: gönderildi · cevap geldi · görüşme · olumsuz · teklif; değiştiği tarih saklanır. Her başvuruya not yazılır.
- **Hatırlatma:** e-postayla gönderilen başvuruya 7 gün sonrası için hatırlatma tarihi konur ("3 gün sonra", "7 gün sonra" ya da "Hatırlatma önerme" ile değişir). Tarih gelir de cevap gelmemişse (durum hâlâ "gönderildi") Başvurularım ve Özet "Hatırlatma zamanı" der. "Hatırlatma taslağı" kısa, kibar bir metni şablonla yazar (ilk mailin dilinde; konu "Re: <ilk konu>", ek yok); taslak her mail gibi onayla gönderilir ve başvuruya işlenir. Her başvuruya bir hatırlatma; linkten başvurulara hatırlatma maili yok.
- **Özet:** bugün bulunan ilan, onay bekleyen taslak, bu hafta başvuru, cevap gelen (görüşme ve teklif sayısıyla), bugün gönderilen/sınır; zamanı gelen hatırlatmalar, bugünün en uygun 5 ilanı (başvurulanlar hariç), onay bekleyen taslaklar. Profil (ad, CV) eksikse ya da gönderim ayarlanmamışsa uyarır.
- (6. aşama) Gmail gelen kutusu **IMAP ile salt okunur** izlenir: başvuru yapılan adresten cevap gelince başvuru "cevap geldi" olur ve bildirim gösterilir. Mail içerikleri programa kopyalanmaz; yalnızca "kimden, ne zaman, konu".

Uygulamada (6. aşama, 4 Aralık 2026):
- **Bağlantı:** gönderimdeki Gmail adresi ve uygulama şifresiyle `imap.gmail.com:993` (SSL). Gelen kutusu **EXAMINE** ile salt okunur açılır ve yalnızca maillerin zarfı (kimden, tarih, konu, Message-ID) okunur. Mail okunmuş sayılmaz, silinmez, taşınmaz, etiketlenmez; gövde ve ekler indirilmez. Gmail'de IMAP her zaman açık; ayrıca ayar gerekmez.
- **Ne zaman:** program açıldıktan 30 saniye sonra, sonra 15 dakikada bir; ayrıca "Şimdi kontrol et" ile elle. Yalnızca son 90 günde e-postayla yapılmış başvuru varsa bağlanılır; en eski başvurunun gününden bu yana gelen mailler aranır. Son okunan UID saklanır: sonraki kontrollerde yalnızca yeni mailler gelir (tek kontrolde en çok 300). Ayarlar → Gönderim'deki "Gelen kutusu" anahtarı otomatik kontrolü kapatır.
- **Eşleştirme** (yalnızca e-postayla, mailden önce yapılmış başvurular; en yenisi önce): 1) gönderen, başvurunun alıcı adresiyle aynı → "Başvurulan adresten"; 2) gönderen aynı firmanın alan adından ya da alt alan adından (gmail.com gibi ücretsiz adresler hariç; birden çok başvuru varsa konusu uyan, yoksa en yenisi) → "Aynı firmanın adresinden"; 3) konusu Re/Ynt/Fwd/AW/YNT gibi bir önekle başlıyor ve kökü bir başvurunun konusuyla aynı → "Konusu başvuruya cevap". Kendi adresinden ve mailer-daemon, postmaster, noreply gibi sistem adreslerinden gelenler bağlanmaz. Aynı mail (Message-ID) iki kez kaydedilmez.
- **Sonuç:** cevap başvuruya kaydedilir. Başvuru "Gönderildi" durumundaysa "Cevap geldi" olur ve durum tarihi mailin tarihidir; elle değiştirilmiş durumlara (görüşme, olumsuz, teklif) dokunulmaz. Hatırlatma, durum "gönderildi" olmadığı için kendiliğinden düşer.
- **Bildirim:** Başvurularım sekmesinde görülmemiş cevap sayısı rozeti, ana sayfadaki Kariyer Masası kartında "N yeni cevap", Özet'te "Yeni cevaplar" bölümü, Başvurularım'da "Yeni cevap (N)" süzgeci ve kartta "Yeni cevap" etiketi. Başvurunun ayrıntısı açılınca cevapları görülmüş sayılır. Windows bildirim balonu yok: bunun için uygun Flutter paketleri bakımsız; gerekirse sonra eklenir.
- **Başvuru ayrıntısı → Gelen cevaplar:** kimden, tarih, konu ve eşleşme nedeni. "Gmail'de aç" maili Gmail'de Message-ID aramasıyla, doğru hesapta açar. "Bu başvuruya ait değil" kaydı siler; başvuruyu bu cevap "Cevap geldi" yaptıysa ve başka cevap kalmadıysa durum "Gönderildi"ye döner. Ayrılan mail sonraki kontrollerde yeniden bağlanmaz (yalnızca son okunan UID'den sonrakiler aranır).
- Başvuru silinince cevapları da silinir. Cevaplar yedeğe girer; eski sürüm yedeği geri yüklenince cevap tablosu boş eklenir.

## 5. Eşleşme puanı

İlan metninden teknoloji, deneyim yılı, şehir/uzaktan, dil ve (varsa) maaş çıkarılır (kural tabanlı, internetsiz). Puan: beceri eşleşmesi (%60), deneyim uygunluğu (%25; "junior/yeni mezun/0–2 yıl" artı, "5+ yıl/senior/lead" eksi), çalışma şekli (%15). Puanın nedeni her zaman yazılı gösterilir.

- Beceri payı, ilanın andığı teknolojiler en az üç sayılarak hesaplanır: yalnızca "SQL" geçen ilan tam puan almaz.
- Başlığı yazılım geliştirme işi olmayan ilan en fazla 50 puan alır ("başlık yazılım geliştirme işi gibi görünmüyor").
- Yalnızca başka bir ülkeden başvurulabilen ilan ("US only") en fazla 25 puan alır.

**Şehir:** profilde "şehir değiştirmeye açığım" seçiliyse şehir puanı düşürmez. İlanda maaş yazıyorsa gösterilir (çoğu Türkçe ilanda maaş yazmaz). Maaşa göre sıralama şimdilik yok: maaş yazan ilan az, para birimi ve dönem (yıllık/aylık) karışık; gerekirse sonra eklenir.

## 6. CV

- CV dosyaları depoda tutulmaz; Profil → CV dosyaları'ndan bilgisayardaki TR ve EN PDF'ler seçilir. Mailin ekine ilan diline göre biri konur.
- CV'nin hazırlanışı ve kişisel bilgiler `docs/KISISEL_NOTLAR.md` içinde (depoya girmez).

## 7. Tasarım

alcsoftware.com.tr'den:
- **Paletler:** petrol (varsayılan; zemin `#0d2b2f`, yüzey `#123a3f`, vurgu `#c3b5ff`, ikinci `#9fd3c7`, yazı `#f1ece2`), mürdüm, gece. Hepsi sitedeki `temel.css` değerleriyle birebir.
- **Yazı tipleri:** başlık **Syne**, gövde **Schibsted Grotesk** (uygulamaya gömülü, SIL OFL).
- ALC logosu sitedeki SVG'den.
- Renk, yazı ve ölçüler yalnızca `lib/core/tema/` içinden; ekranlarda sabit renk yok.

## 8. Aşamalar

Her aşama çalışır, testli ve bir deneme listesiyle teslim edilir; onaysız sonraki aşamaya geçilmez.

| Aşama | Kapsam |
|---|---|
| **0** | CV güncellemesi (TR + EN) — *hazır* (depoda değil) |
| **1** | ALC Software kabuğu: tema ve paletler, pencere çubuğu, ana sayfa, sol menü, modül sözleşmesi, ayarlar, yerel veritabanı, yedek. Kariyer Masası iskeleti + **Profil** ekranı. — *teslim edildi* (kod: `app/`) |
| **2** | İlan toplama: kaynak sağlayıcılar (uzaktan kaynaklar + Türkiye kaynakları), İlanlar ekranı, süzgeçler, "İlan ekle", eşleşme puanı. — *teslim edildi* |
| **3** | Firma keşfi: teknopark rehberleri, Firmalar ekranı, uygunluk puanı. E-posta bulma (ilanlar ve firmalar için). — *teslim edildi* |
| **4** | Mail yazımı (Claude Code → Gemini → şablon), Taslaklar ekranı. — *teslim edildi, deneme bekliyor* |
| **5** | Gmail ile gönderim, günlük sınır, Başvurularım, hatırlatma taslakları, Özet ekranı. — *teslim edildi, deneme bekliyor* |
| **6** | Gelen kutusu izleme (IMAP), Windows kurulum dosyası. — *teslim edildi, deneme bekliyor* |
| **Ek** | Sabah taslakları (bölüm 4.6), Claude Code'un ücretli API'ye geçmemesi (0.7.0); Türkçe öncelik ve Türkiye'deki firmalara açık başvuru (0.7.1). — *teslim edildi, deneme bekliyor* |
| **Görevler** | İkinci modül (bölüm 11): görünümler, listeler, Türkçe hızlı ekleme, tekrar, adımlar, hatırlatma (0.8.0). — *teslim edildi, deneme bekliyor* |

## 9. Kapsam dışı

- Kariyer.net / LinkedIn hesabına giriş yapıp onların düğmesiyle otomatik başvurmak (hesap kapatılma riski, kullanım şartları).
- Onaysız otomatik gönderim.
- Android / web sürümü (gerekirse sonra).

## 10. Kişisel bilgiler

Proje sahibinin kişisel tercihleri (gönderen adres, şehir, İngilizce seviyesi, CV) ve verileri depoya girmez: `docs/KISISEL_NOTLAR.md`, `cv/`, `yedekler/` ve veritabanı dosyaları `.gitignore`'da. Program ilk açılışta boş bir profille başlar; kişisel bilgi koda yazılmaz.

## 11. Görevler (ikinci modül, 20 Aralık 2026)

Proje sahibi "program içinde çok kapsamlı bir yapılacaklar listesi" istedi; ayrıntı kararlarını bana bıraktı. Kariyer Masası gibi her şey yerel veritabanında; internet, hesap ve sunucu yok.

**Yapı**
- **Görünümler** (modülün solunda): Bugün, Yaklaşan (7 gün, güne göre), Önemli (yüksek öncelik), Planlanmış (tarihi olan hepsi), Tümü, Gelen kutusu (listesiz), Tamamlananlar. Altında kullanıcının **listeleri** (ad, renk, simge, sıra; sayılarıyla) ve **etiketler**.
- **Görev:** başlık, not, liste, öncelik (yok · düşük · orta · yüksek), son tarih (isteğe bağlı saatle), hatırlatma, tekrar, etiketler, **adımlar** (tek seviye alt görev), "Bugün'e ekle" (o gün için plana alınır, ertesi gün kendiliğinden düşer), oluşturma ve tamamlanma zamanı.
- **Tekrar:** her gün · hafta içi · her hafta (seçili günler) · her ay · her yıl, "her N"de bir. Tekrarlanan görev tamamlanınca bir sonraki tarihle yenisi oluşturulur (adımlar işaretsiz, hatırlatma aynı saate kayar); tamamlanan kayıt geçmişte kalır.
- **Hızlı ekleme (Türkçe doğal dil):** "Yarın 15:00 faturayı öde #ev !yüksek" yazınca tarih, saat, etiket ve öncelik ayrılır; eklemeden önce ne anlaşıldığı çip olarak görünür. Tanınanlar: bugün, yarın, öbür gün, haftaya, gün adları (pazartesi… / "cuma günü"), "3 gün sonra", "25.12", "25 Aralık", "15:00", "saat 9", "akşam/sabah/öğlen", "!1 !2 !3" ya da "!yüksek/!orta/!düşük", "#etiket", "@liste", "her gün / her hafta / her ay / her yıl / hafta içi / her pazartesi". Tanınmayan her şey başlıkta kalır.
- **Sıralama:** akıllı (gecikmiş → tarih → öncelik → eklenme), son tarih, öncelik, eklenme, ad. **Arama** başlık, not, etiket ve adımlarda.
- **Ayrıntı paneli:** geniş pencerede sağda, dar pencerede pencere olarak açılır; değişiklikler hemen kaydedilir.
- **Hatırlatma:** program açıkken zamanı gelen hatırlatma sağ altta kart olarak çıkar: "Tamamla", "10 dk ertele", "1 saat ertele", "Aç". Program kapalıyken kaçan hatırlatmalar açılışta gösterilir. Windows bildirim balonu yok (bölüm 4.8'deki neden).
- **Ana sayfa kartı:** "2 gecikmiş · 5 bugün". Bugün görünümünde günün ilerlemesi (tamamlanan / toplam).
- **Silme:** görev silinince "Geri al" çıkar; liste silinirken içindeki görev sayısı sorulur. "Tamamlananları temizle" listedeki tamamlanmışları siler. Listeyi metin olarak panoya kopyalama.
- **Kısayollar:** Ctrl+N yeni görev, Ctrl+F arama, Esc paneli kapatır.
- Kabuk sözleşmesine isteğe bağlı `katman` alanı eklendi: bütün sayfaların üstünde duran parça (hatırlatma kartları). Hatırlatıcı bu parçanın içinde 30 saniyede bir bakar; ayrı bir arka plan alanına gerek kalmadı. Yeni hatırlatma gelince bir kez sistem sesi çalar, program simge durumundaysa pencere geri gelir.
- Ana sayfa kartı ve Bugün, gece yarısı geçince kendiliğinden yeni güne döner.
- Veritabanı şeması 7: `gorev_liste`, `gorev`, `gorev_adim`. Yedeğe girer; eski yedek geri yüklenince tablolar boş eklenir.

Proje klasörü: `c:\projeler\alc_program`.
