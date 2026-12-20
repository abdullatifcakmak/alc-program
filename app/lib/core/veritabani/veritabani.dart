import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../features/gorevler/veri/gorev_tablolari.dart';
import '../../features/kariyer/veri/kariyer_ilk_veriler.dart';
import '../../features/kariyer/veri/kariyer_tablolari.dart';

part 'veritabani.g.dart';

/// Genel ayarlar (palet gibi): anahtar → değer.
@DataClassName('AyarSatiri')
class Ayarlar extends Table {
  TextColumn get anahtar => text()();
  TextColumn get deger => text()();

  @override
  Set<Column> get primaryKey => {anahtar};
}

/// Metin listesini tek sütunda JSON olarak saklar (["Flutter","Dart"]).
class MetinListesi extends TypeConverter<List<String>, String> {
  const MetinListesi();

  @override
  List<String> fromSql(String fromDb) {
    try {
      return (jsonDecode(fromDb) as List).map((e) => '$e').toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// Uygulamanın tek veritabanı (A2: bilgisayarda yerel SQLite).
///
/// Yeni bir modülün tabloları `features/<modul>/veri/` içinde tanımlanır ve aşağıdaki
/// listeye eklenir; şema değişince [schemaVersion] artırılıp [migration]'a adım yazılır.
@DriftDatabase(tables: [Ayarlar, KariyerProfili, KariyerBecerileri, KariyerProjeleri, KariyerIlanlari, KariyerKaynaklari, KariyerFirmalari, KariyerTaslaklari, KariyerBasvurulari, KariyerCevaplari, GorevListeleri, Gorevler, GorevAdimlari])
class Veritabani extends _$Veritabani {
  Veritabani(super.e);

  /// Bilgisayardaki dosya; sorgular arka planda ayrı bir iş parçacığında çalışır.
  factory Veritabani.dosyadan(File dosya) => Veritabani(NativeDatabase.createInBackground(dosya));

  /// Testlerde.
  factory Veritabani.bellekte() => Veritabani(NativeDatabase.memory());

  /// Geri yüklenen bir yedeğin bu sürümle açılabilmesi için en fazla bu şema sürümünde olması gerekir.
  /// 1: kabuk ve profil · 2: ilanlar ve kaynaklar · 3: firmalar · 4: taslaklar · 5: başvurular · 6: cevaplar ·
  /// 7: görevler.
  static const semaSurumu = 7;

  /// Geri yüklenen dosyada bulunması gereken tablolar.
  static const zorunluTablolar = ['ayarlar', 'kariyer_profil'];

  @override
  int get schemaVersion => semaSurumu;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await kariyerIlkVerileriniYaz(this);
    },
    onUpgrade: (m, eski, yeni) async {
      if (eski < 2) {
        await m.createTable(kariyerIlanlari);
        await m.createTable(kariyerKaynaklari);
      }
      if (eski < 3) await m.createTable(kariyerFirmalari);
      if (eski < 4) await m.createTable(kariyerTaslaklari);
      if (eski == 4) await m.addColumn(kariyerTaslaklari, kariyerTaslaklari.basvuruId);
      if (eski < 5) await m.createTable(kariyerBasvurulari);
      if (eski < 6) await m.createTable(kariyerCevaplari);
      if (eski < 7) {
        await m.createTable(gorevListeleri);
        await m.createTable(gorevler);
        await m.createTable(gorevAdimlari);
      }
    },
  );

  Future<String?> ayarOku(String anahtar) async =>
      (await (select(ayarlar)..where((a) => a.anahtar.equals(anahtar))).getSingleOrNull())?.deger;

  Future<void> ayarYaz(String anahtar, String deger) =>
      into(ayarlar).insertOnConflictUpdate(AyarlarCompanion.insert(anahtar: anahtar, deger: deger));

  /// Veritabanının tutarlı bir kopyasını [hedef] dosyasına yazar (dosya varsa önce silinir).
  Future<void> kopyasiniYaz(String hedef) async {
    final f = File(hedef);
    if (await f.exists()) await f.delete();
    await customStatement('VACUUM INTO ?', [hedef]);
  }
}
