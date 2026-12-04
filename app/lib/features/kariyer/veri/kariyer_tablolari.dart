import 'dart:convert';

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

/// Firma (bölüm 4.5): teknopark rehberlerinden, ilanlardan ya da elle. Sitesi incelenince
/// e-postaları, teknolojileri ve kariyer sayfası yazılır.
@DataClassName('Firma')
class KariyerFirmalari extends Table {
  @override
  String get tableName => 'kariyer_firma';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get ad => text()();

  /// Aynı firmayı bulmak için sadeleştirilmiş ad ("alfa trend teknoloji").
  TextColumn get normalAd => text()();

  /// "https://alfatrend.com.tr" biçiminde; bilinmiyorsa boş.
  TextColumn get webSitesi => text().withDefault(const Constant(''))();

  /// "alfatrend.com.tr"; aynı firmayı bulmak için.
  TextColumn get alanAdi => text().withDefault(const Constant(''))();
  TextColumn get sehir => text().withDefault(const Constant(''))();
  TextColumn get sektor => text().withDefault(const Constant(''))();

  /// Rehberdeki ya da sitedeki kısa tanıtım (düz metin).
  TextColumn get aciklama => text().withDefault(const Constant(''))();

  /// Firmanın bulunduğu yerler: rehber kimlikleri, `ilan`, `elle`.
  TextColumn get kaynaklar => text().map(const MetinListesi()).withDefault(const Constant('[]'))();

  /// Rehberdeki ayrıntı adresi ya da numarası (web sitesi orada yazıyorsa).
  TextColumn get rehberAyrintisi => text().withDefault(const Constant(''))();

  /// [FirmaDurumu] adı.
  TextColumn get durum => text().withDefault(const Constant('yeni'))();
  DateTimeColumn get eklenmeTarihi => dateTime()();

  /// Sitesi en son ne zaman incelendi; hiç incelenmediyse boş.
  DateTimeColumn get incelemeTarihi => dateTime().nullable()();
  TextColumn get incelemeHatasi => text().withDefault(const Constant(''))();
  TextColumn get epostalar => text().map(const EpostaListesi()).withDefault(const Constant('[]'))();

  /// Sitesinde geçen teknolojiler.
  TextColumn get teknolojiler => text().map(const MetinListesi()).withDefault(const Constant('[]'))();

  /// Sitesinden anlaşılan: yazılım geliştiriyor mu? Bilinmiyorsa boş.
  BoolColumn get yazilimFirmasi => boolean().nullable()();
  TextColumn get kariyerSayfasi => text().withDefault(const Constant(''))();

  /// Kariyer sayfasında açık pozisyon belirtisi var mı.
  BoolColumn get acikPozisyon => boolean().withDefault(const Constant(false))();
}

/// Mail taslağı (bölüm 4.6–4.7): bir ilana başvuru, bir firmaya açık başvuru ya da cevap gelmeyen
/// başvuru için hatırlatma. Gönderilince silinir, yerine [KariyerBasvurulari]'na kayıt düşer.
@DataClassName('Taslak')
class KariyerTaslaklari extends Table {
  @override
  String get tableName => 'kariyer_taslak';

  IntColumn get id => integer().autoIncrement()();

  /// [TaslakTuru] adı.
  TextColumn get tur => text()();

  /// İlan ya da firma silinse de taslak kalır; başlık ve firma adı ayrıca saklanır.
  IntColumn get ilanId => integer().nullable()();
  IntColumn get firmaId => integer().nullable()();

  /// Pozisyon (ilan başlığı) ya da açık başvurudaki unvan.
  TextColumn get pozisyon => text().withDefault(const Constant(''))();
  TextColumn get firmaAdi => text().withDefault(const Constant(''))();

  /// Boşsa e-posta adresi bulunamadı: "Linkten başvur".
  TextColumn get alici => text().withDefault(const Constant(''))();

  /// Adresin nereden bulunduğu: "İlan metninde" ya da firmanın sayfası.
  TextColumn get aliciKaynagi => text().withDefault(const Constant(''))();
  TextColumn get konu => text().withDefault(const Constant(''))();

