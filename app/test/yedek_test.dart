import 'dart:io';

import 'package:alc_program/core/tema/palet_secimi.dart';
import 'package:alc_program/core/tema/renkler.dart';
import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/core/veritabani/veritabani_saglayici.dart';
import 'package:alc_program/core/yedek/yedek.dart';
import 'package:alc_program/features/gorevler/hizli_ekleme.dart';
import 'package:alc_program/features/gorevler/veri/gorev_deposu.dart';
import 'package:alc_program/features/kariyer/basvurular/basvuru_veri.dart';
import 'package:alc_program/features/kariyer/basvurular/gelen_kutusu.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_veri.dart';
import 'package:alc_program/features/kariyer/ilanlar/ilan_veri.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/profil/profil_veri.dart';
import 'package:alc_program/features/kariyer/taslaklar/taslak_veri.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sql;

/// Yedekleme gerçek dosyalarla, geçici bir klasörde denenir.
void main() {
  late Directory klasor;
  late ProviderContainer k;
  late String dbYolu;

  setUp(() async {
    klasor = await Directory.systemTemp.createTemp('alc_yedek_test');
    dbYolu = p.join(klasor.path, 'alc_program.sqlite');
    k = ProviderContainer(overrides: [veritabaniYoluProvider.overrideWithValue(dbYolu)]);
  });

  tearDown(() async {
    k.dispose();
    // Arka plandaki bağlantı kapanırken dosya kısa süre kilitli kalabilir.
    for (var i = 0; i < 10; i++) {
      try {
        await klasor.delete(recursive: true);
        break;
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    }
  });

  Veritabani db() => k.read(veritabaniProvider);
  YedekServisi servis() => k.read(yedekServisiProvider);
  Future<String> ad() async => (await ProfilDeposu(db()).profil().first)!.adSoyad;
  Future<void> adYaz(String s) => ProfilDeposu(db()).profiliKaydet(KariyerProfiliCompanion(adSoyad: Value(s)));

  test('önerilen yedek adı tarih taşır', () {
    expect(YedekServisi.oneriAdi(DateTime(2026, 3, 5)), 'alc-yedek-2026-03-05.sqlite');
  });

  test('alınan yedek geçerli bir ALC yedeğidir', () async {
    await adYaz('Yedekteki Ad');
    final yedek = p.join(klasor.path, 'yedek.sqlite');
    await servis().yedekAl(yedek);

    expect(File(yedek).existsSync(), isTrue);
    expect(YedekServisi.yedegiDenetle(yedek), isNull);
  });

  test('var olan dosyanın üzerine yedek yazılabilir', () async {
    final yedek = p.join(klasor.path, 'yedek.sqlite');
    await File(yedek).writeAsString('eski');
    await servis().yedekAl(yedek);
    expect(YedekServisi.yedegiDenetle(yedek), isNull);
  });

  test('yedek, programın kendi dosyasının üzerine yazılamaz', () async {
    await db().ayarOku('x');
    expect(() => servis().yedekAl(dbYolu), throwsA(isA<YedekHatasi>()));
  });

  test('geri yükleme eski veriyi getirir, öncesini saklar ve paleti yeniler', () async {
    await adYaz('Eski Ad');
    await k.read(paletProvider.notifier).sec(PaletAdi.gece);
    final yedek = p.join(klasor.path, 'yedek.sqlite');
    await servis().yedekAl(yedek);

    await adYaz('Yeni Ad');
    await k.read(paletProvider.notifier).sec(PaletAdi.murdum);
    expect(await ad(), 'Yeni Ad');

    await servis().geriYukle(yedek);

    expect(await ad(), 'Eski Ad');
    await k.read(paletProvider.notifier).yukle();
    expect(k.read(paletProvider), PaletAdi.gece);

    // Geri yüklemeden önceki veri yanında duruyor.
    final onceki = p.join(klasor.path, YedekServisi.oncekiDosyaAdi);
    expect(YedekServisi.yedegiDenetle(onceki), isNull);
    final d = sql.sqlite3.open(onceki, mode: sql.OpenMode.readOnly);
    addTearDown(d.close);
    expect(d.select('SELECT ad_soyad FROM kariyer_profil').first['ad_soyad'], 'Yeni Ad');
  });

  test('SQLite olmayan dosya reddedilir', () async {
    final f = File(p.join(klasor.path, 'not.sqlite'));
    await f.writeAsString('bu bir veritabanı değil');
    expect(YedekServisi.yedegiDenetle(f.path), contains('SQLite'));
    await expectLater(servis().geriYukle(f.path), throwsA(isA<YedekHatasi>()));
  });

  test('başka bir programın SQLite dosyası reddedilir', () async {
    final yol = p.join(klasor.path, 'baska.sqlite');
    final d = sql.sqlite3.open(yol)..execute('CREATE TABLE notlar (id INTEGER)');
    d.close();
    expect(YedekServisi.yedegiDenetle(yol), 'Bu dosya bir ALC Software yedeği değil.');
  });

  test('daha yeni sürümden alınmış yedek reddedilir', () async {
    final yedek = p.join(klasor.path, 'yeni.sqlite');
    await servis().yedekAl(yedek);
    final d = sql.sqlite3.open(yedek)..userVersion = Veritabani.semaSurumu + 1;
    d.close();
    expect(YedekServisi.yedegiDenetle(yedek), contains('daha yeni'));
  });

  test('olmayan dosya ve programın kendi dosyası geri yüklenemez', () async {
    expect(YedekServisi.yedegiDenetle(p.join(klasor.path, 'yok.sqlite')), 'Dosya bulunamadı.');
    await db().ayarYaz('x', 'y');
    await expectLater(servis().geriYukle(dbYolu), throwsA(isA<YedekHatasi>()));
    // Veritabanı hâlâ açık ve çalışıyor.
    expect(await db().ayarOku('x'), 'y');
  });

  test('1. sürümden (ilanlardan önce) alınmış yedek geri yüklenir ve yeni tablolar eklenir', () async {
    final yedek = p.join(klasor.path, 'v1.sqlite');
    final d = sql.sqlite3.open(yedek)
      ..execute(_v1Semasi)
      ..execute("INSERT INTO kariyer_profil (id, ad_soyad, calisma_sekilleri) VALUES (1, 'Eski Sürüm', '[\"uzaktan\"]')")
      ..execute("INSERT INTO kariyer_beceri (ad, seviye) VALUES ('Flutter', 3)")
      ..userVersion = 1;
    d.close();
    expect(YedekServisi.yedegiDenetle(yedek), isNull);

    await db().ayarYaz('x', 'y');
    await servis().geriYukle(yedek);

    expect(await ad(), 'Eski Sürüm');
    final depo = IlanDeposu(db(), DateTime.now);
    expect(await depo.tumu(), isEmpty);
    await depo.kaynagiAc('remotive', false);
    expect((await depo.kaynakDurumlariniGetir()).single.acik, isFalse);
    final surum = await db().customSelect('PRAGMA user_version').getSingle();
    expect(surum.data.values.first, Veritabani.semaSurumu);
    expect(await FirmaDeposu(db(), DateTime.now).tumu(), isEmpty);
  });

  test('3. sürümden (taslaklardan önce) alınmış yedek geri yüklenir; firmalar kalır, taslak tablosu eklenir', () async {
    await FirmaDeposu(db(), DateTime.now).elleEkle(ad: 'Acme', webSitesi: 'acme.io');
    final yedek = p.join(klasor.path, 'v3.sqlite');
    await servis().yedekAl(yedek);
    final d = sql.sqlite3.open(yedek)
      ..execute('DROP TABLE kariyer_taslak')
      ..execute('DROP TABLE kariyer_basvuru')
      ..execute('DROP TABLE kariyer_cevap')
      ..execute('DROP TABLE gorev_adim')
      ..execute('DROP TABLE gorev')
      ..execute('DROP TABLE gorev_liste')
      ..userVersion = 3;
    d.close();

    await servis().geriYukle(yedek);

    expect((await FirmaDeposu(db(), DateTime.now).tumu()).single.ad, 'Acme');
    final taslaklar = TaslakDeposu(db(), DateTime.now);
    await taslaklar.ekle(
      KariyerTaslaklariCompanion.insert(tur: 'ilan', konu: const Value('Başvuru'), olusturma: DateTime(0), guncelleme: DateTime(0)),
    );
    expect((await taslaklar.tumu()).single.konu, 'Başvuru');
    final surum = await db().customSelect('PRAGMA user_version').getSingle();
    expect(surum.data.values.first, Veritabani.semaSurumu);
  });

  test('2. sürümden (firmalardan önce) alınmış yedek geri yüklenir; ilanlar kalır, firma tablosu eklenir', () async {
    await IlanDeposu(db(), DateTime.now).kaydet('remotive', const [HamIlan(kaynakIlanId: '1', baslik: 'Flutter Developer')]);
    final yedek = p.join(klasor.path, 'v2.sqlite');
    await servis().yedekAl(yedek);
    final d = sql.sqlite3.open(yedek)
      ..execute('DROP TABLE kariyer_firma')
      ..execute('DROP TABLE kariyer_taslak')
      ..execute('DROP TABLE kariyer_basvuru')
      ..execute('DROP TABLE kariyer_cevap')
      ..execute('DROP TABLE gorev_adim')
      ..execute('DROP TABLE gorev')
      ..execute('DROP TABLE gorev_liste')
      ..userVersion = 2;
    d.close();
    expect(YedekServisi.yedegiDenetle(yedek), isNull);

    await servis().geriYukle(yedek);

    expect((await IlanDeposu(db(), DateTime.now).tumu()).single.baslik, 'Flutter Developer');
    final firmalar = FirmaDeposu(db(), DateTime.now);
    await firmalar.elleEkle(ad: 'Acme', webSitesi: 'acme.io');
    expect((await firmalar.tumu()).single.alanAdi, 'acme.io');
    final surum = await db().customSelect('PRAGMA user_version').getSingle();
    expect(surum.data.values.first, Veritabani.semaSurumu);
  });

  test('4. sürümden (başvurulardan önce) alınmış yedek geri yüklenir; taslaklar kalır, başvuru tablosu eklenir', () async {
    await TaslakDeposu(db(), DateTime.now).ekle(
      KariyerTaslaklariCompanion.insert(tur: 'ilan', konu: const Value('Eski taslak'), olusturma: DateTime(0), guncelleme: DateTime(0)),
    );
    final yedek = p.join(klasor.path, 'v4.sqlite');
    await servis().yedekAl(yedek);
    final d = sql.sqlite3.open(yedek)
      ..execute('DROP TABLE kariyer_basvuru')
      ..execute('DROP TABLE kariyer_cevap')
      ..execute('ALTER TABLE kariyer_taslak DROP COLUMN basvuru_id')
      ..execute('DROP TABLE gorev_adim')
      ..execute('DROP TABLE gorev')
      ..execute('DROP TABLE gorev_liste')
      ..userVersion = 4;
    d.close();
    expect(YedekServisi.yedegiDenetle(yedek), isNull);

    await servis().geriYukle(yedek);

    final taslaklar = TaslakDeposu(db(), DateTime.now);
    final eski = (await taslaklar.tumu()).single;
    expect((eski.konu, eski.basvuruId), ('Eski taslak', null));
    final simdi = DateTime(2026, 12, 3);
    final id = await BasvuruDeposu(db(), () => simdi).ekle(
      KariyerBasvurulariCompanion.insert(tur: 'ilan', yontem: 'eposta', konu: const Value('Başvuru'), tarih: simdi, durumTarihi: simdi),
    );
    await taslaklar.ekle(
      KariyerTaslaklariCompanion.insert(tur: 'hatirlatma', basvuruId: Value(id), olusturma: DateTime(0), guncelleme: DateTime(0)),
    );
    expect((await taslaklar.hatirlatmaTaslagi(id))?.tur, 'hatirlatma');
    final surum = await db().customSelect('PRAGMA user_version').getSingle();
    expect(surum.data.values.first, Veritabani.semaSurumu);
  });
  test('5. sürümden (cevaplardan önce) alınmış yedek geri yüklenir; başvurular kalır, cevap tablosu eklenir', () async {
    final simdi = DateTime(2026, 12, 3);
    await BasvuruDeposu(db(), () => simdi).ekle(
      KariyerBasvurulariCompanion.insert(tur: 'ilan', yontem: 'eposta', konu: const Value('Eski başvuru'), tarih: simdi, durumTarihi: simdi),
    );
    final yedek = p.join(klasor.path, 'v5.sqlite');
    await servis().yedekAl(yedek);
    final d = sql.sqlite3.open(yedek)
      ..execute('DROP TABLE kariyer_cevap')
      ..execute('DROP TABLE gorev_adim')
      ..execute('DROP TABLE gorev')
      ..execute('DROP TABLE gorev_liste')
      ..userVersion = 5;
    d.close();

    await servis().geriYukle(yedek);

    final b = (await BasvuruDeposu(db(), () => simdi).tumu()).single;
    expect(b.konu, 'Eski başvuru');
    await CevapDeposu(db()).ekle(
      KariyerCevaplariCompanion.insert(basvuruId: b.id, kimden: 'ik@acme.io', tarih: simdi, mesajKimligi: '<a@acme.io>', eslesme: 'adres', bulunma: simdi),
    );
    expect((await CevapDeposu(db()).tumu()).single.basvuruId, b.id);
    final surum = await db().customSelect('PRAGMA user_version').getSingle();
    expect(surum.data.values.first, Veritabani.semaSurumu);
  });

  test('6. sürümden (görevlerden önce) alınmış yedek geri yüklenir; kariyer verisi kalır, görev tabloları eklenir', () async {
    await FirmaDeposu(db(), DateTime.now).elleEkle(ad: 'Acme', webSitesi: 'acme.io');
    final yedek = p.join(klasor.path, 'v6.sqlite');
    await servis().yedekAl(yedek);
    final d = sql.sqlite3.open(yedek)
      ..execute('DROP TABLE gorev_adim')
      ..execute('DROP TABLE gorev')
      ..execute('DROP TABLE gorev_liste')
      ..userVersion = 6;
    d.close();
    expect(YedekServisi.yedegiDenetle(yedek), isNull);

    await servis().geriYukle(yedek);

    expect((await FirmaDeposu(db(), DateTime.now).tumu()).single.ad, 'Acme');
    final gorevler = GorevDeposu(db(), DateTime.now);
    final liste = await gorevler.listeEkle(ad: 'Ev');
    final id = await gorevler.hizliEkle(const HizliGorev(baslik: 'çamaşır'), varsayilanListe: liste);
    await gorevler.adimEkle(id, 'yıka');
    expect(((await gorevler.bul(id))!.listeId, (await gorevler.gorevinAdimlari(id)).single.baslik), (liste, 'yıka'));
    final surum = await db().customSelect('PRAGMA user_version').getSingle();
    expect(surum.data.values.first, Veritabani.semaSurumu);
  });
}

/// İlk sürümün (0.1.0) şeması: ilan tabloları yok.
const _v1Semasi = '''
CREATE TABLE "ayarlar" ("anahtar" TEXT NOT NULL, "deger" TEXT NOT NULL, PRIMARY KEY ("anahtar"));
CREATE TABLE "kariyer_profil" ("id" INTEGER NOT NULL DEFAULT 1, "ad_soyad" TEXT NOT NULL DEFAULT '', "unvan" TEXT NOT NULL DEFAULT '', "eposta" TEXT NOT NULL DEFAULT '', "telefon" TEXT NOT NULL DEFAULT '', "konum" TEXT NOT NULL DEFAULT '', "github" TEXT NOT NULL DEFAULT '', "linkedin" TEXT NOT NULL DEFAULT '', "web_sitesi" TEXT NOT NULL DEFAULT '', "ozet_tr" TEXT NOT NULL DEFAULT '', "ozet_en" TEXT NOT NULL DEFAULT '', "hedef_roller" TEXT NOT NULL DEFAULT '[]', "calisma_sekilleri" TEXT NOT NULL DEFAULT '[]', "sehirler" TEXT NOT NULL DEFAULT '[]', "sehir_degistirmeye_acik" INTEGER NOT NULL DEFAULT 1 CHECK ("sehir_degistirmeye_acik" IN (0, 1)), "cv_tr" TEXT NOT NULL DEFAULT '', "cv_en" TEXT NOT NULL DEFAULT '', PRIMARY KEY ("id"));
CREATE TABLE "kariyer_beceri" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "ad" TEXT NOT NULL, "seviye" INTEGER NOT NULL DEFAULT 2, "es_anlamlilar" TEXT NOT NULL DEFAULT '[]', "sira" INTEGER NOT NULL DEFAULT 0);
CREATE TABLE "kariyer_proje" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "ad" TEXT NOT NULL, "baglanti" TEXT NOT NULL DEFAULT '', "teknolojiler" TEXT NOT NULL DEFAULT '[]', "anlatim_tr" TEXT NOT NULL DEFAULT '', "anlatim_en" TEXT NOT NULL DEFAULT '', "sira" INTEGER NOT NULL DEFAULT 0);
''';
