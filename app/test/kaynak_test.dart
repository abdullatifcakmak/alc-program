import 'dart:convert';

import 'package:alc_program/features/kariyer/ilanlar/ilan_diyaloglari.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/hn_kaynagi.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/ilan_sayfasi.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/kaynak_temeli.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/turkiye_kaynaklari.dart';
import 'package:alc_program/features/kariyer/ilanlar/kaynaklar/uzaktan_kaynaklari.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// Örnek yanıtlar elle yazıldı (gerçek sitelerden kopyalanmadı); yalnızca biçimleri gerçeğe uyuyor.

const _remotive = '''
{"jobs": [{"id": 101, "url": "https://remotive.com/remote-jobs/software-dev/flutter-101", "title": " Flutter Developer ",
  "company_name": "Örnek Ltd", "tags": ["flutter", "dart"], "publication_date": "2026-11-30T10:00:00",
  "candidate_required_location": "Worldwide", "salary": "\$40k - \$50k", "description": "<p>Build apps with <b>Flutter</b>.</p>"}]}''';

const _remoteOk = '''
[{"legal": "API koşulları"},
 {"id": "202", "position": "Backend Engineer", "company": "Acme", "location": "Europe", "url": "https://remoteok.com/remote-jobs/202",
  "description": "NestJS &amp; Postgres", "salary_min": 40000, "salary_max": 60000, "tags": ["backend"], "date": "2026-12-01T08:00:00+00:00"}]''';

String _rss(List<String> ogeler) => '<?xml version="1.0"?><rss version="2.0"><channel><title>WWR</title>${ogeler.join()}</channel></rss>';

String _wwrOgesi(String id, String baslik) => '''
<item><title>$baslik</title><region>Anywhere in the World</region><skills>Flutter, Dart</skills>
<pubDate>Wed, 02 Dec 2026 13:40:20 +0000</pubDate><link>https://weworkremotely.com/remote-jobs/$id</link>
<guid>https://weworkremotely.com/remote-jobs/$id</guid><description>&lt;p&gt;Flutter işi&lt;/p&gt;</description></item>''';

const _jobicy = '''
{"jobs": [{"id": 303, "url": "https://jobicy.com/jobs/303", "jobTitle": "Full Stack &amp; Mobile Developer", "companyName": "Beta",
  "jobGeo": "EMEA", "jobLevel": "Midweight", "jobType": ["full-time"], "jobDescription": "<p>Laravel + Flutter</p>",
  "pubDate": "2026-12-01 09:00:00", "salaryMin": 3000, "salaryMax": 4000, "salaryCurrency": "EUR", "salaryPeriod": "monthly"}]}''';

String _linkedinKart(String id, String baslik) => '''
<li><div class="base-card base-search-card job-search-card" data-entity-urn="urn:li:jobPosting:$id">
  <a class="base-card__full-link" href="https://tr.linkedin.com/jobs/view/x-$id?position=1&amp;refId=abc"><span class="sr-only">$baslik</span></a>
  <div class="base-search-card__info"><h3 class="base-search-card__title"> $baslik </h3>
  <h4 class="base-search-card__subtitle"><a href="#"> Örnek Yazılım </a></h4>
  <div class="base-search-card__metadata"><span class="job-search-card__location"> İstanbul, Türkiye </span>
  <time class="job-search-card__listdate" datetime="2026-11-28">4 gün önce</time></div></div></div></li>''';

const _linkedinAyrinti = '''
<section><div class="description__text"><div class="show-more-less-html__markup"><p>Flutter ve <strong>NestJS</strong> bilen.</p><ul><li>2 yıl deneyim</li></ul></div></div>
<ul class="description__job-criteria-list">
<li><h3 class="description__job-criteria-subheader">Seniority level</h3><span class="description__job-criteria-text">Entry level</span></li>
<li><h3 class="description__job-criteria-subheader">Employment type</h3><span class="description__job-criteria-text">Full-time</span></li>
</ul></section>''';

const _elemanListe = '''
<html><body>
<div class="c-box__body ilan_listeleme_bol " id="ilan_id_4801522"> <a href="https://www.eleman.net/is-ilani/yazilimci-i4801522" target="_blank">
<h3 class="c-showcase-box__title">Yazılımcı <div class="ilantik-grubu">ACİL</div></h3><div class="l-flex"><span class="c-showcase-box__body">
<span class="c-showcase-box__subtitle"><i class="hgi"></i> Örnek Bilgisayar <br> <i class="hgi"></i> İzmir - Konak</span>
<span class="c-showcase-box__text">Yemek</span><span class="c-showcase-box__text">Yazılımcı arıyoruz, 3-4 yıl deneyim...</span></span></div></a></div>
<div class="c-box__body ilan_listeleme_bol " id="ilan_id_4807396"> <a href="https://www.eleman.net/is-ilani/bilgisayar-muhendisi-i4807396">
<h3 class="c-showcase-box__title">Bilgisayar Mühendisi</h3><span class="c-showcase-box__subtitle">Deneme AŞ <br> Ankara - Çankaya</span></a></div>
</body></html>''';

