import '../../../core/veritabani/veritabani.dart';
import '../veri/kariyer_tablolari.dart';
import 'metin_araclari.dart';
import 'teknolojiler.dart';

/// Eşleşme puanı (bölüm 5): beceri %60, deneyim %25, çalışma şekli %15. Kural tabanlı, internetsiz.
/// Puanın nedeni her zaman yazılı verilir.
class EslesmeSonucu {
  const EslesmeSonucu({
    required this.puan,
    required this.eslesenler,
    required this.eksikler,
    required this.deneyimYili,
    required this.kidem,
    required this.calismaSekli,
    required this.konumKisiti,
    required this.neden,
  });

  /// 0–100.
  final int puan;

  /// İlanda geçen ve profilde olan beceriler.
  final List<String> eslesenler;

  /// İlanda geçen ama profilde olmayan teknolojiler.
  final List<String> eksikler;

  /// İlanın istediği en az deneyim yılı; yazmıyorsa null.
  final int? deneyimYili;

  /// "junior", "senior" gibi kıdem ipucu; yoksa null.
  final String? kidem;

  /// Tahmin edilen çalışma şekli; anlaşılmıyorsa null.
  final CalismaSekli? calismaSekli;

  /// Uzaktan ama yalnızca belli bir bölgeden başvuru ("Yalnızca ABD"); yoksa null.
  final String? konumKisiti;

  /// Kısa açıklama: "Flutter, Laravel eşleşti · eksik: Kubernetes · 3+ yıl · Uzaktan".
  final String neden;
}

/// Bir ilanın puanlanması için gereken metin alanları.
class IlanMetni {
  const IlanMetni({required this.baslik, this.aciklama = '', this.konum = '', this.etiketler = const [], this.calismaSekli = ''});

  factory IlanMetni.ilandan(Ilan i) =>
      IlanMetni(baslik: i.baslik, aciklama: i.aciklama, konum: i.konum, etiketler: i.etiketler, calismaSekli: i.calismaSekli);

  final String baslik;
  final String aciklama;
  final String konum;
  final List<String> etiketler;

  /// Kaynağın bildirdiği çalışma şekli ([CalismaSekli] adı) ya da boş.
  final String calismaSekli;

  String get tumu => '$baslik\n$konum\n${etiketler.join(', ')}\n$aciklama';
}

class EslesmeHesaplayici {
  EslesmeHesaplayici({required this.profil, required this.beceriler}) {
    final terimler = <String>{
      for (final b in beceriler) ..._terimler([b.ad, ...b.esAnlamlilar]),
      for (final (ad, es) in bilinenTeknolojiler) ..._terimler([ad, ...es]),
    }.toList()
      // Uzun ad önce denenir: "react native" "react"tan, "node.js" "node"dan önce.
      ..sort((a, b) => b.length.compareTo(a.length));
    _desen = RegExp('(?<![\\p{L}\\p{N}])(${terimler.map(RegExp.escape).join('|')})(?![\\p{L}\\p{N}+#])', unicode: true);
  }

  final Profil? profil;
  final List<Beceri> beceriler;

  /// Bütün beceri ve teknoloji adlarını tek geçişte bulan desen (her ilan metni bir kez taranır).
  late final RegExp _desen;

  static Iterable<String> _terimler(List<String> l) => l.map((t) => MetinAraclari.kucukHarf(t.trim())).where((t) => t.isNotEmpty);

  static double _agirlik(int seviye) => switch (seviye) {
    >= 3 => 1.0,
    2 => 0.75,
    _ => 0.4,
  };

  /// Küçük harfli metinde geçen adlar.
  Set<String> _bul(String kucuk) => {for (final m in _desen.allMatches(kucuk)) m.group(1)!};

  bool _geciyor(Set<String> bulunan, List<String> adlar) => _terimler(adlar).any(bulunan.contains);

  List<Beceri> _eslesenBeceriler(Set<String> bulunan) => [for (final b in beceriler) if (_geciyor(bulunan, [b.ad, ...b.esAnlamlilar])) b];

  /// Başlık bir yazılım işi mi ("developer", "yazılım", "engineer"…)?
  static bool yazilimBasligiMi(String baslik) => _yazilimBasligi.hasMatch(MetinAraclari.kucukHarf(baslik));

