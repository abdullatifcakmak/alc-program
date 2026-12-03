import 'dart:convert';

import 'package:alc_program/core/saat.dart';
import 'package:alc_program/core/veritabani/veritabani.dart';
import 'package:alc_program/core/veritabani/veritabani_saglayici.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_adlari.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_puani.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_rehberleri.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_tarama.dart';
import 'package:alc_program/features/kariyer/firmalar/firma_veri.dart';
import 'package:alc_program/features/kariyer/firmalar/site_inceleme.dart';
import 'package:alc_program/features/kariyer/ilanlar/ilan_veri.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/ilanlar/tarama.dart';
import 'package:alc_program/features/kariyer/veri/kariyer_tablolari.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'yardimci.dart';

/// Uydurma bir site: yol → sayfa (int ise o durum kodu). Hangi adreslere gidildiği saklanır.
MockClient sahteSite(Map<String, Map<String, Object>> siteler, {List<String>? gidilen}) => MockClient((r) async {
  gidilen?.add(r.url.toString());
  final v = siteler[r.url.host.replaceFirst('www.', '')]?[r.url.path];
  if (v is int) return http.Response('', v);
  if (v is String) return http.Response.bytes(utf8.encode(v), 200, headers: {'content-type': 'text/html; charset=utf-8'});
  return http.Response('', 404);
});

const _acmeSitesi = <String, Object>{
  '/robots.txt': 'User-agent: *\nDisallow: /gizli\n',
  '/': '''<html><head><meta name="description" content="Acme yazılım geliştirme şirketi"></head><body>
    <p>Mobil uygulama ve web projeleri. Flutter ve PostgreSQL kullanıyoruz.</p>
    <a href="/kariyer">Kariyer</a> <a href="/iletisim">İletişim</a> <a href="/gizli/x">Kariyer gizli</a>
    <p>Bize yazın: info [at] acme.io</p></body></html>''',
  '/kariyer': '''<html><body><p>Açık pozisyonlar: Junior Flutter Developer. CV'nizi
    <a href="mailto:ik@acme.io">ik@acme.io</a> adresine gönderin. Ekip lideri: ali.veli@acme.io</p>
    <span class="__cf_email__" data-cfemail="422a300223212f276c2b2d">[email protected]</span></body></html>''',
  '/iletisim': '<html><body><p>Satış: satis@acme.io · Genel: info@acme.io</p></body></html>',
};

class SahteRehber extends FirmaRehberi {
  SahteRehber(this.firmalar, {this.siteler = const {}});
  List<HamFirma> firmalar;
  final Map<String, String> siteler;
  int sayac = 0;

  @override
  String get kimlik => 'rehber_sahte';
  @override
  String get ad => 'Sahte Teknopark';
  @override
  String get sehir => 'Ankara';
  @override
  String get aciklama => '';

  @override
  Future<List<HamFirma>> getir(TaramaBaglami b) async {
    sayac++;
    return firmalar;
  }

  @override
  Future<String> siteyiBul(http.Client istemci, HamFirmaAyrintisi f) async => siteler[f.rehberAyrintisi] ?? '';
}

