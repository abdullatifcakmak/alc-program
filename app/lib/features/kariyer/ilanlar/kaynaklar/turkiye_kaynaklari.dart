import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;

import '../metin_araclari.dart';
import 'ilan_sayfasi.dart';
import 'kaynak_temeli.dart';

String _yazi(dom.Element? e) => e == null ? '' : MetinAraclari.htmlMetne(e.innerHtml).replaceAll('\n', ' ').trim();

/// LinkedIn'in giriş istemeyen (misafir) ilan araması. Profildeki hedef rollerle Türkiye'de arar;
/// yeni ilanların ayrıntısını istekler arasında 1,5–3 sn bekleyerek okur. Giriş yapılmaz.
class LinkedInKaynagi extends IlanKaynagi {
  const LinkedInKaynagi();

  @override
  String get kimlik => 'linkedin';
  @override
  String get ad => 'LinkedIn';
  @override
  String get aciklama => 'Türkiye ilanları, profildeki hedef rollerle aranır (giriş yapılmaz). En sık 3 saatte bir.';
  @override
  Duration get enAzAralik => const Duration(hours: 3);

  /// Bir taramada en fazla kaç kelime aranır ve kaç yeni ilanın ayrıntısı okunur.
  static const enFazlaKelime = 4;
  static const enFazlaAyrinti = 20;

  static Uri aramaAdresi(String kelime, int baslangic) => Uri.https('www.linkedin.com', '/jobs-guest/jobs/api/seeMoreJobPostings/search', {
    'keywords': kelime,
    'location': 'Türkiye',
    'f_TPR': 'r604800', // son bir hafta
    'start': '$baslangic',
  });

  static Uri ayrintiAdresi(String id) => Uri.parse('https://www.linkedin.com/jobs-guest/jobs/api/jobPosting/$id');

  @override
  Future<List<HamIlan>> getir(TaramaBaglami b) async {
    final kelimeler = b.aramaKelimeleri.take(enFazlaKelime).toList();
    if (kelimeler.isEmpty) throw const KaynakHatasi('Profilde hedef rol ya da beceri yok; LinkedIn\'de aranacak kelime bulunamadı.');

    final ilanlar = <String, HamIlan>{};
    var istek = 0;
    for (final k in kelimeler) {
      for (final bas in [0, 25]) {
        if (istek++ > 0) await b.nazikBekle();
        b.ilerleme?.call('LinkedIn: "$k" aranıyor');
        final l = aramayiCozumle(await sayfaGetir(b.istemci, aramaAdresi(k, bas)));
        for (final x in l) {
          ilanlar.putIfAbsent(x.kaynakIlanId, () => x);
        }
        if (l.length < 10) break;
      }
    }

    // Yeni ilanların ayrıntısı (açıklama), yavaşça.
    final yeniler = ilanlar.keys.where((id) => !b.bilinenIdler.contains(id)).take(enFazlaAyrinti).toList();
    for (final (i, id) in yeniler.indexed) {
      await b.nazikBekle();
      b.ilerleme?.call('LinkedIn: ilan ayrıntısı ${i + 1}/${yeniler.length}');
      try {
        final (aciklama, etiketler) = ayrintiyiCozumle(await sayfaGetir(b.istemci, ayrintiAdresi(id)));
        ilanlar[id] = ilanlar[id]!.copyWith(aciklama: aciklama, etiketler: etiketler);
      } on KaynakHatasi {
        break; // Reddedildiyse kalan ayrıntılar bir sonraki taramaya kalır.
      }
    }
    return ilanlar.values.toList();
  }

  static List<HamIlan> aramayiCozumle(String govde) {
    final belge = html.parse(govde);
    final sonuc = <HamIlan>[];
    for (final k in belge.querySelectorAll('div.base-search-card')) {
      final urn = k.attributes['data-entity-urn'] ?? '';
      final id = urn.split(':').last;
      if (id.isEmpty || int.tryParse(id) == null) continue;
      final baslik = _yazi(k.querySelector('.base-search-card__title'));
      if (baslik.isEmpty) continue;
      sonuc.add(
        HamIlan(
          kaynakIlanId: id,
          baslik: baslik,
          firma: _yazi(k.querySelector('.base-search-card__subtitle')),
          konum: _yazi(k.querySelector('.job-search-card__location')),
          baglanti: 'https://www.linkedin.com/jobs/view/$id/',
          yayinTarihi: isoTarih(k.querySelector('time')?.attributes['datetime']),
        ),
      );
    }
    return sonuc;
  }