  /// İlan, profille ilgili mi (bölüm 4.3)? Başlığı yazılım işiyse ya da metinde profildeki en az iki
  /// beceri geçiyorsa evet. Tek bir genel beceri (SQL, HTML) yazılımcı olmayan işlerde de geçtiği için yetmez.
  bool ilgiliMi(IlanMetni ilan) {
    if (yazilimBasligiMi(ilan.baslik)) return true;
    final eslesen = _eslesenBeceriler(_bul(MetinAraclari.kucukHarf(ilan.tumu)));
    return eslesen.length >= 2 || (beceriler.length == 1 && eslesen.length == 1);
  }

  static final _yazilimBasligi = RegExp(
    r'(developer|engineer|programmer|software|full[ -]?stack|backend|back-end|frontend|front-end|mobile|devops|yazılım|geliştirici|programcı|mühendis)',
  );

  EslesmeSonucu hesapla(IlanMetni ilan) {
    final kucuk = MetinAraclari.kucukHarf(ilan.tumu);
    final bulunan = _bul(kucuk);

    // 1. Beceriler (%60). İlan üçten az teknoloji adıyorsa da en az üç üzerinden sayılır: tek bir
    // genel beceri (SQL) geçen ilan tam puan almasın.
    final eslesenler = <String>[];
    var toplam = 0.0;
    for (final b in _eslesenBeceriler(bulunan)) {
      eslesenler.add(b.ad);
      toplam += _agirlik(b.seviye);
    }
    final eksikler = <String>[];
    for (final (ad, es) in bilinenTeknolojiler) {
      if (!_geciyor(bulunan, [ad, ...es])) continue;
      final adlari = _terimler([ad, ...es]).toSet();
      final profilde = beceriler.any((b) => _terimler([b.ad, ...b.esAnlamlilar]).any(adlari.contains));
      if (!profilde) eksikler.add(ad);
    }
    final istenen = eslesenler.length + eksikler.length;
    final beceri = istenen == 0 ? 0.5 : (toplam / (istenen < 3 ? 3 : istenen)).clamp(0.0, 1.0);

    // 2. Deneyim (%25)
    final yil = _deneyimYili(kucuk);
    final kidem = _kidem(MetinAraclari.kucukHarf(ilan.baslik)) ?? _kidem(kucuk);
    double deneyim = 0.6;
    if (yil != null) {
      deneyim = switch (yil) {
        <= 2 => 1.0,
        3 => 0.6,
        4 => 0.4,
        _ => 0.15,
      };
    }
    if (kidem != null) {
      final k = switch (kidem) {
        'stajyer' || 'junior' => 1.0,
        'mid' => 0.6,
        _ => 0.2,
      };
      deneyim = yil == null ? k : (k < deneyim ? k : deneyim);
    }

    // 3. Çalışma şekli (%15)
    final sekil = _calismaSekli(ilan, kucuk);
    final kisit = _konumKisiti(kucuk);
    final tercih = profil?.calismaSekilleri ?? const <String>[];
    double calisma;
    if (kisit != null) {
      calisma = 0.0;
    } else if (sekil == null) {
      calisma = 0.7;
    } else {
      calisma = tercih.isEmpty || tercih.contains(sekil.name) ? 1.0 : 0.2;
    }

    var puan = (100 * (0.6 * beceri + 0.25 * deneyim + 0.15 * calisma)).round();
    // Yazılım geliştirme işi olmayan ilan (satış, destek, yönetim) en fazla orta puan alır.
    final yazilimIsi = yazilimBasligiMi(ilan.baslik);
    if (!yazilimIsi && puan > 50) puan = 50;
    // Yalnızca başka bir ülkeden başvurulabilen ilan, beceri ne olursa olsun düşük kalır.
    if (kisit != null && puan > 25) puan = 25;

    final parcalar = <String>[
      if (eslesenler.isNotEmpty) '${_ilkler(eslesenler)} eşleşti' else if (istenen == 0) 'İlanda teknoloji adı geçmiyor' else 'Becerilerinden hiçbiri geçmiyor',
      if (eksikler.isNotEmpty) 'eksik: ${_ilkler(eksikler)}',
      if (yil != null) '$yil+ yıl istiyor',
      if (kidem != null && yil == null) _kidemAdi(kidem),
      if (kisit != null) kisit else if (sekil != null) sekil.ad,
      if (!yazilimIsi) 'başlık yazılım geliştirme işi gibi görünmüyor',
    ];

    return EslesmeSonucu(
      puan: puan.clamp(0, 100),
      eslesenler: eslesenler,
      eksikler: eksikler,
      deneyimYili: yil,
      kidem: kidem,
      calismaSekli: sekil,
      konumKisiti: kisit,
      neden: parcalar.join(' · '),
    );
  }