void main() {
  group('firma adları', () {
    test('şirket türü ve ekler atılır, Türkçe harfler sadeleşir', () {
      expect(FirmaAdlari.normal('ALFA TREND TEKNOLOJİ A.Ş.'), 'alfa trend teknoloji');
      expect(FirmaAdlari.normal('Etiya Bilgi Teknolojileri San. ve Tic. A.Ş.'), 'etiya bilgi teknolojileri');
      expect(FirmaAdlari.normal('Öz Yazılım Ltd. Şti.'), 'oz yazilim');
    });

    test('kısa ad uzun adın başıysa aynı firma; yalnızca genel kelimeler yetmez', () {
      expect(FirmaAdlari.ayniMi('etiya', 'etiya bilgi teknolojileri'), isTrue);
      expect(FirmaAdlari.ayniMi('alfa trend', 'alfa beta'), isFalse);
      expect(FirmaAdlari.ayniMi('teknoloji', 'teknoloji yazilim'), isFalse);
      expect(FirmaAdlari.ayniMi('', 'acme'), isFalse);
    });

    test('web adresi düzenlenir; sosyal medya sayfası site sayılmaz', () {
      expect(FirmaAdlari.site('www.Firma.com.tr/tr/'), 'http://www.firma.com.tr');
      expect(FirmaAdlari.site('https://acme.io/hakkimizda'), 'https://acme.io');
      expect(FirmaAdlari.site('https://www.linkedin.com/company/acme'), '');
      expect(FirmaAdlari.site('#'), '');
      expect(FirmaAdlari.yazilimIsareti.hasMatch('Mobil Uygulama'), isTrue);
      expect(FirmaAdlari.yazilimIsareti.hasMatch('Ahşap Mobilya'), isFalse);
      expect(FirmaAdlari.alanAdi('https://www.firma.com.tr'), 'firma.com.tr');
    });
  });

  group('rehberler', () {
    test('ODTÜ: liste dosyasından ad ve site', () {
      final l = OdtuTeknokentRehberi.cozumle(jsonEncode([
        {'name': 'Acme Yazılım', 'url': 'acme.io'},
        {'name': ' ', 'url': 'bos.com'},
      ]));
      expect(l.single.ad, 'Acme Yazılım');
      expect(l.single.webSitesi, 'http://acme.io');
      expect(l.single.sehir, 'Ankara');
    });

    test('Cyberpark: yazılım dışı sektör alınmaz; sayfa sayısı bağlantılardan', () {
      const govde = '''
        <a href="https://acme.io"><div><h3 class="title">Acme</h3><p>Yazılım</p></div></a>
        <a href="https://maden.com.tr"><div><h3 class="title">Maden AŞ</h3><p>Madencilik</p></div></a>
        <a href="/firma-arsiv/2">2</a><a href="/firma-arsiv/14">14</a>''';
      final l = CyberparkRehberi.cozumle(govde);
      expect(l.map((f) => (f.ad, f.sektor, f.webSitesi)), [('Acme', 'Yazılım', 'https://acme.io')]);
      expect(CyberparkRehberi.sayfaSayisi(govde), 14);
    });

    test('İTÜ ARI: kartlardan ad ve numara; site ayrıntıdan', () {
      final l = AriTeknokentRehberi.cozumle('''
        <div class="company-card" data-row-id="304"><div class="company-card__title">ABİDOS A.Ş.</div>
          <div class="company-card__sector" title="Yazılım"></div></div>
        <div class="company-card" data-row-id="9"><div class="company-card__title">Tekstil Ltd</div>
          <div class="company-card__sector" title="Tekstil"></div></div>''');
      expect(l.map((f) => (f.ad, f.rehberAyrintisi)), [('ABİDOS A.Ş.', '304')]);
      expect(AriTeknokentRehberi.ayrintidanSite('{"company":{"website_url":"http:\\/\\/www.abidos.com.tr"}}'), 'http://www.abidos.com.tr');
      expect(AriTeknokentRehberi.ayrintidanSite('{"company":{"website_url":null,"website":null}}'), '');
    });

    test('Yıldız: logo kutularından ad ve site', () {
      final l = YildizTeknoparkRehberi.cozumle('''
        <div class="service-block_six"><a href="http://www.etiya.com"></a><div class="service-block_six-text">ETİYA</div></div>''');
      expect(l.map((f) => (f.ad, f.webSitesi)), [('ETİYA', 'http://www.etiya.com')]);
    });

    test('Hacettepe: site düz yazıdan ya da kurumsal e-postanın alan adından; ücretsiz e-posta sayılmaz', () {
      expect(
        HacettepeTeknokentRehberi.ayrintidanSite('<main><div>http://www.kuzeykod.com.tr</div><div>ad@gmail.com</div></main>'),
        'http://www.kuzeykod.com.tr',
      );
      expect(HacettepeTeknokentRehberi.ayrintidanSite('<main><div>kisi.adi@ornekbilisim.com.tr</div></main>'), 'https://ornekbilisim.com.tr');
      expect(HacettepeTeknokentRehberi.ayrintidanSite('<main><div>kisi@gmail.com</div></main><footer>info@hacettepe.edu.tr</footer>'), '');
    });
  });

  group('site inceleme', () {
    test('teknoloji adları: sıradan kelime olan "Go" ve "Git" yalnızca başka yazılışlarıyla bulunur', () {
      final b = TerimBulucu([('Go', ['Golang']), ('Git', []), ('Flutter', [])]);
      expect(b.bul("Let's go! Ana sayfaya git. Flutter ile mobil uygulama."), ['Flutter']);
      expect(b.bul('Golang mikroservisler'), ['Go']);
    });

    test('robots.txt: yalnızca herkese ya da bize yazılan yasaklar', () {
      expect(SiteInceleyici.robotsCozumle('User-agent: Googlebot\nDisallow: /\n\nUser-agent: *\nDisallow: /admin # yönetim\nAllow: /\n'), [
        '/admin',
      ]);
      expect(SiteInceleyici.robotsCozumle('User-agent: alc-software\nDisallow: /\n'), ['/']);
    });

    test('e-posta türü: kariyer ve genel adresler alınır, kişi ve satış adresleri alınmaz', () {
      expect(SiteInceleyici.epostaTuru('ik@acme.io'), EpostaTuru.kariyer);
      expect(SiteInceleyici.epostaTuru('Careers@acme.io'), EpostaTuru.kariyer);
      expect(SiteInceleyici.epostaTuru('kariyer.istanbul@acme.io'), EpostaTuru.kariyer);
      expect(SiteInceleyici.epostaTuru('info@acme.io'), EpostaTuru.genel);
      expect(SiteInceleyici.epostaTuru('ayse.kaya@acme.io'), isNull);
      expect(SiteInceleyici.epostaTuru('satis@acme.io'), isNull);
    });

    test('gizlenmiş adresler açılır: [at], (dot), %40 ve Cloudflare', () {
      expect(SiteInceleyici.cloudflareCoz('422a300223212f276c2b2d'), 'hr@acme.io');
      final l = SiteInceleyici.epostalariCikar(
        'jobs [at] acme (dot) io · <a href="mailto:careers%40acme.io">yaz</a> · <a href="/cdn-cgi/l/email-protection#422a300223212f276c2b2d">',
        'https://acme.io/kariyer',
      );
      expect(l.map((e) => e.adres), unorderedEquals(['jobs@acme.io', 'careers@acme.io', 'hr@acme.io']));
      expect(l.every((e) => e.sayfa == 'https://acme.io/kariyer'), isTrue);
    });

    test('kariyer bağlantısı: adresinde "kariyer" geçen önce; başka site ve uzun menü yazısı sayılmaz', () {
      final d = SiteInceleyici.sayfaAdaylari(
        html.parse('''
          <a href="/hakkimizda">Hakkımızda <span>Kariyer fırsatları, ekibimiz ve değerlerimiz hakkında her şey</span></a>
          <a href="https://www.kariyer.net/acme">Kariyer</a>
          <a href="/tr/kariyer#ust">Bize katılın</a>
          <a href="mailto:ik@acme.io">ik</a>
          <a href="/iletisim">İletişim</a>'''),
        Uri.parse('https://acme.io'),
      );
      expect(d.kariyer, 'https://acme.io/tr/kariyer');
      expect(d.iletisim, 'https://acme.io/iletisim');
    });

    test('site incelenir: e-postalar bulunduğu sayfayla, teknolojiler, kariyer sayfası, açık pozisyon', () async {
      final gidilen = <String>[];
      final i = SiteInceleyici(
        istemci: sahteSite({'acme.io': _acmeSitesi}, gidilen: gidilen),
        bekle: () async {},
        terimler: TerimBulucu([('Flutter', []), ('PostgreSQL', ['Postgres']), ('Kotlin', [])]),
      );
      final s = await i.incele('https://acme.io');

      expect(s.hata, '');
      expect(s.epostalar.map((e) => (e.adres, e.tur, e.sayfa)), [
        ('ik@acme.io', 'kariyer', 'https://acme.io/kariyer'),
        ('hr@acme.io', 'kariyer', 'https://acme.io/kariyer'),
        ('info@acme.io', 'genel', 'https://acme.io/'),
      ]);
      expect(s.teknolojiler, ['Flutter', 'PostgreSQL']);
      expect(s.yazilimFirmasi, isTrue);
      expect(s.kariyerSayfasi, 'https://acme.io/kariyer');
      expect(s.acikPozisyon, isTrue);
      expect(s.aciklama, 'Acme yazılım geliştirme şirketi');
      // robots.txt'in yasakladığı sayfaya gidilmez; en fazla ana sayfa + 2 sayfa.
      expect(gidilen.where((u) => u.contains('/gizli')), isEmpty);
      expect(gidilen.where((u) => !u.endsWith('robots.txt')).length, 3);
    });

    test('robots.txt bütün siteyi yasaklıyorsa ve site açılmıyorsa nedeni söylenir', () async {
      SiteInceleyici ins(Map<String, Object> site) =>
          SiteInceleyici(istemci: sahteSite({'acme.io': site}), bekle: () async {}, terimler: TerimBulucu(const []));
      expect((await ins({'/robots.txt': 'User-agent: *\nDisallow: /'}).incele('https://acme.io')).hata, contains('robots.txt'));
      expect((await ins({'/': 503}).incele('https://acme.io')).hata, contains('503'));
      expect((await ins({}).incele('acme')).hata, isNotEmpty);
    });
  });

  group('firma deposu', () {
    late Veritabani db;
    late FirmaDeposu depo;
    var simdi = DateTime(2026, 12, 2, 9);

    setUp(() async {
      db = testVeritabani();
      await ornekProfiliYaz(db);
      simdi = DateTime(2026, 12, 2, 9);
      depo = FirmaDeposu(db, () => simdi);
    });
    tearDown(() => db.close());

    test('aynı firma iki rehberde: alan adından ya da addan birleşir, boş alanlar dolar', () async {
      expect(
        await depo.rehberFirmalariniKaydet('rehber_a', const [
          HamFirma(ad: 'Acme Yazılım A.Ş.', webSitesi: 'https://www.acme.io', sehir: 'Ankara'),
          HamFirma(ad: 'Beta Bilişim Ltd. Şti.', sehir: 'Ankara'),
        ]),
        2,
      );
      expect(
        await depo.rehberFirmalariniKaydet('rehber_b', const [
          HamFirma(ad: 'ACME YAZILIM TEKNOLOJİ', webSitesi: 'acme.io', sektor: 'Yazılım'),
          HamFirma(ad: 'Beta Bilişim', webSitesi: 'beta.com.tr'),
          HamFirma(ad: 'Gama'),
        ]),
        1,
      );
      final l = await depo.tumu();
      expect(l.map((f) => f.ad), ['Acme Yazılım A.Ş.', 'Beta Bilişim Ltd. Şti.', 'Gama']);
      expect(l[0].kaynaklar, ['rehber_a', 'rehber_b']);
      expect(l[0].sektor, 'Yazılım');
      expect((l[1].webSitesi, l[1].alanAdi), ('http://beta.com.tr', 'beta.com.tr'));
    });

    test('Türkiye ilanlarındaki firmalar eklenir; var olana "ilan" kaynağı yazılır', () async {
      await depo.rehberFirmalariniKaydet('rehber_a', const [HamFirma(ad: 'Acme Yazılım A.Ş.', webSitesi: 'acme.io')]);
      final ilanlar = IlanDeposu(db, () => simdi);
      await ilanlar.kaydet('linkedin', const [
        HamIlan(kaynakIlanId: '1', baslik: 'Flutter Developer', firma: 'Acme Yazılım', konum: 'İstanbul, Türkiye'),
        HamIlan(kaynakIlanId: '2', baslik: 'Backend Developer', firma: 'Delta Teknoloji A.Ş.', konum: 'Ankara, Türkiye'),
      ]);
      await ilanlar.kaydet('remotive', const [HamIlan(kaynakIlanId: '3', baslik: 'Go Developer', firma: 'Uzak Inc')]);

      expect(await depo.ilanFirmalariniEkle(await ilanlar.tumu()), 1);
      final l = await depo.tumu();
      expect(l.map((f) => (f.ad, f.sehir)), [('Acme Yazılım A.Ş.', ''), ('Delta Teknoloji A.Ş.', 'Ankara')]);
      expect(l.map((f) => f.kaynaklar), [
        ['rehber_a', 'ilan'],
        ['ilan'],
      ]);
      expect(await depo.ilanFirmalariniEkle(await ilanlar.tumu()), 0);
    });

    test('elle eklenen firma: aynısı varsa yeniden eklenmez', () async {
      final a = await depo.elleEkle(ad: 'Acme', webSitesi: 'acme.io', sehir: 'İzmir');
      expect(a.yeni, isTrue);
      final b = await depo.elleEkle(ad: 'Başka Ad', webSitesi: 'https://www.acme.io/tr');
      expect((b.id, b.yeni), (a.id, false));
      expect((await depo.bul(a.id))!.kaynaklar, ['elle']);
    });

    test('inceleme sırası: ilgilenilen, ilanı olan, yazılım adlı önce; geçilen ve yeni incelenen sıraya girmez', () async {
      await depo.rehberFirmalariniKaydet('r', const [
        HamFirma(ad: 'Ahşap Mobilya', webSitesi: 'mobilya.com'),
        HamFirma(ad: 'Kod Yazılım', webSitesi: 'kod.com'),
        HamFirma(ad: 'Sitesiz Firma'),
        HamFirma(ad: 'Geçilen Yazılım', webSitesi: 'gecilen.com'),
        HamFirma(ad: 'Zeta Makine', webSitesi: 'zeta.com'),
        HamFirma(ad: 'İncelenmiş Yazılım', webSitesi: 'incelenmis.com'),
      ]);
      Future<int> id(String ad) async => (await depo.tumu()).firstWhere((f) => f.ad == ad).id;
      await depo.durumYaz(await id('Zeta Makine'), FirmaDurumu.ilgileniyorum);
      await depo.durumYaz(await id('Geçilen Yazılım'), FirmaDurumu.gecildi);
      await depo.incelemeyiYaz(await id('İncelenmiş Yazılım'), const SiteBilgisi());

      expect((await depo.incelemeSirasi(10)).map((f) => f.ad), ['Zeta Makine', 'Kod Yazılım', 'Ahşap Mobilya']);
      expect((await depo.incelemeSirasi(1)).map((f) => f.ad), ['Zeta Makine']);

      simdi = simdi.add(const Duration(days: 61));
      expect((await depo.incelemeSirasi(10)).map((f) => f.ad), contains('İncelenmiş Yazılım'));
    });

    test('okunamayan sitede eski bulgular kalır; site değişince inceleme silinir', () async {
      final id = (await depo.elleEkle(ad: 'Acme', webSitesi: 'acme.io')).id;
      const e = FirmaEpostasi(adres: 'ik@acme.io', tur: 'kariyer', sayfa: 'https://acme.io/kariyer');
      await depo.incelemeyiYaz(id, const SiteBilgisi(epostalar: [e], teknolojiler: ['Flutter'], yazilimFirmasi: true));
      await depo.incelemeyiYaz(id, const SiteBilgisi(hata: 'Bağlanılamadı'));
      var f = (await depo.bul(id))!;
      expect(f.epostalar, [e]);
      expect(f.teknolojiler, ['Flutter']);
      expect(f.incelemeHatasi, 'Bağlanılamadı');

      await depo.siteYaz(id, 'yeni-acme.com');
      f = (await depo.bul(id))!;
      expect((f.webSitesi, f.incelemeTarihi, f.yazilimFirmasi), ('http://yeni-acme.com', null, null));
      expect(f.epostalar, isEmpty);
    });

    test('ilanın firması dizinde bulunur; e-postası varsa ilana verilir', () async {
      final id = (await depo.elleEkle(ad: 'Acme Yazılım A.Ş.', webSitesi: 'acme.io')).id;
      await depo.incelemeyiYaz(
        id,
        const SiteBilgisi(epostalar: [FirmaEpostasi(adres: 'ik@acme.io', tur: 'kariyer', sayfa: 'https://acme.io/kariyer')]),
      );
      final dizin = FirmaDizini(await depo.tumu());
      expect(dizin.bul('ACME YAZILIM')?.id, id);
      expect(dizin.bul('Acme'), isNotNull);
      expect(dizin.bul('Beta Yazılım'), isNull);
      await IlanDeposu(db, () => simdi).kaydet('linkedin', const [HamIlan(kaynakIlanId: '1', baslik: 'Dev', firma: 'Acme')]);
      final ilan = (await IlanDeposu(db, () => simdi).tumu()).single;
      expect(ilanFirmaEpostasi(dizin, ilan)?.adres, 'ik@acme.io');
    });
  });

  group('firma puanı', () {
    late Veritabani db;
    late FirmaDeposu depo;
    late FirmaPuanlayici puanlayici;

    setUp(() async {
      db = testVeritabani();
      await ornekProfiliYaz(db);
      depo = FirmaDeposu(db, () => sabitZaman);
      puanlayici = FirmaPuanlayici(
        profil: await db.select(db.kariyerProfili).getSingle(),
        beceriler: await db.select(db.kariyerBecerileri).get(),
      );
    });
    tearDown(() => db.close());

    Future<Firma> firma(String ad, {SiteBilgisi? site, String sehir = ''}) async {
      final id = (await depo.elleEkle(ad: ad, webSitesi: '$ad.com', sehir: sehir)).id;
      if (site != null) await depo.incelemeyiYaz(id, site);
      return (await depo.bul(id))!;
    }

    test('becerilerin sitesinde geçmesi, yazılım işi ve açık ilan puanı yükseltir; nedeni yazılır', () async {
      final iyi = puanlayici.hesapla(
        await firma(
          'iyi',
          site: const SiteBilgisi(
            teknolojiler: ['Flutter', 'Postgres', 'NestJS', 'Kotlin'],
            yazilimFirmasi: true,
            epostalar: [FirmaEpostasi(adres: 'ik@iyi.com', tur: 'kariyer', sayfa: '')],
          ),
        ),
        ilanSayisi: 2,
      );
      expect(iyi.puan, 100);
      expect(iyi.eslesenler, ['Flutter', 'NestJS', 'PostgreSQL']);
      expect(iyi.neden, 'Flutter, NestJS, PostgreSQL sitesinde geçiyor · yazılım geliştiriyor · 2 açık ilanı var · kariyer e-postası bulundu');

      final zayif = puanlayici.hesapla(await firma('zayif', site: const SiteBilgisi(teknolojiler: ['Kotlin'], yazilimFirmasi: false)));
      expect(zayif.puan, lessThan(25));
      expect(zayif.neden, contains('becerilerinden hiçbiri geçmiyor'));

      final bilinmiyor = puanlayici.hesapla(await firma('Bilinmeyen Yazılım'));
      expect(bilinmiyor.neden, startsWith('site henüz incelenmedi · adı/sektörü yazılım'));
      expect(bilinmiyor.puan, inInclusiveRange(30, 60));
    });

    test('şehir değiştirmeye kapalıyken seçilmeyen şehirdeki firmanın puanı düşer', () async {
      await (db.update(db.kariyerProfili)).write(
        const KariyerProfiliCompanion(sehirler: Value(['İstanbul']), sehirDegistirmeyeAcik: Value(false)),
      );
      final p = FirmaPuanlayici(profil: await db.select(db.kariyerProfili).getSingle(), beceriler: const []);
      const site = SiteBilgisi(yazilimFirmasi: true);
      final ist = p.hesapla(await firma('a', site: site, sehir: 'İstanbul'));
      final ank = p.hesapla(await firma('b', site: site, sehir: 'Ankara'));
      expect(ank.puan, (ist.puan * 0.6).round());
      expect(ank.neden, endsWith('seçtiğin şehirlerde değil'));
    });
  });

  group('firma taraması', () {
    late Veritabani db;
    late ProviderContainer k;
    late SahteRehber rehber;
    late DateTime simdi;

    setUp(() async {
      db = testVeritabani();
      await ornekProfiliYaz(db);
      simdi = DateTime(2026, 12, 2, 9);
      rehber = SahteRehber(
        const [
          HamFirma(ad: 'Acme Yazılım A.Ş.', webSitesi: 'https://www.acme.io', sehir: 'Ankara'),
          HamFirma(ad: 'Beta Bilişim', rehberAyrintisi: '7', sehir: 'Ankara'),
        ],
        siteler: {'7': 'https://beta.com.tr'},
      );
      k = ProviderContainer(
        overrides: [
          veritabaniProvider.overrideWithValue(db),
          saatProvider.overrideWithValue(() => simdi),
          firmaRehberleriProvider.overrideWithValue([rehber]),
          bekleProvider.overrideWithValue((_) async {}),
          httpIstemciProvider.overrideWithValue(sahteSite({'acme.io': _acmeSitesi, 'beta.com.tr': {'/': 500}})),
        ],
      );
      k.listen(firmaTaramaProvider, (_, _) {});
      await IlanDeposu(db, () => simdi).kaydet('linkedin', const [
        HamIlan(kaynakIlanId: '1', baslik: 'Flutter Developer', firma: 'Gama Yazılım', konum: 'İzmir, Türkiye'),
      ]);
    });

    tearDown(() async {
      k.dispose();
      await db.close();
    });

    test('rehber okunur, ilan firmaları eklenir, siteler incelenir; özet söylenir', () async {
      final ozet = await k.read(firmaTaramaProvider.notifier).tara();
      expect(ozet, '1 rehber okundu, 3 yeni firma, 2 firmanın sitesi incelendi, 1 firmada e-posta bulundu.');

      final l = {for (final f in await FirmaDeposu(db, () => simdi).tumu()) f.ad: f};
      expect(l.keys, unorderedEquals(['Acme Yazılım A.Ş.', 'Beta Bilişim', 'Gama Yazılım']));
      expect(l['Acme Yazılım A.Ş.']!.epostalar.first.adres, 'ik@acme.io');
      expect(l['Acme Yazılım A.Ş.']!.incelemeTarihi, simdi);
      // Sitesi rehberin ayrıntısından bulundu, ama açılmadı: hata yazılır, site saklanır.
      expect(l['Beta Bilişim']!.webSitesi, 'https://beta.com.tr');
      expect(l['Beta Bilişim']!.incelemeHatasi, contains('500'));
      // Sitesi bilinmeyen ilan firması sıraya girmez.
      expect(l['Gama Yazılım']!.incelemeTarihi, isNull);

      final d = (await IlanDeposu(db, () => simdi).kaynakDurumlariniGetir()).single;
      expect((d.kimlik, d.sonBulunan, d.sonTarama), ('rehber_sahte', 2, simdi));
      expect(k.read(firmaTaramaProvider).calisiyor, isFalse);
    });

    test('rehber ayda bir okunur; incelenen site 60 gün beklemeden yeniden incelenmez', () async {
      await k.read(firmaTaramaProvider.notifier).tara();
      simdi = simdi.add(const Duration(days: 3));
      expect(await k.read(firmaTaramaProvider.notifier).tara(), 'yeni firma yok.');
      expect(rehber.sayac, 1);

      simdi = simdi.add(const Duration(days: 30));
      rehber.firmalar = [...rehber.firmalar, const HamFirma(ad: 'Yeni Kod')];
      expect(await k.read(firmaTaramaProvider.notifier).tara(), '1 rehber okundu, 1 yeni firma.');
    });

    test('kapatılan rehber okunmaz; rehber hatası özette ve durumda görünür', () async {
      await IlanDeposu(db, () => simdi).kaynagiAc('rehber_sahte', false);
      expect(await k.read(firmaTaramaProvider.notifier).tara(), '1 yeni firma.');
      expect(rehber.sayac, 0);

      await IlanDeposu(db, () => simdi).kaynagiAc('rehber_sahte', true);
      final hatali = _HataliRehber();
      k.updateOverrides([
        veritabaniProvider.overrideWithValue(db),
        saatProvider.overrideWithValue(() => simdi),
        firmaRehberleriProvider.overrideWithValue([hatali]),
        bekleProvider.overrideWithValue((_) async {}),
        httpIstemciProvider.overrideWithValue(sahteSite({})),
      ]);
      final ozet = await k.read(firmaTaramaProvider.notifier).tara();
      expect(ozet, contains('Hatalı Teknopark: site kapalı'));
      final d = (await IlanDeposu(db, () => simdi).kaynakDurumlariniGetir()).firstWhere((d) => d.kimlik == 'rehber_hatali');
      expect(d.sonHata, 'site kapalı');
    });

    test('tek firmanın sitesi hemen incelenir', () async {
      final depo = FirmaDeposu(db, () => simdi);
      final id = (await depo.elleEkle(ad: 'Acme', webSitesi: 'acme.io')).id;
      expect(await k.read(firmaTaramaProvider.notifier).tekFirmayiIncele(id), 'Site incelendi; 3 e-posta adresi bulundu.');
      final sitesiz = (await depo.elleEkle(ad: 'Sitesiz')).id;
      expect(await k.read(firmaTaramaProvider.notifier).tekFirmayiIncele(sitesiz), startsWith('Web sitesi bilinmiyor'));
    });
  });
}

class _HataliRehber extends SahteRehber {
  _HataliRehber() : super(const []);
  @override
  String get kimlik => 'rehber_hatali';
  @override
  String get ad => 'Hatalı Teknopark';
  @override
  Future<List<HamFirma>> getir(TaramaBaglami b) async => throw const KaynakHatasi('site kapalı');
}