  /// Ayrıntı sayfasından (açıklama, ölçütler: kıdem, çalışma türü).
  static (String, List<String>) ayrintiyiCozumle(String govde) {
    final belge = html.parse(govde);
    final aciklama = MetinAraclari.htmlMetne(belge.querySelector('.show-more-less-html__markup')?.innerHtml ?? '');
    final olcutler = belge.querySelectorAll('.description__job-criteria-text').map(_yazi).where((e) => e.isNotEmpty).toList();
    return (aciklama, olcutler);
  }
}

/// eleman.net yazılım ilanları. Sitenin araması JavaScript istiyor; kategori sayfası okunur,
/// yeni ilanların ayrıntısı ilan sayfasındaki JobPosting bilgisinden alınır.
class ElemanNetKaynagi extends IlanKaynagi {
  const ElemanNetKaynagi();

  @override
  String get kimlik => 'elemannet';
  @override
  String get ad => 'eleman.net';
  @override
  String get aciklama => 'Türkiye\'deki yazılım ilanları. En sık 6 saatte bir.';
  @override
  Duration get enAzAralik => const Duration(hours: 6);

  static final adres = Uri.parse('https://www.eleman.net/is-ilanlari/yazilim-uzmani');
  static const enFazlaAyrinti = 15;

  @override
  Future<List<HamIlan>> getir(TaramaBaglami b) async {
    final ilanlar = listeyiCozumle(await sayfaGetir(b.istemci, adres));
    final sonuc = <HamIlan>[];
    var okunan = 0;
    var reddedildi = false;
    for (final x in ilanlar) {
      if (reddedildi || b.bilinenIdler.contains(x.kaynakIlanId) || okunan >= enFazlaAyrinti) {
        sonuc.add(x);
        continue;
      }
      await b.nazikBekle();
      okunan++;
      b.ilerleme?.call('eleman.net: ilan ayrıntısı $okunan');
      try {
        final d = jsonLdIlani(await sayfaGetir(b.istemci, Uri.parse(x.baglanti)), baglanti: x.baglanti);
        sonuc.add(
          d == null
              ? x
              : x.copyWith(
                  aciklama: d.aciklama.isNotEmpty ? d.aciklama : null,
                  maas: d.maas.isNotEmpty ? d.maas : null,
                  etiketler: d.etiketler,
                  yayinTarihi: d.yayinTarihi,
                ),
        );
      } on KaynakHatasi {
        reddedildi = true;
        sonuc.add(x);
      }
    }
    return sonuc;
  }

  static List<HamIlan> listeyiCozumle(String govde) {
    final belge = html.parse(govde);
    final sonuc = <HamIlan>[];
    for (final k in belge.querySelectorAll('div.ilan_listeleme_bol')) {
      final id = (k.id).replaceFirst('ilan_id_', '');
      final a = k.querySelector('a[href]');
      if (id.isEmpty || a == null) continue;
      final baslikEl = k.querySelector('h3')?.clone(true);
      baslikEl?.querySelectorAll('div').forEach((d) => d.remove());
      final baslik = _yazi(baslikEl);
      if (baslik.isEmpty) continue;
      // Alt başlık: "Firma <br> Şehir - İlçe"
      final alt = (k.querySelector('.c-showcase-box__subtitle')?.innerHtml ?? '').split(RegExp(r'<br\s*/?>'));
      final ozet = k.querySelectorAll('.c-showcase-box__text');
      sonuc.add(
        HamIlan(
          kaynakIlanId: id,
          baslik: baslik,
          firma: alt.isNotEmpty ? MetinAraclari.htmlMetne(alt.first) : '',
          konum: alt.length > 1 ? MetinAraclari.htmlMetne(alt[1]) : '',
          baglanti: a.attributes['href']!,
          aciklama: ozet.isEmpty ? '' : _yazi(ozet.last),
        ),
      );
    }
    return sonuc;
  }
}
