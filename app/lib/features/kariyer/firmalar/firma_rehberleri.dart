import 'dart:convert';

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;

import '../ilanlar/kaynaklar/kaynak_temeli.dart';
import '../ilanlar/metin_araclari.dart';
import 'firma_adlari.dart';

/// Rehberden okunmuş, henüz kaydedilmemiş firma.
class HamFirma {
  const HamFirma({required this.ad, this.webSitesi = '', this.sehir = '', this.sektor = '', this.aciklama = '', this.rehberAyrintisi = ''});

  final String ad;
  final String webSitesi;
  final String sehir;
  final String sektor;
  final String aciklama;

  /// Web sitesi rehberin ayrıntı sayfasındaysa o sayfanın adresi ya da numarası.
  final String rehberAyrintisi;
}

/// Bir teknopark firma rehberi (bölüm 4.5). Rehberler seyrek değişir: ayda bir okunur.
/// Yeni rehber: bu sınıftan bir tane + [tumRehberler]'e bir satır.
abstract class FirmaRehberi extends TaranabilirKaynak {
  const FirmaRehberi();

  /// Rehberdeki firmaların şehri.
  String get sehir;

  @override
  Duration get enAzAralik => const Duration(days: 30);

  Future<List<HamFirma>> getir(TaramaBaglami b);

  /// Listede web sitesi yazmayan firmanın sitesini rehberin ayrıntı sayfasından bulur; bulamazsa boş.
  Future<String> siteyiBul(http.Client istemci, HamFirmaAyrintisi f) async => '';
}

/// Ayrıntısı okunacak firma: rehberdeki ayrıntı adresi.
typedef HamFirmaAyrintisi = ({String ad, String rehberAyrintisi});

String _yazi(dom.Element? e) => e == null ? '' : MetinAraclari.htmlMetne(e.innerHtml).replaceAll('\n', ' ').trim();

/// Sektörü açıkça yazılım dışı olan firma (ör. "Makine İmalatı") alınmaz; sektör boşsa alınır.
bool yazilimSektoruOlabilir(String sektor) => sektor.trim().isEmpty || FirmaAdlari.yazilimIsareti.hasMatch(sektor);

/// ODTÜ Teknokent: sitenin kendi firma listesi dosyası (ad ve web sitesi).
class OdtuTeknokentRehberi extends FirmaRehberi {
  const OdtuTeknokentRehberi();

  @override
  String get kimlik => 'rehber_odtu';
  @override
  String get ad => 'ODTÜ Teknokent';
  @override
  String get sehir => 'Ankara';
  @override
  String get aciklama => 'Ankara · yaklaşık 400 firma, ad ve web sitesi.';

  static final adres = Uri.parse('https://odtuteknokent.com.tr/assets/data/companies.json');

  @override
  Future<List<HamFirma>> getir(TaramaBaglami b) async => cozumle(await sayfaGetir(b.istemci, adres));

  static List<HamFirma> cozumle(String govde) => [
    for (final f in (jsonDecode(govde) as List).whereType<Map<String, dynamic>>())
      if ('${f['name'] ?? ''}'.trim().isNotEmpty)
        HamFirma(ad: '${f['name']}'.trim(), webSitesi: FirmaAdlari.site('${f['url'] ?? ''}'), sehir: 'Ankara'),
  ];
}

/// Bilkent Cyberpark: sayfa sayfa firma arşivi (ad, sektör, web sitesi).
class CyberparkRehberi extends FirmaRehberi {
  const CyberparkRehberi();

  @override
  String get kimlik => 'rehber_cyberpark';
  @override
  String get ad => 'Bilkent Cyberpark';
  @override
  String get sehir => 'Ankara';
  @override
  String get aciklama => 'Ankara · ad, sektör ve web sitesi; yazılım dışı sektörler alınmaz.';

  static Uri sayfaAdresi(int n) =>
      Uri.parse(n <= 1 ? 'https://www.cyberpark.com.tr/firma-arsiv' : 'https://www.cyberpark.com.tr/firma-arsiv/$n');

  @override
  Future<List<HamFirma>> getir(TaramaBaglami b) async {
    final ilk = await sayfaGetir(b.istemci, sayfaAdresi(1));
    final sonuc = [...cozumle(ilk)];
    final son = sayfaSayisi(ilk);
    for (var n = 2; n <= son && n <= 60; n++) {
      await b.nazikBekle();
      b.ilerleme?.call('$ad: sayfa $n/$son');
      sonuc.addAll(cozumle(await sayfaGetir(b.istemci, sayfaAdresi(n))));
    }
    return sonuc;
  }