  /// İmzasız metin; imza gönderirken profilden eklenir.
  TextColumn get govde => text().withDefault(const Constant(''))();

  /// `tr` ya da `en`: mailin dili.
  TextColumn get dil => text().withDefault(const Constant('tr'))();

  /// Eklenecek CV'nin dili.
  TextColumn get cvDili => text().withDefault(const Constant('tr'))();

  /// Yazan üretici (`claude`, `gemini`, `sablon`) ya da elle değiştirildiyse de ilk yazan.
  TextColumn get ureten => text().withDefault(const Constant(''))();

  /// Önceki üreticiler çalışmadıysa nedeni ("Claude Code bulunamadı").
  TextColumn get uretimNotu => text().withDefault(const Constant(''))();
  BoolColumn get elleDegisti => boolean().withDefault(const Constant(false))();

  /// Hatırlatma taslağında: hatırlatılan başvuru.
  IntColumn get basvuruId => integer().nullable()();
  DateTimeColumn get olusturma => dateTime()();
  DateTimeColumn get guncelleme => dateTime()();
}

enum TaslakTuru {
  ilan('İlana başvuru'),
  acikBasvuru('Açık başvuru'),
  hatirlatma('Hatırlatma');

  const TaslakTuru(this.ad);
  final String ad;

  static TaslakTuru adindan(String s) => values.where((t) => t.name == s).firstOrNull ?? ilan;
}

/// Yapılan başvuru (bölüm 4.2 · 5, 4.7–4.8): programdan gönderilen mail ya da linkten yapılıp
/// "Başvurdum" denen başvuru. Durum elle değişir (gelen kutusu izleme 6. aşamada).
@DataClassName('Basvuru')
class KariyerBasvurulari extends Table {
  @override
  String get tableName => 'kariyer_basvuru';

  IntColumn get id => integer().autoIncrement()();

  /// [TaslakTuru] adı: `ilan` ya da `acikBasvuru`.
  TextColumn get tur => text()();

  /// [BasvuruYontemi] adı.
  TextColumn get yontem => text()();
  IntColumn get ilanId => integer().nullable()();
  IntColumn get firmaId => integer().nullable()();
  TextColumn get pozisyon => text().withDefault(const Constant(''))();
  TextColumn get firmaAdi => text().withDefault(const Constant(''))();

  /// Linkten başvuruda ilanın bağlantısı.
  TextColumn get baglanti => text().withDefault(const Constant(''))();
  TextColumn get alici => text().withDefault(const Constant(''))();
  TextColumn get konu => text().withDefault(const Constant(''))();

  /// Gönderilen metin (imza dahil).
  TextColumn get govde => text().withDefault(const Constant(''))();

  /// Eklenen CV dosyasının adı.
  TextColumn get ek => text().withDefault(const Constant(''))();

  /// Gönderilen mailin kimliği; hatırlatma aynı yazışmaya bağlanır.
  TextColumn get mesajKimligi => text().withDefault(const Constant(''))();

  /// [BasvuruDurumu] adı.
  TextColumn get durum => text().withDefault(const Constant('gonderildi'))();
  TextColumn get notlar => text().withDefault(const Constant(''))();
  DateTimeColumn get tarih => dateTime()();
  DateTimeColumn get durumTarihi => dateTime()();

  /// Bu tarihe kadar cevap gelmezse hatırlatma önerilir; null ise önerilmez.
  DateTimeColumn get hatirlatmaTarihi => dateTime().nullable()();
  DateTimeColumn get hatirlatmaGonderildi => dateTime().nullable()();
}

/// Gelen kutusunda bulunan, bir başvuruya cevap sayılan mail (bölüm 4.8 · 6). Yalnızca kimden, ne zaman,
/// konu ve kimliği saklanır; mailin içeriği programa kopyalanmaz.
@DataClassName('Cevap')
class KariyerCevaplari extends Table {
  @override
  String get tableName => 'kariyer_cevap';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get basvuruId => integer()();
  TextColumn get kimden => text()();
  TextColumn get kimdenAdi => text().withDefault(const Constant(''))();
  TextColumn get konu => text().withDefault(const Constant(''))();
  DateTimeColumn get tarih => dateTime()();

