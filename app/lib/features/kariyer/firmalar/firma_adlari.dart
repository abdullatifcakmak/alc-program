import '../ilanlar/metin_araclari.dart';

/// Firma adlarını karşılaştırmak ve web adreslerini düzenlemek için yardımcılar.
abstract final class FirmaAdlari {
  static const _turkce = {'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u', 'â': 'a', 'î': 'i', 'û': 'u'};

  /// Şirket türü ve sık ekler: adı karşılaştırırken atılır.
  static const _ekler = {
    'anonim',
    'sirketi',
    'sirket',
    'as',
    'a.s',
    'ltd',
    'sti',
    'limited',
    'sanayi',
    'san',
    'ticaret',
    'tic',
    've',
    'inc',
    'llc',
    'gmbh',
    'co',
    'corp',
    'corporation',
    'company',
    'ltd.sti',
    'ithalat',
    'ihracat',
    'dis',
    'ic',
    'pazarlama',
  };

  /// Tek başına bir firmayı ayırt etmeyen kelimeler.
  static const _genel = {
    'teknoloji',
    'teknolojileri',
    'yazilim',
    'bilisim',
    'bilgi',
    'muhendislik',
    'danismanlik',
    'arge',
    'ar-ge',
    'elektronik',
    'software',
    'technology',
    'technologies',
    'solutions',
    'cozumleri',
    'sistemleri',
    'sistem',
    'dijital',
    'digital',
    'global',
    'group',
    'grup',
  };

  /// "ALFA TREND TEKNOLOJİ A.Ş." → "alfa trend teknoloji"
  static String normal(String ad) {
    var s = MetinAraclari.kucukHarf(ad);
    s = s.split('').map((c) => _turkce[c] ?? c).join();
    s = s.replaceAll(RegExp(r'a\.ş\.?|a\.s\.?(?=\s|$)'), ' ').replaceAll(RegExp(r'[^a-z0-9]+'), ' ');
    return s.split(' ').where((k) => k.isNotEmpty && !_ekler.contains(k)).join(' ');
  }

  /// İki ad aynı firma mı? Kısa olanın kelimeleri uzun olanın başındaysa evet ("Etiya" ↔ "Etiya Bilgi
  /// Teknolojileri"); kısa ad yalnızca "Teknoloji" gibi genel kelimelerden oluşuyorsa hayır.
  static bool ayniMi(String normalA, String normalB) {
    if (normalA.isEmpty || normalB.isEmpty) return false;
    if (normalA == normalB) return true;
    final a = normalA.split(' '), b = normalB.split(' ');
    final (kisa, uzun) = a.length <= b.length ? (a, b) : (b, a);
    if (!kisa.any((k) => k.length >= 3 && !_genel.contains(k))) return false;
    for (var i = 0; i < kisa.length; i++) {
      if (kisa[i] != uzun[i]) return false;
    }
    return true;
  }

  /// Eşleştirme dizini için ilk kelime.
  static String ilkKelime(String normal) => normal.split(' ').first;

  static const _siteOlmayan = ['linkedin.', 'facebook.', 'instagram.', 'twitter.', 'x.com', 'youtube.', 'google.', 'wa.me', 'bit.ly'];

  /// "www.Firma.com.tr/tr/" → "https://www.firma.com.tr"; site değilse (LinkedIn sayfası gibi) boş.
  static String site(String girdi) {
    var s = girdi.trim();
    if (s.isEmpty || s == '#' || s.startsWith('mailto:')) return '';
    if (!s.startsWith(RegExp('https?://', caseSensitive: false))) s = 'http://$s';
    final u = Uri.tryParse(s);
    if (u == null || u.host.isEmpty || !u.host.contains('.')) return '';
    final host = u.host.toLowerCase();
    if (_siteOlmayan.any(host.contains)) return '';
    return '${u.scheme.toLowerCase()}://$host';
  }

  /// "https://www.firma.com.tr" → "firma.com.tr"
  static String alanAdi(String site) {
    final u = Uri.tryParse(site);
    if (u == null || u.host.isEmpty) return '';
    return u.host.toLowerCase().replaceFirst(RegExp(r'^www\d?\.'), '');
  }

  /// Ücretsiz e-posta servisleri: alan adından site çıkarılmaz.
  static const ucretsizEposta = {
    'gmail.com',
    'hotmail.com',
    'outlook.com',
    'yahoo.com',
    'yandex.com',
    'icloud.com',
    'live.com',
    'msn.com',
    'mail.ru',
    'protonmail.com',
  };

  /// Yazılım işi yapan firmayı gösteren ad ya da sektör kelimeleri.
  static final yazilimIsareti = RegExp(
    r'yazılım|yazilim|bilişim|bilisim|bilgisayar|bilgi teknoloji|bilgi ve iletişim|iletişim teknoloji|software|dijital|digital|yapay zeka|yapay zekâ|oyun\b|games?\b|siber|cyber|internet|web|mobil\b|veri\b|data|bulut|cloud|saas|e-ticaret|fintech',
    caseSensitive: false,
  );
}