// Satır sonu JSON metninin içinde kalmış: bazı siteler böyle yazıyor.
const _elemanAyrinti = '''
<html><head><script type="application/ld+json">{"@context":"http://schema.org","@type":"JobPosting","title":"Yazılımcı","datePosted":"2026-11-25 18:23:08",
"description":"Laravel bilen&lt;br /&gt;- 3 yıl deneyim&lt;br /&gt;İletişim: ik@ornekbilgisayar.com","employmentType":"Tam Zamanlı",
"jobLocation":{"@type":"Place","address":[{"@type":"PostalAddress","addressLocality":"İzmir,Konak","addressRegion":"İzmir","addressCountry":"TR"}]
},"hiringOrganization":{"@type":"Organization","name":"Örnek Bilgisayar"},"occupationalCategory":"
"}</script></head><body></body></html>''';

const _hnArama = '''
{"hits": [{"objectID": "900", "title": "Ask HN: Who wants to be hired? (December 2026)"},
          {"objectID": "901", "title": "Ask HN: Who is hiring? (December 2026)"}]}''';

const _hnKonu = '''
{"id": 901, "children": [
  {"id": 1001, "created_at": "2026-12-01T17:00:00.000Z", "text": "Örnek Co | Senior Flutter Engineer | Berlin or REMOTE (EU) | Full-time | \\u20ac80k-100k<p>We build apps. Email jobs@ornek.co</p>"},
  {"id": 1002, "created_at": "2026-12-01T18:00:00.000Z", "text": "Is anyone hiring juniors?"},
  {"id": 1003, "created_at": "2026-12-01T18:00:00.000Z", "text": null},
  {"id": 1004, "created_at": "2026-12-01T19:00:00.000Z", "text": "Acme | Backend Developer (NestJS) | ONSITE | Istanbul<p>Details</p>"},
  {"id": 1005, "created_at": "2026-12-01T19:00:00.000Z", "text": "ONSITE | Delta (Series B) | San Francisco, CA | Full-time<p>Many roles</p>"},
  {"id": 1006, "created_at": "2026-12-01T19:00:00.000Z", "text": "Founding engineer | Tasarım AŞ | REMOTE (EU)<p>x</p>"}
]}''';

/// Adrese göre yanıt veren sahte istemci; istenen adresleri kaydeder.
class _SahteSite {
  _SahteSite(this.yanitlar);
  final Map<String, Object> yanitlar; // gövde (String) ya da durum kodu (int)
  final istenenler = <Uri>[];

  late final istemci = MockClient((r) async {
    istenenler.add(r.url);
    expect(r.headers['User-Agent'], startsWith('ALC-Software/'));
    for (final MapEntry(:key, :value) in yanitlar.entries) {
      if (r.url.toString().contains(key)) {
        if (value is int) return http.Response('', value);
        return http.Response.bytes(utf8.encode(value as String), 200);
      }
    }
    return http.Response('', 404);
  });

  TaramaBaglami baglam({Set<String> bilinen = const {}, List<String> kelimeler = const ['Flutter Developer']}) =>
      TaramaBaglami(istemci: istemci, aramaKelimeleri: kelimeler, bilinenIdler: bilinen, bekle: (_) async {});
}

