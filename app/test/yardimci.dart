import 'package:alc_program/core/saat.dart';
import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/core/veritabani/veritabani_saglayici.dart';
import 'package:alc_program/core/yonlendirme/router.dart';
import 'package:alc_program/features/kariyer/basvurular/gelen_kutusu.dart';
import 'package:alc_program/features/kariyer/basvurular/gonderim.dart';
import 'package:alc_program/features/kariyer/basvurular/gonderim_ayarlari.dart';
import 'package:alc_program/features/kariyer/basvurular/mail_gonderici.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/taslaklar/yazi_ayarlari.dart';
import 'package:alc_program/features/kariyer/taslaklar/yazi_ureticiler.dart';
import 'package:alc_program/main.dart';
import 'package:alc_program/shared/masaustu.dart';
import 'package:drift/drift.dart' show DatabaseConnection, Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

/// Bellekte, akışları hemen kapanan veritabanı (widget testlerinde bekleyen zamanlayıcı kalmasın).
Veritabani testVeritabani() =>
    Veritabani(DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true));

/// Testlerdeki uydurma profil (gerçek kişi değil). Program ilk açılışta boş profille başlar.
Future<void> ornekProfiliYaz(Veritabani db) async {
  await db.into(db.kariyerProfili).insertOnConflictUpdate(
    const KariyerProfiliCompanion(
      id: Value(1),
      adSoyad: Value('Deniz Yılmaz'),
      unvan: Value('Full Stack Developer'),
      eposta: Value('deniz@ornek.com'),
      github: Value('https://github.com/ornek'),
      hedefRoller: Value(['Full Stack Developer', 'Backend Developer']),
      calismaSekilleri: Value(['yerinde', 'hibrit', 'uzaktan']),
      ozetTr: Value('Örnek tanıtım.'),
      ozetEn: Value('Sample summary.'),
      cvTr: Value(r'C:\cv\deniz-tr.pdf'),
      cvEn: Value(r'C:\cv\deniz-en.pdf'),
    ),
  );
  const beceriler = <(String, int, List<String>)>[
    ('Flutter', 3, []),
    ('NestJS', 3, ['Nest.js']),
    ('Laravel', 3, []),
    ('PostgreSQL', 3, ['Postgres']),
    ('Java', 1, []),
  ];
  for (final (i, (ad, seviye, es)) in beceriler.indexed) {
    await db.into(db.kariyerBecerileri).insert(
      KariyerBecerileriCompanion.insert(ad: ad, seviye: Value(seviye), esAnlamlilar: Value(es), sira: Value(i)),
    );
  }
  for (final (i, ad) in ['Örnek Proje', 'İkinci Proje'].indexed) {
    await db.into(db.kariyerProjeleri).insert(
      KariyerProjeleriCompanion.insert(
        ad: ad,
        teknolojiler: const Value(['Flutter']),
        anlatimTr: Value('$ad anlatımı.'),
        anlatimEn: Value('$ad description.'),
        sira: Value(i),
      ),
    );
  }
}

/// Dosya pencereleri ve dosya açma yerine: ne seçileceği önceden verilir, açılanlar kaydedilir.
class SahteMasaustu implements Masaustu {
  String? kaydetmeYeri;
  String? secilecekDosya;
  final acilanlar = <String>[];
  final sorulanUzantilar = <List<String>>[];

  @override
  Future<String?> kaydetmeYeriSor({required String oneriAd, required String turAdi, required List<String> uzantilar}) async =>
      kaydetmeYeri;

  @override
  Future<String?> dosyaSec({required String turAdi, required List<String> uzantilar}) async {
    sorulanUzantilar.add(uzantilar);
    return secilecekDosya;
  }

  @override
  Future<bool> ac(String yolVeyaAdres) async {
    acilanlar.add(yolVeyaAdres);
    return true;
  }
}

/// 2 Aralık 2026 Çarşamba, 20.00.
final sabitZaman = DateTime(2026, 12, 2, 20);

class AcikUygulama {
  AcikUygulama(this.kapsayici, this.db, this.masaustu);
  final ProviderContainer kapsayici;
  final Veritabani db;
  final SahteMasaustu masaustu;

  /// Açık sayfanın adresi (sorgu dahil).
  String get konum => kapsayici.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();

  Future<void> git(WidgetTester t, String konum) async {
    kapsayici.read(routerProvider).go(konum);
    await t.pumpAndSettle();
  }
}

