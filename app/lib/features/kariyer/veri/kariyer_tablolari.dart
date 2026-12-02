import 'package:drift/drift.dart';

import '../../../core/veritabani/veritabani.dart';

/// Kariyer Masası profili (bölüm 4.2 · Profil). Tek satır: id her zaman 1.
@DataClassName('Profil')
class KariyerProfili extends Table {
  @override
  String get tableName => 'kariyer_profil';

  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get adSoyad => text().withDefault(const Constant(''))();
  TextColumn get unvan => text().withDefault(const Constant(''))();
  TextColumn get eposta => text().withDefault(const Constant(''))();
  TextColumn get telefon => text().withDefault(const Constant(''))();
  TextColumn get konum => text().withDefault(const Constant(''))();
  TextColumn get github => text().withDefault(const Constant(''))();
  TextColumn get linkedin => text().withDefault(const Constant(''))();
  TextColumn get webSitesi => text().withDefault(const Constant(''))();

  /// Mailde kullanılacak kısa tanıtım; ilan diline göre biri seçilir.
  TextColumn get ozetTr => text().withDefault(const Constant(''))();
  TextColumn get ozetEn => text().withDefault(const Constant(''))();

  TextColumn get hedefRoller => text().map(const MetinListesi()).withDefault(const Constant('[]'))();

  /// [CalismaSekli] adları: yerinde, hibrit, uzaktan.
  TextColumn get calismaSekilleri => text().map(const MetinListesi()).withDefault(const Constant('[]'))();

  /// Boşsa her şehir uygun.
  TextColumn get sehirler => text().map(const MetinListesi()).withDefault(const Constant('[]'))();
  BoolColumn get sehirDegistirmeyeAcik => boolean().withDefault(const Constant(true))();

  /// CV dosyalarının yolu (bölüm 6).
  TextColumn get cvTr => text().withDefault(const Constant(''))();
  TextColumn get cvEn => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Beceriler: eşleşme puanı ilan metnindeki kelimeleri bunlarla karşılaştırır (bölüm 5).
@DataClassName('Beceri')
class KariyerBecerileri extends Table {
  @override
  String get tableName => 'kariyer_beceri';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get ad => text()();

  /// [BeceriSeviyesi] değeri: 1 temel, 2 iyi, 3 çok iyi.
  IntColumn get seviye => integer().withDefault(const Constant(2))();

  /// İlanlarda geçebilecek başka yazılışlar ("Nest.js", "Postgres").
  TextColumn get esAnlamlilar => text().map(const MetinListesi()).withDefault(const Constant('[]'))();
  IntColumn get sira => integer().withDefault(const Constant(0))();
}

/// Öne çıkan projeler: mailde kullanılacak kısa anlatımlar (bölüm 4.6).
@DataClassName('Proje')
class KariyerProjeleri extends Table {
  @override
  String get tableName => 'kariyer_proje';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get ad => text()();
  TextColumn get baglanti => text().withDefault(const Constant(''))();
  TextColumn get teknolojiler => text().map(const MetinListesi()).withDefault(const Constant('[]'))();
  TextColumn get anlatimTr => text().withDefault(const Constant(''))();
  TextColumn get anlatimEn => text().withDefault(const Constant(''))();
  IntColumn get sira => integer().withDefault(const Constant(0))();
}

/// Bulunan ya da elle eklenen ilanlar (bölüm 4.2 · İlanlar). Aynı kaynaktaki aynı ilan bir kez kaydedilir.
/// Eşleşme puanı saklanmaz; profil değişince yeniden hesaplanabilsin diye her gösterimde hesaplanır.
@DataClassName('Ilan')
class KariyerIlanlari extends Table {
  @override
  String get tableName => 'kariyer_ilan';

  IntColumn get id => integer().autoIncrement()();

  /// Kaynağın kimliği (`remotive`, `linkedin`, `elle`…).
  TextColumn get kaynak => text()();

  /// Kaynağın kendi ilan numarası; yoksa bağlantı.
  TextColumn get kaynakIlanId => text()();
  TextColumn get baslik => text()();
  TextColumn get firma => text().withDefault(const Constant(''))();
  TextColumn get konum => text().withDefault(const Constant(''))();

  /// Kaynağın bildirdiği çalışma şekli ([CalismaSekli] adı) ya da boş.
  TextColumn get calismaSekli => text().withDefault(const Constant(''))();

  /// İlanın kaynaktaki sayfası; başvuru buradan yapılır.
  TextColumn get baglanti => text().withDefault(const Constant(''))();

  /// Düz metin açıklama.
  TextColumn get aciklama => text().withDefault(const Constant(''))();
  TextColumn get maas => text().withDefault(const Constant(''))();
  TextColumn get etiketler => text().map(const MetinListesi()).withDefault(const Constant('[]'))();

  /// İlan metninde geçen e-posta adresleri.
  TextColumn get epostalar => text().map(const MetinListesi()).withDefault(const Constant('[]'))();
  DateTimeColumn get yayinTarihi => dateTime().nullable()();
  DateTimeColumn get bulunmaTarihi => dateTime()();

  /// "Uygun değil" diye gizlendi mi.
  BoolColumn get gizli => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {kaynak, kaynakIlanId},
  ];
}

/// Her kaynağın açık/kapalı durumu ve son taraması.
@DataClassName('KaynakDurumu')
class KariyerKaynaklari extends Table {
  @override
  String get tableName => 'kariyer_kaynak';

  TextColumn get kimlik => text()();
  BoolColumn get acik => boolean().withDefault(const Constant(true))();
  DateTimeColumn get sonTarama => dateTime().nullable()();
  TextColumn get sonHata => text().withDefault(const Constant(''))();
  IntColumn get sonBulunan => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {kimlik};
}

enum CalismaSekli {
  yerinde('Yerinde'),
  hibrit('Hibrit'),
  uzaktan('Uzaktan');

  const CalismaSekli(this.ad);
  final String ad;
}

enum BeceriSeviyesi {
  temel(1, 'Temel'),
  iyi(2, 'İyi'),
  cokIyi(3, 'Çok iyi');

  const BeceriSeviyesi(this.deger, this.ad);
  final int deger;
  final String ad;

  static BeceriSeviyesi degerden(int d) => values.where((s) => s.deger == d).firstOrNull ?? iyi;
}
