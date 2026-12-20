# ALC Software (Windows)

Kararlar: [../docs/PROJE_BRIFI.md](../docs/PROJE_BRIFI.md)

## Komutlar (PowerShell, `c:\projeler\alc_program\app` içinde)

```powershell
flutter pub get                                  # paketler
dart run build_runner build                      # veritabanı kodu (tablolar değişince)
flutter run -d windows                           # geliştirirken çalıştır
flutter test                                     # testler
flutter analyze                                  # kod denetimi
flutter build windows --release                  # program: build\windows\x64\runner\Release\alc_program.exe
```

## Yapı

- `lib/core/tema/`: renkler (alcsoftware.com.tr paletleri), yazı, ölçüler. Ekranlarda sabit renk yok.
- `lib/core/veritabani/`: tek SQLite veritabanı (drift). Dosya: `%APPDATA%\ALC Software\ALC Software\alc_program.sqlite`.
- `lib/core/moduller/`: modül sözleşmesi (`AlcModulu`) ve modül listesi.
- `lib/core/yedek/`: yedek alma ve geri yükleme.
- `lib/features/<modul>/`: her modül kendi klasöründe.
- `lib/features/kariyer/ilanlar/`: ilan toplama. `kaynaklar/` içinde her site bir sınıf (`IlanKaynagi`); `tarama.dart` zamanı gelen kaynakları tarar, `eslesme.dart` puanı hesaplar.
- `lib/features/kariyer/firmalar/`: firma keşfi. `firma_rehberleri.dart` teknopark rehberleri, `site_inceleme.dart` firma sitesinden e-posta, teknoloji ve kariyer sayfası, `firma_puani.dart` uygunluk puanı, `firma_tarama.dart` rehber ve site taraması.
- `lib/features/kariyer/taslaklar/`: mail taslakları. `yazi_ureticiler.dart` Claude Code, Gemini ve şablon; `taslak_yazimi.dart` üreticileri sırayla dener; `yazi_ayarlari.dart` sıra, Gemini anahtarı (Windows'un korumalı deposunda) ve sabah taslakları ayarları; `sabah_taslaklari.dart` her sabah taslak sayısını ayardaki sayıya tamamlar.
- `lib/features/kariyer/basvurular/`: gönderim ve takip. `mail_gonderici.dart` Gmail SMTP'si; `gonderim.dart` gönderim sırası, kurallar, hatırlatma ve "Başvurdum"; `gonderim_ayarlari.dart` Gmail hesabı (uygulama şifresi Windows'un korumalı deposunda); `basvuru_veri.dart` başvuru kayıtları ve kurallar (günlük sınır, tekrar, 90 gün); `gelen_kutusu.dart` Gmail gelen kutusunu IMAP ile salt okunur okur, cevapları başvurulara bağlar (`CevapEslestirici`) ve 15 dakikada bir kontrol eder.
- `lib/features/kariyer/ozet/`: Özet sekmesi.
- `lib/features/gorevler/`: Görevler modülü. `veri/` tablolar ve `GorevDeposu` (tekrarlı görevi tamamlayınca sonrakini oluşturur, geri alınca siler); `gorev_kurallari.dart` tarih yardımcıları, tekrar kuralı, görünümler, sıralama ve gruplama; `hizli_ekleme.dart` Türkçe doğal dil çözümleyici; `gorevler_ekrani.dart` görünüm menüsü, liste ve hızlı ekleme; `gorev_ayrintisi.dart` ayrıntı paneli; `hatirlatici.dart` her sayfanın üstündeki hatırlatma kartları (modülün `katman`ı).
- `lib/features/kariyer/otomatik_tarama.dart`: program açıkken 6 saatte bir önce ilan, sonra firma taraması, ardından sabah taslakları (günde bir kez, 08.00'den sonra); 15 dakikada bir gelen kutusu.
- `../kurulum/`: Windows kurulum dosyası (Inno Setup 6). `kurulum_olustur.ps1` derler ve `kurulum\cikti\` içine kurulum dosyasını yazar. Sürüm numarası yalnızca `pubspec.yaml`'da.

## Yeni ilan kaynağı eklemek

1. `lib/features/kariyer/ilanlar/kaynaklar/` içinde `IlanKaynagi`'ndan bir sınıf yaz: `kimlik`, `ad`, `aciklama`, `enAzAralik` (sitenin izin verdiği en kısa tarama aralığı) ve `getir`.
2. İstekleri `sayfaGetir` ile yap (programın adını User-Agent'ta söyler); birden çok sayfa okuyorsan aralarında `nazikBekle` çağır. Giriş isteyen ya da bot korumalı sayfalar taranmaz.
3. `kaynaklar.dart`'taki `tumKaynaklar` listesine bir satır ekle; çözümleyiciye uydurma örnek yanıtla test yaz (`test/kaynak_test.dart`).

## Yeni firma rehberi eklemek

1. `lib/features/kariyer/firmalar/firma_rehberleri.dart` içinde `FirmaRehberi`'nden bir sınıf yaz: `kimlik` (`rehber_` ile başlasın), `ad`, `aciklama`, `sehir` ve `getir`. Liste web sitesini vermiyorsa `siteyiBul` ile firmanın rehberdeki ayrıntısından bul.
2. Sayfaları `sayfaGetir` ile oku, sayfalar arasında `nazikBekle` çağır. Bot korumalı ya da `robots.txt`'te yasaklı rehber eklenmez.
3. `tumRehberler` listesine bir satır ekle; çözümleyiciye uydurma örnek sayfayla test yaz (`test/firma_test.dart`).

## Yeni modül eklemek

1. `lib/features/<modul>/` klasörünü aç; içine bir `AlcModulu` nesnesi ve ana ekranı yaz.
2. `lib/core/moduller/moduller.dart` listesine bir satır ekle.
3. Modülün tabloları varsa `Veritabani`'nın tablo listesine ekle, `semaSurumu`'nu artır ve geçiş adımını yaz.
