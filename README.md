# ALC Software

Kendi işlerim için yazdığım Windows masaüstü programı. Program bir kabuk: açılınca modüller kart olarak görünür, yeni bir modül tek bir kayıtla menüye ve ana sayfaya eklenir.

**İlk modül: Kariyer Masası.** İş ilanlarını ve yazılım firmalarını bulur, her ilana eşleşme puanı verir, başvuru maili taslağı hazırlar, onaylanırsa CV ekiyle gönderir ve başvuruları takip eder. Hiçbir mail onaysız gitmez.

**İkinci modül: Görevler.** Yapılacaklar listesi: Bugün, Yaklaşan, Önemli, Planlanmış görünümleri; renkli listeler ve etiketler; son tarih, tekrar (her gün, hafta içi, seçili günler, her ay…), adımlar, öncelik ve hatırlatma. Türkçe yazılan cümleden tarih, saat, etiket ve öncelik anlaşılır: "yarın 15:00 faturayı öde #ev !yüksek".

- **Teknoloji:** Flutter (Windows), Dart, Riverpod, go_router, drift (SQLite)
- **Veriler:** Yalnızca bilgisayarda, yerel SQLite dosyasında. Sunucu ve hesap yok; yedek alınıp geri yüklenebilir.
- **Görünüm:** [alcsoftware.com.tr](https://alcsoftware.com.tr) ile aynı paletler (petrol, mürdüm, gece) ve yazı tipleri (Syne, Schibsted Grotesk)
- **Süreç:** Önce karar belgesi ([docs/PROJE_BRIFI.md](docs/PROJE_BRIFI.md)), sonra aşama aşama ve otomatik testlerle teslim

## Durum

| Aşama | Kapsam | Durum |
|---|---|---|
| 1 | Kabuk, tema, ayarlar, yerel veritabanı, yedek; Kariyer Masası Profil ekranı | Tamam |
| 2 | İlan toplama (7 kaynak), İlanlar ekranı, süzgeçler, "İlan ekle", eşleşme puanı | Tamam |
| 3 | Firma keşfi (5 teknopark rehberi), Firmalar ekranı, uygunluk puanı, e-posta bulma | Tamam |
| 4 | Mail yazımı (Claude Code → Gemini → şablon), Taslaklar ekranı, açık başvuru taslakları | Tamam |
| 5 | Gmail ile gönderim (onay, günlük sınır, sıra), Başvurularım, hatırlatma taslakları, Özet | Tamam |
| 6 | Gelen kutusu izleme (IMAP, salt okunur; cevaplar başvurulara bağlanır), Windows kurulum dosyası | Tamam |
| Ek | Sabah taslakları: her sabah önce Türkçe ilanlara, sonra Türkiye'deki firmalara açık başvuru, sonra yurt dışı ilanlarına taslak (gönderim yine onayla) | Tamam |
| Görevler | İkinci modül: görünümler, listeler, Türkçe hızlı ekleme, tekrar, adımlar, hatırlatma kartları | Tamam |

## Çalıştırma

```powershell
cd app
flutter pub get
flutter run -d windows
flutter test
```

## Kurulum dosyası

[Inno Setup 6](https://jrsoftware.org/isinfo.php) gerekir (`winget install JRSoftware.InnoSetup`). Depo kökünden:

```powershell
powershell -ExecutionPolicy Bypass -File kurulum\kurulum_olustur.ps1
```

Çıktı: `kurulum\cikti\ALC-Software-Kurulum-<sürüm>.exe`. Kurulum yönetici izni istemez; veriler kaldırınca silinmez.

Ayrıntılar: [app/README.md](app/README.md)
