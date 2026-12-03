import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;

import '../ilanlar/kaynaklar/kaynak_temeli.dart';
import '../ilanlar/metin_araclari.dart';
import '../veri/kariyer_tablolari.dart';
import 'firma_adlari.dart';

/// Bir firma sitesinin incelenmesinden çıkanlar.
class SiteBilgisi {
  const SiteBilgisi({
    this.epostalar = const [],
    this.teknolojiler = const [],
    this.yazilimFirmasi,
    this.kariyerSayfasi = '',
    this.acikPozisyon = false,
    this.aciklama = '',
    this.hata = '',
  });

  final List<FirmaEpostasi> epostalar;
  final List<String> teknolojiler;
  final bool? yazilimFirmasi;
  final String kariyerSayfasi;
  final bool acikPozisyon;
  final String aciklama;

  /// Site okunamadıysa nedeni.
  final String hata;
}

/// Metinde geçen adları tek geçişte bulur: (ad, başka yazılışlar) listesinden.
class TerimBulucu {
  /// Site metninde sıradan kelime olarak da geçen adlar ("Let's go", "Ana sayfaya git"): yalnızca
  /// başka yazılışlarıyla ("Golang") aranır.
  static const belirsizler = {'go', 'git'};

  TerimBulucu(List<(String, List<String>)> adlar) {
    for (final (ad, es) in adlar) {
      for (final t in [ad, ...es]) {
        final k = MetinAraclari.kucukHarf(t.trim());
        if (k.isNotEmpty && !belirsizler.contains(k)) _sahibi.putIfAbsent(k, () => ad);
      }
    }
    final terimler = _sahibi.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    _desen = terimler.isEmpty
        ? null
        : RegExp('(?<![\\p{L}\\p{N}])(${terimler.map(RegExp.escape).join('|')})(?![\\p{L}\\p{N}+#])', unicode: true);
  }

  final _sahibi = <String, String>{};
  late final RegExp? _desen;

  /// Geçen adlar (asıl adlarıyla), ilk görülme sırasında.
  List<String> bul(String metin) {
    final d = _desen;
    if (d == null) return const [];
    final sonuc = <String>{};
    for (final m in d.allMatches(MetinAraclari.kucukHarf(metin))) {
      sonuc.add(_sahibi[m.group(1)!]!);
    }
    return sonuc.toList();
  }
}

/// Firma sitesini inceler (bölüm 4.4–4.5): ana sayfa, kariyer ve iletişim sayfaları (en fazla 3 sayfa
/// daha). robots.txt'in yasakladığı sayfalara girilmez; sayfalar arasında beklenir.
class SiteInceleyici {
  SiteInceleyici({required this.istemci, required this.bekle, required this.terimler});

  final http.Client istemci;
  final Future<void> Function() bekle;
  final TerimBulucu terimler;

  Future<SiteBilgisi> incele(String site) async {
    final kok = Uri.tryParse(site);
    if (kok == null || kok.host.isEmpty) return const SiteBilgisi(hata: 'Web sitesi adresi geçersiz.');

    final yasaklar = await _robotsYasaklari(kok);
    if (_yasakMi(yasaklar, '/')) return const SiteBilgisi(hata: 'Sitenin robots.txt dosyası programların okumasına izin vermiyor.');

    final String anaGovde;
    try {
      anaGovde = await sayfaGetir(istemci, kok.replace(path: '/'), zamanAsimi: const Duration(seconds: 20));
    } on KaynakHatasi catch (e) {
      return SiteBilgisi(hata: e.mesaj);
    }
    final ana = html.parse(anaGovde);
    final adres = kok.replace(path: '/').toString();

    final epostalar = <FirmaEpostasi>[...epostalariCikar(anaGovde, adres)];
    final anaMetin = _metin(ana);
    final aciklama =
        (ana.querySelector('meta[name="description"]')?.attributes['content'] ??
                ana.querySelector('meta[property="og:description"]')?.attributes['content'] ??
                '')
            .trim();

    // Gidilecek sayfalar: en iyi kariyer bağlantısı ve en iyi iletişim bağlantısı.
    final adaylar = sayfaAdaylari(ana, kok);
    String kariyerSayfasi = '', kariyerMetni = '';
    final okunacak = <(String, bool)>[
      if (adaylar.kariyer != null) (adaylar.kariyer!, true),
      if (adaylar.iletisim != null) (adaylar.iletisim!, false),
    ];
    for (final (url, kariyerMi) in okunacak) {
      final u = Uri.parse(url);
      if (_yasakMi(yasaklar, u.path.isEmpty ? '/' : u.path)) continue;
      await bekle();
      try {
        final g = await sayfaGetir(istemci, u, zamanAsimi: const Duration(seconds: 20));
        epostalar.addAll(epostalariCikar(g, url));
        if (kariyerMi) {
          kariyerSayfasi = url;
          kariyerMetni = _metin(html.parse(g));
        }
      } on KaynakHatasi {
        continue; // Kırık bağlantı: ana sayfadakilerle yetinilir.
      }
    }

    final teknolojiler = terimler.bul('$anaMetin\n$kariyerMetni');
    final kucuk = MetinAraclari.kucukHarf(anaMetin);
    final yazilim = _yazilim.hasMatch(kucuk) || _yazilimKelimesi.allMatches(kucuk).length >= 2 || teknolojiler.length >= 3
        ? true
        : (anaMetin.length < 300 ? null : false); // Metni çok kısa site (JavaScript'le dolan) anlaşılamaz.

    return SiteBilgisi(
      epostalar: siraliTekil(epostalar),
      teknolojiler: teknolojiler,
      yazilimFirmasi: yazilim,
      kariyerSayfasi: kariyerSayfasi,
      acikPozisyon: kariyerMetni.isNotEmpty && _pozisyon.hasMatch(MetinAraclari.kucukHarf(kariyerMetni)),
      aciklama: aciklama.length > 300 ? '${aciklama.substring(0, 297)}…' : aciklama,
    );
  }