void main() {
  group('uzaktan kaynaklar', () {
    test('Remotive', () async {
      final s = _SahteSite({'remotive.com': _remotive});
      final l = await const RemotiveKaynagi().getir(s.baglam());
      expect(l, hasLength(1));
      final i = l.single;
      expect((i.kaynakIlanId, i.baslik, i.firma, i.konum, i.calismaSekli), ('101', 'Flutter Developer', 'Örnek Ltd', 'Worldwide', 'uzaktan'));
      expect(i.aciklama, 'Build apps with Flutter.');
      expect(i.etiketler, ['flutter', 'dart']);
      expect(i.maas, r'$40k - $50k');
      expect(i.yayinTarihi, DateTime(2026, 11, 30, 10));
      expect(s.istenenler.single.queryParameters['category'], 'software-dev');
    });

    test('Remote OK: yasal not atlanır, maaş aralığı yazılır', () async {
      final l = await const RemoteOkKaynagi().getir(_SahteSite({'remoteok.com': _remoteOk}).baglam());
      expect(l.single.baslik, 'Backend Engineer');
      expect(l.single.aciklama, 'NestJS & Postgres');
      expect(l.single.maas, r'$40k–$60k / yıl');
      expect(l.single.yayinTarihi, DateTime.utc(2026, 12, 1, 8));
    });

    test('We Work Remotely: üç kategori okunur, aynı ilan bir kez sayılır', () async {
      final s = _SahteSite({
        'full-stack': _rss([_wwrOgesi('1', 'Örnek: Flutter Developer'), _wwrOgesi('2', 'Acme: Full Stack Engineer')]),
        'back-end': _rss([_wwrOgesi('2', 'Acme: Full Stack Engineer')]),
        'front-end': _rss([]),
      });
      final l = await const WwrKaynagi().getir(s.baglam());
      expect(s.istenenler, hasLength(3));
      expect(l, hasLength(2));
      final i = l.firstWhere((x) => x.firma == 'Örnek');
      expect((i.baslik, i.konum, i.aciklama), ('Flutter Developer', 'Anywhere in the World', 'Flutter işi'));
      expect(i.etiketler, ['Flutter', 'Dart']);
      expect(i.yayinTarihi, DateTime.utc(2026, 12, 2, 13, 40, 20));
    });

    test('Jobicy: HTML başlık çözülür, euro ve aylık maaş', () async {
      final l = await const JobicyKaynagi().getir(_SahteSite({'jobicy.com': _jobicy}).baglam());
      expect(l.single.baslik, 'Full Stack & Mobile Developer');
      expect(l.single.maas, '€3k–€4k / ay');
      expect(l.single.etiketler, ['Midweight', 'full-time']);
    });

    test('RSS tarihi okunamazsa boş', () {
      expect(rssTarihi('dün'), isNull);
      expect(rssTarihi('Mon, 07 Foo 2026 10:00:00 +0000'), isNull);
    });
  });

  group('Türkiye kaynakları', () {
    test('LinkedIn: aranır, yalnızca yeni ilanların ayrıntısı okunur', () async {
      final s = _SahteSite({
        'seeMoreJobPostings': [_linkedinKart('111', 'Flutter Developer'), _linkedinKart('222', 'Mobile Developer')].join(),
        'jobPosting/222': _linkedinAyrinti,
      });
      final l = await const LinkedInKaynagi().getir(s.baglam(bilinen: {'111'}));
      expect(l, hasLength(2));
      final yeni = l.firstWhere((x) => x.kaynakIlanId == '222');
      expect((yeni.baslik, yeni.firma, yeni.konum), ('Mobile Developer', 'Örnek Yazılım', 'İstanbul, Türkiye'));
      expect(yeni.baglanti, 'https://www.linkedin.com/jobs/view/222/');
      expect(yeni.aciklama, contains('Flutter ve NestJS bilen.'));
      expect(yeni.etiketler, ['Entry level', 'Full-time']);
      expect(yeni.yayinTarihi, DateTime(2026, 11, 28));
      expect(l.firstWhere((x) => x.kaynakIlanId == '111').aciklama, isEmpty);
      expect(s.istenenler.where((u) => u.path.contains('jobPosting/111')), isEmpty);
      final arama = s.istenenler.first;
      expect((arama.queryParameters['keywords'], arama.queryParameters['location']), ('Flutter Developer', 'Türkiye'));
    });

    test('LinkedIn: ayrıntı reddedilirse kalanlar sonraki taramaya kalır, ilanlar yine döner', () async {
      final s = _SahteSite({
        'seeMoreJobPostings': [_linkedinKart('1', 'A Developer'), _linkedinKart('2', 'B Developer')].join(),
        'jobPosting/': 429,
      });
      final l = await const LinkedInKaynagi().getir(s.baglam());
      expect(l, hasLength(2));
      expect(s.istenenler.where((u) => u.path.contains('jobPosting/')), hasLength(1));
    });

    test('LinkedIn: aranacak kelime yoksa anlaşılır hata', () async {
      expect(
        () => const LinkedInKaynagi().getir(_SahteSite({}).baglam(kelimeler: [])),
        throwsA(isA<KaynakHatasi>().having((e) => e.mesaj, 'mesaj', contains('hedef rol'))),
      );
    });

    test('eleman.net: liste ve ilan sayfasındaki JobPosting bilgisi', () async {
      final s = _SahteSite({'is-ilanlari/': _elemanListe, 'i4801522': _elemanAyrinti, 'i4807396': 404});
      final l = await const ElemanNetKaynagi().getir(s.baglam());
      expect(l, hasLength(2));
      final a = l.first;
      expect((a.kaynakIlanId, a.baslik, a.firma, a.konum), ('4801522', 'Yazılımcı', 'Örnek Bilgisayar', 'İzmir - Konak'));
      expect(a.aciklama, 'Laravel bilen\n- 3 yıl deneyim\nİletişim: ik@ornekbilgisayar.com');
      expect(a.yayinTarihi, DateTime(2026, 11, 25, 18, 23, 8));
      expect(a.etiketler, ['Tam Zamanlı']);
      // İkinci ilanın sayfası açılamadı: listedeki bilgisiyle kalır, sonrakiler okunmaz.
      expect(l[1].baslik, 'Bilgisayar Mühendisi');
      expect(l[1].firma, 'Deneme AŞ');
    });
  });

  group('HN Who is hiring', () {
    test('ayın konusu bulunur, biçime uyan üst yorumlar ilan olur', () async {
      final s = _SahteSite({'search_by_date': _hnArama, 'items/901': _hnKonu});
      final l = await const HnKaynagi().getir(s.baglam());
      expect(l, hasLength(4));
      final a = l.first;
      expect((a.firma, a.baslik, a.konum, a.calismaSekli), ('Örnek Co', 'Senior Flutter Engineer', 'Berlin or REMOTE (EU)', 'uzaktan'));
      expect(a.maas, '€80k-100k');
      expect(a.baglanti, 'https://news.ycombinator.com/item?id=1001');
      expect(a.aciklama, contains('jobs@ornek.co'));
      expect((l[1].baslik, l[1].konum, l[1].calismaSekli), ('Backend Developer (NestJS)', 'Istanbul', 'yerinde'));
      // Sırası farklı başlık satırları
      expect((l[2].firma, l[2].baslik, l[2].konum, l[2].calismaSekli), ('Delta (Series B)', 'Birden çok pozisyon', 'San Francisco, CA', 'yerinde'));
      expect((l[3].firma, l[3].baslik, l[3].konum), ('Tasarım AŞ', 'Founding engineer', 'REMOTE (EU)'));
    });

    test('konu yoksa anlaşılır hata', () async {
      final s = _SahteSite({'search_by_date': '{"hits": []}'});
      expect(() => const HnKaynagi().getir(s.baglam()), throwsA(isA<KaynakHatasi>()));
    });
  });

  group('sayfa okuma', () {
    test('403 ve 429 anlaşılır hataya çevrilir', () async {
      final s = _SahteSite({'kariyer.net': 403});
      await expectLater(
        sayfaGetir(s.istemci, Uri.parse('https://www.kariyer.net/is-ilani/x')),
        throwsA(isA<KaynakHatasi>().having((e) => e.mesaj, 'mesaj', contains('reddetti'))),
      );
    });

    test('@graph içindeki JobPosting ve uzaktan çalışma', () {
      final ilan = jsonLdIlani(
        '<script type="application/ld+json">{"@graph":[{"@type":"WebPage"},{"@type":["JobPosting"],"title":"Go Developer",'
        '"hiringOrganization":"Gamma","jobLocationType":"TELECOMMUTE","description":"<p>Go</p>",'
        '"baseSalary":{"currency":"TRY","value":{"minValue":60000,"maxValue":80000,"unitText":"MONTH"}}}]}</script>',
        baglanti: 'https://ornek.com/ilan',
      )!;
      expect((ilan.baslik, ilan.firma, ilan.calismaSekli, ilan.aciklama), ('Go Developer', 'Gamma', 'uzaktan', 'Go'));
      expect(ilan.maas, '₺60k–₺80k / ay');
      expect(jsonLdIlani('<p>ilan yok</p>', baglanti: 'x'), isNull);
    });

    test('Bağlantıdan doldur: JobPosting yoksa sayfa başlığı alınır', () async {
      final s = _SahteSite({'ornek.com': '<html><head><meta property="og:title" content="Flutter Geliştirici"></head></html>'});
      final h = await baglantidanOku(s.istemci, 'https://ornek.com/ilan/5');
      expect((h.baslik, h.aciklama, h.baglanti), ('Flutter Geliştirici', '', 'https://ornek.com/ilan/5'));
    });

    test('Bağlantıdan doldur: LinkedIn ilan sayfası misafir adresinden okunur', () async {
      final s = _SahteSite({
        'jobPosting/4476658388':
            '<h2 class="top-card-layout__title">Mobile Developer</h2><a class="topcard__org-name-link">Örnek</a>'
            '<span class="topcard__flavor--bullet">İstanbul</span>$_linkedinAyrinti',
      });
      final h = await baglantidanOku(s.istemci, 'https://tr.linkedin.com/jobs/view/mobile-developer-at-ornek-4476658388?position=1');
      expect((h.baslik, h.firma, h.konum), ('Mobile Developer', 'Örnek', 'İstanbul'));
      expect(h.aciklama, contains('NestJS'));
    });
  });
}