  static String _ilkler(List<String> l) => l.length <= 4 ? l.join(', ') : '${l.take(4).join(', ')} +${l.length - 4}';

  static String _kidemAdi(String k) => switch (k) {
    'stajyer' => 'Staj',
    'junior' => 'Junior / yeni mezun',
    'mid' => 'Orta düzey',
    _ => 'Kıdemli (senior)',
  };

  static final _yilDesenleri = [
    RegExp(r'(\d{1,2})\s*\+?\s*(?:-\s*\d{1,2}\s*)?(?:years?|yrs?)'),
    RegExp(r'(\d{1,2})\s*\+?\s*(?:-\s*\d{1,2}\s*)?yıl'),
  ];

  /// "3+ years", "en az 3 yıl", "2-4 yıl" → ilk sayı. 15'ten büyükler (şirket yaşı gibi) sayılmaz.
  static int? _deneyimYili(String kucuk) {
    int? enKucuk;
    for (final d in _yilDesenleri) {
      for (final m in d.allMatches(kucuk)) {
        final n = int.tryParse(m.group(1)!);
        if (n == null || n < 1 || n > 15) continue;
        // Yalnızca deneyimle ilgili cümleler: yakında "experience/deneyim/tecrübe" geçmeli.
        final bas = (m.start - 60).clamp(0, kucuk.length);
        final son = (m.end + 60).clamp(0, kucuk.length);
        final cevre = kucuk.substring(bas, son);
        if (!RegExp('experience|deneyim|tecrübe|tecrube').hasMatch(cevre)) continue;
        if (enKucuk == null || n < enKucuk) enKucuk = n;
      }
    }
    return enKucuk;
  }

  static String? _kidem(String kucuk) {
    if (RegExp(r'(?<![\p{L}])(intern|internship|stajyer|staj)(?![\p{L}])', unicode: true).hasMatch(kucuk)) return 'stajyer';
    if (RegExp(r'(?<![\p{L}])(junior|jr\.?|entry[ -]level|graduate|new grad|yeni mezun)(?![\p{L}])', unicode: true).hasMatch(kucuk)) return 'junior';
    if (RegExp(r'(?<![\p{L}])(senior|sr\.?|lead|principal|staff|kıdemli|architect)(?![\p{L}])', unicode: true).hasMatch(kucuk)) return 'senior';
    if (RegExp(r'(?<![\p{L}])(mid[ -]level|intermediate|orta düzey)(?![\p{L}])', unicode: true).hasMatch(kucuk)) return 'mid';
    return null;
  }

  static CalismaSekli? _calismaSekli(IlanMetni ilan, String kucuk) {
    final bildirilen = CalismaSekli.values.where((s) => s.name == ilan.calismaSekli).firstOrNull;
    if (bildirilen != null) return bildirilen;
    if (RegExp(r'(?<![\p{L}])(hybrid|hibrit)(?![\p{L}])', unicode: true).hasMatch(kucuk)) return CalismaSekli.hibrit;
    if (RegExp(r'(?<![\p{L}])(remote|uzaktan|work from home|evden)(?![\p{L}])', unicode: true).hasMatch(kucuk)) return CalismaSekli.uzaktan;
    if (RegExp(r'(?<![\p{L}])(on-?site|in-office|ofisten|yerinde|iş yerinde)(?![\p{L}])', unicode: true).hasMatch(kucuk)) return CalismaSekli.yerinde;
    return null;
  }

  static final _kisitlar = <(RegExp, String)>[
    (RegExp(r'(us|usa|u\.s\.|united states|us-based)[ -]?(only|residents|citizens)|must (be|reside) (located |based )?in the (us|usa|united states)|only (open to|accepting) (candidates|applicants) (in|from) the (us|usa|united states)'), 'Yalnızca ABD'),
    (RegExp(r'(canada|canadian)[ -]?only'), 'Yalnızca Kanada'),
    (RegExp(r'(uk|united kingdom)[ -]?only|must be (based|located) in the uk'), 'Yalnızca Birleşik Krallık'),
    (RegExp(r'(north america|americas|latam|latin america)[ -]?only'), 'Yalnızca Amerika kıtası'),
  ];

  static String? _konumKisiti(String kucuk) {
    for (final (d, ad) in _kisitlar) {
      if (d.hasMatch(kucuk)) return ad;
    }
    return null;
  }
}