  /// Mailin Message-ID'si (yoksa gelen kutusundaki kimliği); aynı mail iki kez kaydedilmez.
  TextColumn get mesajKimligi => text().unique()();

  /// [CevapEslesmesi] adı: neden bu başvuruya bağlandığı.
  TextColumn get eslesme => text()();

  /// Proje sahibi gördü mü (Başvurularım'da açtı mı).
  BoolColumn get goruldu => boolean().withDefault(const Constant(false))();

  /// Başvurunun durumunu bu cevap mı "cevap geldi" yaptı (yanlış eşleşme silinince geri alınır).
  BoolColumn get durumuDegistirdi => boolean().withDefault(const Constant(false))();
  DateTimeColumn get bulunma => dateTime()();
}

enum CevapEslesmesi {
  adres('Başvurulan adresten'),
  alanAdi('Aynı firmanın adresinden'),
  konu('Konusu başvuruya cevap');

  const CevapEslesmesi(this.ad);
  final String ad;

  static CevapEslesmesi adindan(String s) => values.where((v) => v.name == s).firstOrNull ?? konu;
}

enum BasvuruYontemi {
  eposta('E-postayla'),
  link('Linkten');

  const BasvuruYontemi(this.ad);
  final String ad;

  static BasvuruYontemi adindan(String s) => values.where((v) => v.name == s).firstOrNull ?? eposta;
}

enum BasvuruDurumu {
  gonderildi('Gönderildi'),
  cevapGeldi('Cevap geldi'),
  gorusme('Görüşme'),
  olumsuz('Olumsuz'),
  teklif('Teklif');

  const BasvuruDurumu(this.ad);
  final String ad;

  static BasvuruDurumu adindan(String s) => values.where((v) => v.name == s).firstOrNull ?? gonderildi;
}

enum FirmaDurumu {
  yeni('Yeni'),
  ilgileniyorum('İlgileniyorum'),
  gecildi('Geçildi');

  const FirmaDurumu(this.ad);
  final String ad;

  static FirmaDurumu adindan(String s) => values.where((d) => d.name == s).firstOrNull ?? yeni;
}

/// Bulunan bir e-posta adresi ve nereden bulunduğu (bölüm 4.4: tahmin edilen adres kullanılmaz).
class FirmaEpostasi {
  const FirmaEpostasi({required this.adres, required this.tur, required this.sayfa});

  final String adres;

  /// [EpostaTuru] adı.
  final String tur;

  /// Adresin görüldüğü sayfa.
  final String sayfa;

  Map<String, String> toJson() => {'adres': adres, 'tur': tur, 'sayfa': sayfa};

  @override
  bool operator ==(Object other) => other is FirmaEpostasi && other.adres == adres && other.tur == tur && other.sayfa == sayfa;
  @override
  int get hashCode => Object.hash(adres, tur, sayfa);
}

enum EpostaTuru {
  /// ik@, kariyer@, hr@, careers@, jobs@: başvuru için.
  kariyer('Kariyer adresi'),

  /// info@, iletisim@: son çare.
  genel('Genel adres (son çare)');

  const EpostaTuru(this.ad);
  final String ad;
}

class EpostaListesi extends TypeConverter<List<FirmaEpostasi>, String> {
  const EpostaListesi();

  @override
  List<FirmaEpostasi> fromSql(String fromDb) {
    try {
      return [
        for (final e in (jsonDecode(fromDb) as List).cast<Map<String, dynamic>>())
          FirmaEpostasi(adres: '${e['adres']}', tur: '${e['tur']}', sayfa: '${e['sayfa'] ?? ''}'),
      ];
    } catch (_) {
      return const [];
    }
  }

  @override
  String toSql(List<FirmaEpostasi> value) => jsonEncode([for (final e in value) e.toJson()]);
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