  static int sayfaSayisi(String govde) =>
      RegExp(r'/firma-arsiv/(\d+)').allMatches(govde).map((m) => int.parse(m.group(1)!)).fold(1, (a, b) => b > a ? b : a);

  static List<HamFirma> cozumle(String govde) {
    final sonuc = <HamFirma>[];
    for (final baslik in html.parse(govde).querySelectorAll('h3.title')) {
      final ad = _yazi(baslik);
      if (ad.isEmpty) continue;
      final sektor = _yazi(baslik.nextElementSibling);
      if (!yazilimSektoruOlabilir(sektor)) continue;
      var a = baslik.parent;
      while (a != null && a.localName != 'a') {
        a = a.parent;
      }
      sonuc.add(HamFirma(ad: ad, sektor: sektor, webSitesi: FirmaAdlari.site(a?.attributes['href'] ?? ''), sehir: 'Ankara'));
    }
    return sonuc;
  }
}

/// İTÜ ARI Teknokent: sayfa sayfa firma kartları (ad, sektör). Web sitesi firmanın ayrıntısında.
class AriTeknokentRehberi extends FirmaRehberi {
  const AriTeknokentRehberi();

  @override
  String get kimlik => 'rehber_ari';
  @override
  String get ad => 'İTÜ ARI Teknokent';
  @override
  String get sehir => 'İstanbul';
  @override
  String get aciklama => 'İstanbul · ad ve sektör; yazılım dışı sektörler alınmaz, web sitesi incelenirken okunur.';

  static Uri sayfaAdresi(int n) =>
      Uri.parse('https://www.ariteknokent.com.tr/tr/teknoloji-firmalari/teknokentli-firmalar${n <= 1 ? '' : '?page=$n'}');
  static Uri ayrintiAdresi(String id) => Uri.parse('https://www.ariteknokent.com.tr/tr/getCompanyInformations?rowID=$id');

  @override
  Future<List<HamFirma>> getir(TaramaBaglami b) async {
    final ilk = await sayfaGetir(b.istemci, sayfaAdresi(1));
    final sonuc = [...cozumle(ilk)];
    final son = RegExp(r'teknokentli-firmalar\?page=(\d+)')
        .allMatches(ilk)
        .map((m) => int.parse(m.group(1)!))
        .fold(1, (a, b) => b > a ? b : a);
    for (var n = 2; n <= son && n <= 60; n++) {
      await b.nazikBekle();
      b.ilerleme?.call('$ad: sayfa $n/$son');
      sonuc.addAll(cozumle(await sayfaGetir(b.istemci, sayfaAdresi(n))));
    }
    return sonuc;
  }

  static List<HamFirma> cozumle(String govde) {
    final sonuc = <HamFirma>[];
    for (final k in html.parse(govde).querySelectorAll('div.company-card')) {
      final id = k.attributes['data-row-id'] ?? '';
      final ad = _yazi(k.querySelector('.company-card__title'));
      final sektor = (k.querySelector('.company-card__sector')?.attributes['title'] ?? '').trim();
      if (id.isEmpty || ad.isEmpty || !yazilimSektoruOlabilir(sektor)) continue;
      sonuc.add(HamFirma(ad: ad, sektor: sektor, sehir: 'İstanbul', rehberAyrintisi: id));
    }
    return sonuc;
  }

  @override
  Future<String> siteyiBul(http.Client istemci, HamFirmaAyrintisi f) async {
    if (f.rehberAyrintisi.isEmpty) return '';
    return ayrintidanSite(await sayfaGetir(istemci, ayrintiAdresi(f.rehberAyrintisi)));
  }

  static String ayrintidanSite(String govde) {
    final f = (jsonDecode(govde) as Map<String, dynamic>)['company'];
    if (f is! Map) return '';
    return FirmaAdlari.site('${f['website_url'] ?? f['website'] ?? ''}');
  }
}

/// Yıldız Teknopark: sayfa sayfa firma logoları (ad ve web sitesi).
class YildizTeknoparkRehberi extends FirmaRehberi {
  const YildizTeknoparkRehberi();

  @override
  String get kimlik => 'rehber_yildiz';
  @override
  String get ad => 'Yıldız Teknopark';
  @override
  String get sehir => 'İstanbul';
  @override
  String get aciklama => 'İstanbul · ad ve web sitesi.';

  static Uri sayfaAdresi(int kayma) => Uri.parse('https://www.yildizteknopark.com.tr/firmalarimiz${kayma == 0 ? '' : '?per_page=$kayma'}');

