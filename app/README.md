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

## Yeni ilan kaynağı eklemek

1. `lib/features/kariyer/ilanlar/kaynaklar/` içinde `IlanKaynagi`'ndan bir sınıf yaz: `kimlik`, `ad`, `aciklama`, `enAzAralik` (sitenin izin verdiği en kısa tarama aralığı) ve `getir`.
2. İstekleri `sayfaGetir` ile yap (programın adını User-Agent'ta söyler); birden çok sayfa okuyorsan aralarında `nazikBekle` çağır. Giriş isteyen ya da bot korumalı sayfalar taranmaz.
3. `kaynaklar.dart`'taki `tumKaynaklar` listesine bir satır ekle; çözümleyiciye uydurma örnek yanıtla test yaz (`test/kaynak_test.dart`).

## Yeni modül eklemek

1. `lib/features/<modul>/` klasörünü aç; içine bir `AlcModulu` nesnesi ve ana ekranı yaz.
2. `lib/core/moduller/moduller.dart` listesine bir satır ekle.
3. Modülün tabloları varsa `Veritabani`'nın tablo listesine ekle, `semaSurumu`'nu artır ve geçiş adımını yaz.