/// Uygulamayı bellekteki veritabanıyla açar ve [konum]'a gider.
Future<AcikUygulama> uygulamayiAc(
  WidgetTester t, {
  String konum = '/',
  Size boyut = const Size(1440, 960),
  List<Override> ek = const [],
  Future<void> Function(Veritabani db)? hazirla,
  String? claudeYolu,
  KomutCalistirici? komut,
  BellekAnahtarDeposu? anahtarlar,
  SahteGonderici? gonderici,
  bool Function(String)? dosyaVarMi,
  SahteGelenKutusu? gelenKutusu,
}) async {
  await turkceyiHazirla();
  t.view.physicalSize = boyut;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);

  final db = testVeritabani();
  addTearDown(db.close);
  await ornekProfiliYaz(db);
  await hazirla?.call(db);
  final masaustu = SahteMasaustu();
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        veritabaniProvider.overrideWithValue(db),
        masaustuProvider.overrideWithValue(masaustu),
        saatProvider.overrideWithValue(() => sabitZaman),
        // Testte bilgisayardaki Claude Code'a ve Windows'un korumalı deposuna dokunulmaz.
        claudeYoluProvider.overrideWith((ref) async => claudeYolu),
        komutCalistiriciProvider.overrideWithValue(komut ?? _komutYok),
        anahtarDeposuProvider.overrideWithValue(anahtarlar ?? BellekAnahtarDeposu()),
        // Testte Gmail'e bağlanılmaz, mailler arasında beklenmez, CV dosyası var sayılır.
        mailGondericiProvider.overrideWithValue(gonderici ?? SahteGonderici()),
        gelenKutusuProvider.overrideWithValue(gelenKutusu ?? SahteGelenKutusu()),
        beklemeProvider.overrideWithValue((_) async {}),
        dosyaVarMiProvider.overrideWithValue(dosyaVarMi ?? (_) => true),
        ...ek,
      ],
      child: const AlcUygulamasi(),
    ),
  );
  await t.pumpAndSettle();
  final kapsayici = ProviderScope.containerOf(t.element(find.byType(AlcUygulamasi)));
  final acik = AcikUygulama(kapsayici, db, masaustu);
  if (konum != '/') await acik.git(t, konum);
  return acik;
}

/// Ne döndüreceği önceden verilen kaynak; kaç kez tarandığını ve aldığı bağlamı saklar.
class SahteKaynak extends IlanKaynagi {
  SahteKaynak(this.kimlik, {this.aralik = const Duration(hours: 3), this.ilanlar = const [], this.hata});

  @override
  final String kimlik;
  final Duration aralik;
  List<HamIlan> ilanlar;
  Object? hata;
  int sayac = 0;
  TaramaBaglami? sonBaglam;

  @override
  String get ad => 'Sahte $kimlik';
  @override
  String get aciklama => '';
  @override
  Duration get enAzAralik => aralik;

  @override
  Future<List<HamIlan>> getir(TaramaBaglami b) async {
    sayac++;
    sonBaglam = b;
    if (hata != null) throw hata!;
    return ilanlar;
  }
}

HamIlan ham(String id, String baslik, {String aciklama = '', String calismaSekli = ''}) =>
    HamIlan(kaynakIlanId: id, baslik: baslik, aciklama: aciklama, calismaSekli: calismaSekli, baglanti: 'https://ornek.com/$id');

/// Bellekteki anahtar deposu (Windows'un korumalı deposu yerine).
class BellekAnahtarDeposu implements AnahtarDeposu {
  final degerler = <String, String>{};
  @override
  Future<String?> oku(String anahtar) async => degerler[anahtar];
  @override
  Future<void> yaz(String anahtar, String deger) async => degerler[anahtar] = deger;
  @override
  Future<void> sil(String anahtar) async => degerler.remove(anahtar);
}

Future<KomutSonucu> _komutYok(String exe, List<String> args, {required String girdi, required Duration zamanAsimi}) =>
    throw StateError('Testte komut çalıştırılmaz');

/// Gmail yerine: gönderilen mailleri saklar; [hata] verilirse onu fırlatır.
class SahteGonderici implements MailGonderici {
  final giden = <GidenMail>[];
  final sifreler = <String>[];
  GonderimHatasi? hata;

  @override
  Future<void> gonder(GidenMail mail, {required String sifre}) async {
    if (hata != null) throw hata!;
    giden.add(mail);
    sifreler.add(sifre);
  }
}

/// Gönderim ayarları hazır: uydurma Gmail adresi ve uygulama şifresi.
const testGmail = 'deniz.yilmaz@example.com';

Future<void> gonderimiAyarla(Veritabani db, BellekAnahtarDeposu anahtarlar, {int? sinir}) async {
  await db.ayarYaz('kariyer.gonderim.eposta', testGmail);
  if (sinir != null) await db.ayarYaz('kariyer.gonderim.gunluk_sinir', '$sinir');
  anahtarlar.degerler[gmailSifresi] = 'abcdefghijklmnop';
}

/// Gmail'in gelen kutusu yerine: verilen mailleri döndürür, aldığı istekleri saklar.
class SahteGelenKutusu implements GelenKutusu {
  List<GelenMail> mailler = [];
  GelenKutusuHatasi? hata;
  final istekler = <({DateTime since, int? uidGecerliligi, int? sonUid})>[];

  @override
  Future<GelenKutusuSonucu> oku({
    required String eposta,
    required String sifre,
    required DateTime since,
    int? uidGecerliligi,
    int? sonUid,
  }) async {
    istekler.add((since: since, uidGecerliligi: uidGecerliligi, sonUid: sonUid));
    if (hata != null) throw hata!;
    final yeni = mailler.where((m) => sonUid == null || m.uid > sonUid).toList();
    final son = mailler.isEmpty ? sonUid : mailler.map((m) => m.uid).reduce((a, b) => a > b ? a : b);
    return GelenKutusuSonucu(mailler: yeni, uidGecerliligi: 7, sonUid: son);
  }
}