  @override
  Future<List<HamFirma>> getir(TaramaBaglami b) async {
    final ilk = await sayfaGetir(b.istemci, sayfaAdresi(0));
    final sonuc = [...cozumle(ilk)];
    final kaymalar = RegExp(r'per_page=(\d+)').allMatches(ilk).map((m) => int.parse(m.group(1)!)).toSet();
    if (kaymalar.isEmpty) return sonuc;
    final adim = kaymalar.reduce((a, b) => a < b ? a : b);
    final son = kaymalar.reduce((a, b) => a > b ? a : b);
    for (var k = adim; k <= son && k <= adim * 60; k += adim) {
      await b.nazikBekle();
      b.ilerleme?.call('$ad: sayfa ${k ~/ adim + 1}/${son ~/ adim + 1}');
      sonuc.addAll(cozumle(await sayfaGetir(b.istemci, sayfaAdresi(k))));
    }
    return sonuc;
  }

  static List<HamFirma> cozumle(String govde) => [
    for (final k in html.parse(govde).querySelectorAll('div.service-block_six'))
      if (_yazi(k.querySelector('.service-block_six-text')).isNotEmpty)
        HamFirma(
          ad: _yazi(k.querySelector('.service-block_six-text')),
          webSitesi: FirmaAdlari.site(k.querySelector('a[href]')?.attributes['href'] ?? ''),
          sehir: 'İstanbul',
        ),
  ];
}

/// Hacettepe Teknokent: "Bilgisayar ve İletişim Teknolojileri" bölümü. Web sitesi yazmıyor;
/// ayrıntı sayfasındaki kurumsal e-posta adresinin alan adından bulunur (kişi adresi saklanmaz).
class HacettepeTeknokentRehberi extends FirmaRehberi {
  const HacettepeTeknokentRehberi();

  @override
  String get kimlik => 'rehber_hacettepe';
  @override
  String get ad => 'Hacettepe Teknokent';
  @override
  String get sehir => 'Ankara';
  @override
  String get aciklama => 'Ankara · bilgisayar ve iletişim teknolojileri firmaları; web sitesi incelenirken bulunur.';

  static const _taban = 'https://www.hacettepeteknokent.com.tr';
  static final adres = Uri.parse('$_taban/tr/firma_rehberi/bilgisayar_ve_iletisim_teknolojileri-16');

  @override
  Future<List<HamFirma>> getir(TaramaBaglami b) async => cozumle(await sayfaGetir(b.istemci, adres));

  static List<HamFirma> cozumle(String govde) => [
    for (final a in html.parse(govde).querySelectorAll('.firma_adi a[href]'))
      if (_yazi(a).isNotEmpty)
        HamFirma(
          ad: _yazi(a),
          sektor: 'Bilgisayar ve İletişim Teknolojileri',
          sehir: 'Ankara',
          rehberAyrintisi: a.attributes['href']!.startsWith('http') ? a.attributes['href']! : '$_taban${a.attributes['href']}',
        ),
  ];

  @override
  Future<String> siteyiBul(http.Client istemci, HamFirmaAyrintisi f) async {
    if (f.rehberAyrintisi.isEmpty) return '';
    return ayrintidanSite(await sayfaGetir(istemci, Uri.parse(f.rehberAyrintisi)));
  }

  static String ayrintidanSite(String govde) {
    final belge = html.parse(govde);
    for (final a in belge.querySelectorAll('main a[href]')) {
      final s = FirmaAdlari.site(a.attributes['href'] ?? '');
      if (s.isNotEmpty && !s.contains('hacettepe')) return s;
    }
    // Satırlar birbirine yapışmasın diye metin HTML'den satır satır çıkarılır.
    final metin = MetinAraclari.htmlMetne(belge.querySelector('main')?.innerHtml ?? belge.body?.innerHtml ?? '');
    // Site çoğu zaman bağlantı değil düz yazı: "http://www.firma.com".
    for (final m in RegExp(r'(?:https?://|www\.)[^\s<>"@]+', caseSensitive: false).allMatches(metin)) {
      final s = FirmaAdlari.site(m.group(0)!);
      if (s.isNotEmpty && !s.contains('hacettepe')) return s;
    }
    for (final e in MetinAraclari.epostalariBul(metin)) {
      final alan = e.split('@').last;
      if (!FirmaAdlari.ucretsizEposta.contains(alan) && !alan.contains('hacettepe')) return 'https://$alan';
    }
    return '';
  }
}

/// Teknopark İstanbul programların okumasına izin vermiyor (403); listede yok.
const tumRehberler = <FirmaRehberi>[
  OdtuTeknokentRehberi(),
  CyberparkRehberi(),
  HacettepeTeknokentRehberi(),
  AriTeknokentRehberi(),
  YildizTeknoparkRehberi(),
];
