import 'package:drift/drift.dart';

import '../../../core/veritabani/veritabani.dart';

/// Kullanıcının görev listeleri (bölüm 11): "İş", "Ev" gibi.
@DataClassName('GorevListesi')
class GorevListeleri extends Table {
  @override
  String get tableName => 'gorev_liste';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get ad => text()();

  /// `Renk.listeRenkleri` içindeki sıra.
  IntColumn get renk => integer().withDefault(const Constant(0))();

  /// `listeSimgeleri` içindeki ad.
  TextColumn get simge => text().withDefault(const Constant('liste'))();
  IntColumn get sira => integer().withDefault(const Constant(0))();
  DateTimeColumn get olusturma => dateTime()();
}

/// Görevler.
@DataClassName('Gorev')
class Gorevler extends Table {
  @override
  String get tableName => 'gorev';

  IntColumn get id => integer().autoIncrement()();

  /// Boşsa "Gelen kutusu".
  IntColumn get listeId => integer().nullable()();
  TextColumn get baslik => text()();
  TextColumn get notlar => text().withDefault(const Constant(''))();

  /// [Oncelik] değeri: 0 yok, 1 düşük, 2 orta, 3 yüksek.
  IntColumn get oncelik => integer().withDefault(const Constant(0))();

  /// Son tarih; [saatVar] değilse yalnızca günü anlamlıdır (saat 00.00 yazılır).
  DateTimeColumn get sonTarih => dateTime().nullable()();
  BoolColumn get saatVar => boolean().withDefault(const Constant(false))();

  DateTimeColumn get hatirlatma => dateTime().nullable()();

  /// Hatırlatma kartı kapatıldı ya da görev tamamlandı.
  BoolColumn get hatirlatildi => boolean().withDefault(const Constant(false))();

  /// [Tekrar] kodu; boşsa tekrarlamaz.
  TextColumn get tekrar => text().withDefault(const Constant(''))();
  TextColumn get etiketler => text().map(const MetinListesi()).withDefault(const Constant('[]'))();

  /// "Bugün'e ekle" denen gün; ertesi gün kendiliğinden düşer.
  DateTimeColumn get bugunTarihi => dateTime().nullable()();

  BoolColumn get tamamlandi => boolean().withDefault(const Constant(false))();
  DateTimeColumn get tamamlanma => dateTime().nullable()();

  /// Tekrarlayan görev tamamlanınca oluşturulan sonraki görevde, tamamlanan görevin kimliği
  /// (tamamlama geri alınırsa sonraki görev silinir).
  IntColumn get oncekiId => integer().nullable()();

  DateTimeColumn get olusturma => dateTime()();
  DateTimeColumn get guncelleme => dateTime()();
}

/// Görevin adımları (tek seviye alt görev).
@DataClassName('GorevAdimi')
class GorevAdimlari extends Table {
  @override
  String get tableName => 'gorev_adim';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get gorevId => integer()();
  TextColumn get baslik => text()();
  BoolColumn get tamamlandi => boolean().withDefault(const Constant(false))();
  IntColumn get sira => integer().withDefault(const Constant(0))();
}

enum Oncelik {
  yok('Yok'),
  dusuk('Düşük'),
  orta('Orta'),
  yuksek('Yüksek');

  const Oncelik(this.ad);
  final String ad;

  static Oncelik degerden(int d) => values[d.clamp(0, values.length - 1)];
}