  static String _metin(dom.Document d) {
    d.querySelectorAll('script, style, noscript, svg').forEach((e) => e.remove());
    return (d.body?.text ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static final _yazilim = RegExp(
    r'yazılım geliştir|yazılım çözüm|yazılım hizmet|yazılım şirketi|yazılım firması|software development|software company|custom software|'
    r'mobil uygulama|mobile app|web uygulama|web application|saas|uygulama geliştirme|app development|yazılım ürün|software product|yapay zeka|machine learning|oyun geliştir|game develop',
  );

  /// Ana sayfada en az iki kez geçerse yazılım işi yapıyor sayılır.
  static final _yazilimKelimesi = RegExp(r'yazılım|software');

  static final _pozisyon = RegExp(
    r'açık pozisyon|open position|we.re hiring|işe alım|aranıyor|aramaktayız|başvur|apply|job opening|developer|geliştirici|engineer|mühendis',
  );

  static final _kariyerGuclu = RegExp(
    r'kariyer|career|jobs?\b|is-ilan|iş ilan|açık pozisyon|acik-pozisyon|open-positions|insan-kaynak|insan kaynak|work-with-us|bizimle-calis|bizimle çalış',
    caseSensitive: false,
  );
  static final _kariyerZayif = RegExp(r'join-us|join us|bize katıl|bize-katil|ekibimize katıl|hiring', caseSensitive: false);
  static final _iletisimBag = RegExp(r'iletisim|iletişim|contact|bize-ulas|bize ulaş|ulasin|ulaşın', caseSensitive: false);

  /// Ana sayfadaki bağlantılardan en uygun kariyer ve iletişim sayfası (aynı site ya da alt alan adı).
  /// Adresinde "kariyer" geçen bağlantı, yalnızca yazısında geçenden önce gelir; menüde iç içe duran
  /// bağlantıların yazısı karışabildiği için yazısı çok uzun olan bağlantıya yazısından bakılmaz.
  static ({String? kariyer, String? iletisim}) sayfaAdaylari(dom.Document d, Uri kok) {
    final alan = FirmaAdlari.alanAdi(kok.toString());
    String? kariyer, iletisim;
    var kariyerPuani = 0, iletisimPuani = 0;
    for (final a in d.querySelectorAll('a[href]')) {
      final href = a.attributes['href']!.trim();
      if (href.startsWith('#') || href.startsWith('mailto:') || href.startsWith('tel:') || href.startsWith('javascript:')) continue;
      final Uri u;
      try {
        u = kok.resolve(href).removeFragment();
      } on FormatException {
        continue;
      }
      if (!u.scheme.startsWith('http') || !FirmaAdlari.alanAdi(u.toString()).endsWith(alan)) continue;
      if (u.path.isEmpty || u.path == '/') continue;
      final yol = _coz(u.path);
      final yazi = a.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      final kisaYazi = yazi.length <= 40 ? yazi : '';
      final kp = _kariyerGuclu.hasMatch(yol)
          ? 4
          : _kariyerGuclu.hasMatch(kisaYazi)
          ? 3
          : _kariyerZayif.hasMatch('$yol $kisaYazi')
          ? 1
          : 0;
      if (kp > kariyerPuani) (kariyer, kariyerPuani) = (u.toString(), kp);
      final ip = _iletisimBag.hasMatch(yol)
          ? 2
          : _iletisimBag.hasMatch(kisaYazi)
          ? 1
          : 0;
      if (ip > iletisimPuani) (iletisim, iletisimPuani) = (u.toString(), ip);
    }
    return (kariyer: kariyer, iletisim: iletisim == kariyer ? null : iletisim);
  }

  static String _coz(String yol) {
    try {
      return Uri.decodeComponent(yol);
    } on ArgumentError {
      return yol; // Bozuk "%" kodlaması.
    }
  }

  static const _kariyerAdlari = {
    'ik',
    'insankaynaklari',
    'insan.kaynaklari',
    'insan-kaynaklari',
    'kariyer',
    'career',
    'careers',
    'hr',
    'jobs',
    'job',
    'cv',
    'basvuru',
    'recruitment',
    'recruiting',
    'recruiter',
    'talent',
    'hiring',
    'humanresources',
    'istihdam',
    'staj',
    'internship',
  };
  static const _genelAdlar = {'info', 'bilgi', 'iletisim', 'contact', 'hello', 'merhaba', 'hi', 'office', 'ofis', 'mail', 'team', 'ekip'};

  /// Adresin türü; başvuru için uygun değilse (satış, destek, kişi adresi) null. Kişi adresleri saklanmaz.
  static EpostaTuru? epostaTuru(String adres) {
    final yerel = adres.split('@').first.toLowerCase();
    if (_kariyerAdlari.contains(yerel) ||
        yerel.startsWith('kariyer') ||
        yerel.startsWith('career') ||
        yerel.startsWith('ik.') ||
        yerel.startsWith('hr.')) {
      return EpostaTuru.kariyer;
    }
    if (_genelAdlar.contains(yerel)) return EpostaTuru.genel;
    return null;
  }

  /// Sayfadaki e-postalar: düz metin, mailto bağlantıları, "[at]" ile yazılanlar ve Cloudflare'in
  /// gizlediği adresler. Yalnızca kariyer ve genel adresler.
  static List<FirmaEpostasi> epostalariCikar(String govde, String sayfa) {
    final metin = StringBuffer(
      govde
          .replaceAll(RegExp(r'\s*[\[\(\{]\s*(at|@)\s*[\]\)\}]\s*', caseSensitive: false), '@')
          .replaceAll(RegExp(r'\s*[\[\(\{]\s*(dot|nokta)\s*[\]\)\}]\s*', caseSensitive: false), '.'),
    );
    for (final m in RegExp(r'''data-cfemail=["']([0-9a-fA-F]+)["']|email-protection#([0-9a-fA-F]+)''').allMatches(govde)) {
      metin.write(' ${cloudflareCoz(m.group(1) ?? m.group(2)!)} ');
    }
    final sonuc = <FirmaEpostasi>[];
    for (final e in MetinAraclari.epostalariBul(metin.toString().replaceAll('%40', '@'))) {
      final tur = epostaTuru(e);
      if (tur != null) sonuc.add(FirmaEpostasi(adres: e, tur: tur.name, sayfa: sayfa));
    }
    return sonuc;
  }

  /// Cloudflare e-posta koruması: ilk bayt anahtar, kalanlar onunla XOR'lanmış.
  static String cloudflareCoz(String hex) {
    if (hex.length < 4 || hex.length.isOdd) return '';
    final anahtar = int.parse(hex.substring(0, 2), radix: 16);
    final b = StringBuffer();
    for (var i = 2; i < hex.length; i += 2) {
      b.writeCharCode(int.parse(hex.substring(i, i + 2), radix: 16) ^ anahtar);
    }
    return b.toString();
  }

  /// Aynı adres bir kez; önce kariyer adresleri.
  static List<FirmaEpostasi> siraliTekil(List<FirmaEpostasi> l) {
    final gorulen = <String>{};
    final tekil = [
      for (final e in l)
        if (gorulen.add(e.adres)) e,
    ];
    bool kariyer(FirmaEpostasi e) => e.tur == EpostaTuru.kariyer.name;
    return [...tekil.where(kariyer), ...tekil.where((e) => !kariyer(e))];
  }

  /// robots.txt'teki "User-agent: *" (ya da bizim adımız) için yasak yollar; okunamazsa yasak yok.
  Future<List<String>> _robotsYasaklari(Uri kok) async {
    try {
      final y = await istemci
          .get(kok.replace(path: '/robots.txt'), headers: {'User-Agent': kullaniciAjani})
          .timeout(const Duration(seconds: 10));
      if (y.statusCode != 200) return const [];
      return robotsCozumle(y.body);
    } catch (_) {
      return const [];
    }
  }

  static List<String> robotsCozumle(String metin) {
    final yasaklar = <String>[];
    var bizim = false, kuralda = false;
    for (final ham in metin.split('\n')) {
      final satir = ham.split('#').first.trim();
      final i = satir.indexOf(':');
      if (i < 0) continue;
      final alan = satir.substring(0, i).trim().toLowerCase();
      final deger = satir.substring(i + 1).trim();
      if (alan == 'user-agent') {
        if (kuralda) bizim = false; // yeni grup
        kuralda = false;
        final a = deger.toLowerCase();
        if (a == '*' || a.contains('alc-software')) bizim = true;
      } else {
        kuralda = true;
        if (bizim && alan == 'disallow' && deger.isNotEmpty) yasaklar.add(deger);
      }
    }
    return yasaklar;
  }

  static bool _yasakMi(List<String> yasaklar, String yol) => yasaklar.any((y) => yol.startsWith(y.replaceAll('*', '')));
}
