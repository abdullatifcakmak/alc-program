import '../kariyer/ilanlar/metin_araclari.dart';
import 'gorev_kurallari.dart';
import 'veri/gorev_tablolari.dart';

enum TaninanTuru { tarih, saat, tekrar, oncelik, etiket, liste }

/// Hızlı eklemede tanınan bir parça: ekranda çip olarak gösterilir, × ile yok sayılabilir.
class Taninan {
  const Taninan(this.baslangic, this.metin, this.tur);

  /// Girdideki yeri; yok saymak için bu verilir.
  final int baslangic;
  final String metin;
  final TaninanTuru tur;

  @override
  String toString() => '${tur.name}:$metin';
}

/// Hızlı eklemenin sonucu.
class HizliGorev {
  const HizliGorev({
    required this.baslik,
    this.tarih,
    this.saatVar = false,
    this.oncelik = Oncelik.yok,
    this.etiketler = const [],
    this.liste,
    this.tekrar,
    this.taninanlar = const [],
  });

  final String baslik;
  final DateTime? tarih;
  final bool saatVar;
  final Oncelik oncelik;
  final List<String> etiketler;

  /// Tanınan listenin (var olan) adı.
  final String? liste;
  final Tekrar? tekrar;
  final List<Taninan> taninanlar;
}

/// Türkçe doğal dille görev yazımı (bölüm 11): "Yarın 15:00 faturayı öde #ev !yüksek".
/// Tanınan parçalar başlıktan çıkarılır; tanınmayan her şey başlıkta kalır.
abstract final class HizliEkleme {
  static const _b = r'(?<![\p{L}\p{N}])';
  static const _s = r'(?![\p{L}\p{N}])';
  static RegExp _r(String desen) => RegExp('$_b(?:$desen)$_s', unicode: true);

  /// Türkçe harfleri ASCII'ye indirger (sözlük aramaları için).
  static String _sade(String s) =>
      s.replaceAll('ı', 'i').replaceAll('ğ', 'g').replaceAll('ü', 'u').replaceAll('ş', 's').replaceAll('ç', 'c').replaceAll('ö', 'o');

  static const _gunler = {'pazartesi': 1, 'sali': 2, 'carsamba': 3, 'persembe': 4, 'cuma': 5, 'cumartesi': 6, 'pazar': 7};
  static const _aylar = {
    'ocak': 1,
    'subat': 2,
    'mart': 3,
    'nisan': 4,
    'mayis': 5,
    'haziran': 6,
    'temmuz': 7,
    'agustos': 8,
    'eylul': 9,
    'ekim': 10,
    'kasim': 11,
    'aralik': 12,
  };

  /// Gün adları; uzun olanlar önce (cumartesi/cuma, pazartesi/pazar).
  static const _gun = r'pazartesi|cumartesi|sal[ıi]|[çc]ar[şs]amba|per[şs]embe|cuma|pazar';
  static const _ay = r'ocak|[şs]ubat|mart|nisan|may[ıi]s|haziran|temmuz|a[ğg]ustos|eyl[üu]l|ekim|kas[ıi]m|aral[ıi]k';

  /// "-a, -e, -ya, -ye, -da, -de, -ta, -te" (kesme işaretli ya da değil).
  static const _ek = r"(?:'?(?:y?[ae]|[dt][ae]))?";

  static HizliGorev coz(String girdi, DateTime simdi, {List<String> listeler = const [], Set<int> yoksay = const {}}) {
    final c = _Cozumleyici(girdi, MetinAraclari.kucukHarf(girdi), yoksay);
    final bugun = Gun.basi(simdi);

    String? liste;
    var oncelik = Oncelik.yok;
    final etiketler = <String>[];
    Tekrar? tekrar;
    DateTime? tarih;
    int? saat, dakika;
    // Tekrar "her sabah" gibi saat de verebilir.
    int? tekrarSaati;

    // 1. Etiket: #ev, #iş-yeri
    c.kural(RegExp(r'(?<![\p{L}\p{N}])#([\p{L}\p{N}_\-/]+)', unicode: true), TaninanTuru.etiket, (m, o) {
      final e = o.substring(1).replaceAll('_', ' ');
      if (!etiketler.any((x) => MetinAraclari.kucukHarf(x) == MetinAraclari.kucukHarf(e))) etiketler.add(e);
      return true;
    });

    // 2. Liste: @iş, @ev_işleri (yalnızca var olan liste)
    c.kural(RegExp(r'(?<![\p{L}\p{N}])@([\p{L}\p{N}_\-]+)', unicode: true), TaninanTuru.liste, (m, o) {
      if (liste != null) return false;
      final aranan = MetinAraclari.kucukHarf(o.substring(1).replaceAll('_', ' '));
      final bulunan = listeler.where((l) => MetinAraclari.kucukHarf(l.trim()) == aranan).firstOrNull;
      if (bulunan == null) return false;
      liste = bulunan;
      return true;
    });

    // 3. Öncelik: !yüksek, !1, !!!
    c.kural(RegExp(r'(?<![\p{L}\p{N}!])!(y[üu]ksek|orta|d[üu][şs][üu]k|[123])(?![\p{L}\p{N}])|(?<=^|\s)(!{1,3})(?=\s|$)', unicode: true), TaninanTuru.oncelik, (m, o) {
      if (oncelik != Oncelik.yok) return false;
      final k = _sade(m.group(1) ?? '');
      final unlem = m.group(2)?.length ?? 0;
      oncelik = switch (k) {
        'yuksek' || '1' => Oncelik.yuksek,
        'orta' || '2' => Oncelik.orta,
        'dusuk' || '3' => Oncelik.dusuk,
        _ => unlem == 3 ? Oncelik.yuksek : (unlem == 2 ? Oncelik.orta : Oncelik.dusuk),
      };
      return true;
    });

    // 4. Tekrar
    c.kural(_r(r'her\s+(\d{1,3})\s+(g[üu]n|hafta|ay|y[ıi]l)(?:[dt][ae])?(?:\s+bir)?'), TaninanTuru.tekrar, (m, o) {
      if (tekrar != null) return false;
      final n = int.parse(m.group(1)!).clamp(1, 999);
      final tur = switch (_sade(m.group(2)!)) {
        'gun' => TekrarTuru.gun,
        'hafta' => TekrarTuru.hafta,
        'ay' => TekrarTuru.ay,
        _ => TekrarTuru.yil,
      };
      tekrar = Tekrar(tur, aralik: n);
      return true;
    });
    c.kural(_r('her\\s+((?:$_gun)(?:\\s*(?:,|ve)\\s*(?:$_gun))*)'), TaninanTuru.tekrar, (m, o) {
      if (tekrar != null) return false;
      final gunler = RegExp(_gun, unicode: true).allMatches(m.group(1)!).map((x) => _gunler[_sade(x.group(0)!)]!).toSet();
      tekrar = Tekrar(TekrarTuru.hafta, gunler: gunler);
      return true;
    });
    c.kural(_r(r'(?:her\s+)?hafta\s*i[çc]i(?:\s+her\s+g[üu]n)?|hafta\s*i[çc]leri'), TaninanTuru.tekrar, (m, o) {
      if (tekrar != null) return false;
      tekrar = Tekrar.haftaici;
      return true;
    });
    c.kural(_r(r'her\s*g[üu]n|g[üu]nl[üu]k|her\s+(sabah|ak[şs]am)'), TaninanTuru.tekrar, (m, o) {
      if (tekrar != null) return false;
      tekrar = Tekrar.gunluk;
      if (m.group(1) != null) tekrarSaati = _sade(m.group(1)!) == 'sabah' ? 9 : 19;
      return true;
    });
    c.kural(_r(r'her\s+hafta|haftal[ıi]k'), TaninanTuru.tekrar, (m, o) {
      if (tekrar != null) return false;
      tekrar = Tekrar.haftalik;
      return true;
    });
    c.kural(_r(r'her\s+ay|ayl[ıi]k'), TaninanTuru.tekrar, (m, o) {
      if (tekrar != null) return false;
      tekrar = Tekrar.aylik;
      return true;
    });
    c.kural(_r(r'her\s+(?:y[ıi]l|sene)|y[ıi]ll[ıi]k'), TaninanTuru.tekrar, (m, o) {
      if (tekrar != null) return false;
      tekrar = Tekrar.yillik;
      return true;
    });

    bool tarihVer(DateTime t) {
      if (tarih != null) return false;
      tarih = t;
      return true;
    }

    DateTime sonrakiGun(int haftaGunu, {bool bugunOlur = true}) {
      var f = (haftaGunu - bugun.weekday) % 7;
      if (f == 0 && !bugunOlur) f = 7;
      return Gun.ekle(bugun, f);
    }

    // 5. Tarih
    c.kural(_r('(\\d{1,3})\\s+(g[üu]n|hafta|ay)\\s+sonra$_ek'), TaninanTuru.tarih, (m, o) {
      final n = int.parse(m.group(1)!);
      return tarihVer(switch (_sade(m.group(2)!)) {
        'gun' => Gun.ekle(bugun, n),
        'hafta' => Gun.ekle(bugun, 7 * n),
        _ => Gun.ayEkle(bugun, n),
      });
    });
    c.kural(_r('[öo]b[üu]r\\s*g[üu]n$_ek|yar[ıi]ndan\\s+sonra'), TaninanTuru.tarih, (m, o) => tarihVer(Gun.ekle(bugun, 2)));
    c.kural(_r('bu\\s+(sabah|[öo][ğg]len?|ak[şs]am|gece)'), TaninanTuru.tarih, (m, o) {
      if (saat != null || !tarihVer(bugun)) return false;
      saat = _gunBolumu(m.group(1)!);
      dakika = 0;
      return true;
    });
    c.kural(_r('yar[ıi]n$_ek'), TaninanTuru.tarih, (m, o) => tarihVer(Gun.ekle(bugun, 1)));
    c.kural(_r('bug[üu]n$_ek'), TaninanTuru.tarih, (m, o) => tarihVer(bugun));
    c.kural(_r('(?:haftaya|gelecek\\s+hafta)\\s+($_gun)$_ek(?:\\s+g[üu]n[üu])?'), TaninanTuru.tarih, (m, o) {
      final hedef = _gunler[_sade(m.group(1)!)]!;
      return tarihVer(Gun.ekle(bugun, 8 - bugun.weekday + hedef - 1));
    });
    c.kural(_r('gelecek\\s+hafta$_ek'), TaninanTuru.tarih, (m, o) => tarihVer(Gun.ekle(bugun, 8 - bugun.weekday)));
    c.kural(_r('haftaya'), TaninanTuru.tarih, (m, o) => tarihVer(Gun.ekle(bugun, 7)));
    c.kural(_r('hafta\\s*sonu(?:na|nda)?'), TaninanTuru.tarih, (m, o) => tarihVer(bugun.weekday >= 6 ? bugun : sonrakiGun(6)));
    c.kural(_r('ay\\s*sonu(?:na|nda)?'), TaninanTuru.tarih, (m, o) => tarihVer(DateTime(bugun.year, bugun.month, Gun.aySonu(bugun.year, bugun.month))));
    c.kural(_r('(\\d{4})-(\\d{1,2})-(\\d{1,2})'), TaninanTuru.tarih, (m, o) {
      final t = _gecerliTarih(int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!));
      return t != null && tarihVer(t);
    });
    c.kural(RegExp('$_b(\\d{1,2})([./])(\\d{1,2})(?:\\2(\\d{4}|\\d{2}))?$_ek(?![\\p{L}\\p{N}.:/])', unicode: true), TaninanTuru.tarih, (m, o) {
      final gun = int.parse(m.group(1)!), ay = int.parse(m.group(3)!);
      if (ay > 12) return false; // "15.30" saat olabilir.
      final yilYazisi = m.group(4);
      final yil = yilYazisi == null ? null : (yilYazisi.length == 2 ? 2000 + int.parse(yilYazisi) : int.parse(yilYazisi));
      final t = _yilliTarih(gun, ay, yil, bugun);
      return t != null && tarihVer(t);
    });
    c.kural(_r('(\\d{1,2})\\s+($_ay)(?:\\s+(\\d{4}))?$_ek'), TaninanTuru.tarih, (m, o) {
      final ay = _aylar[_sade(m.group(2)!)]!;
      final t = _yilliTarih(int.parse(m.group(1)!), ay, m.group(3) == null ? null : int.parse(m.group(3)!), bugun);
      return t != null && tarihVer(t);
    });
    c.kural(_r('($_gun)$_ek(?:\\s+g[üu]n[üu])?'), TaninanTuru.tarih, (m, o) => tarihVer(sonrakiGun(_gunler[_sade(m.group(1)!)]!)));

    // 6. Saat
    bool saatVer(int s, int d) {
      if (saat != null || s > 23 || d > 59) return false;
      saat = s;
      dakika = d;
      return true;
    }

    // "saat 3" ve "3'te" gibi dakikasız yazımda 1–7 arası öğleden sonra sayılır.
    int ogleden(int s) => s >= 1 && s <= 7 ? s + 12 : s;
    c.kural(_r("saat\\s+(\\d{1,2})(?:[:.](\\d{2}))?$_ek"), TaninanTuru.saat, (m, o) {
      final s = int.parse(m.group(1)!);
      return m.group(2) == null ? saatVer(ogleden(s), 0) : saatVer(s, int.parse(m.group(2)!));
    });
    c.kural(_r("(\\d{1,2})[:.](\\d{2})$_ek"), TaninanTuru.saat, (m, o) => saatVer(int.parse(m.group(1)!), int.parse(m.group(2)!)));
    c.kural(_r("(\\d{1,2})'(?:[dt][ae])"), TaninanTuru.saat, (m, o) => saatVer(ogleden(int.parse(m.group(1)!)), 0));
    if (tarih != null && saat == null) {
      c.kural(_r('(sabah|[öo][ğg]leden\\s+sonra|[öo][ğg]len?|ak[şs]am|gece)'), TaninanTuru.saat, (m, o) => saatVer(_gunBolumu(m.group(1)!), 0));
    }

    // Saat var, tarih yok: saati geçmediyse bugün, geçtiyse yarın. Tekrar var, tarih yok: ilk tekrar günü.
    final tek = tekrar;
    if (saat == null && tekrarSaati != null) {
      saat = tekrarSaati;
      dakika = 0;
    }
    if (tarih == null && tek != null) {
      tarih = switch (tek.tur) {
        TekrarTuru.haftaici => bugun.weekday <= 5 ? bugun : sonrakiGun(1),
        TekrarTuru.hafta when tek.gunler.isNotEmpty => (tek.gunler.map((g) => sonrakiGun(g)).toList()..sort()).first,
        _ => bugun,
      };
      // İlk tekrar bugünse ve saati geçtiyse bir sonraki tekrardan başlar.
      if (saat != null && Gun.ayni(tarih!, bugun) && !DateTime(bugun.year, bugun.month, bugun.day, saat!, dakika!).isAfter(simdi)) {
        tarih = tek.sonraki(tarih!);
      }
    }
    if (tarih == null && saat != null) {
      final bugunSaatte = DateTime(bugun.year, bugun.month, bugun.day, saat!, dakika!);
      tarih = bugunSaatte.isAfter(simdi) ? bugun : Gun.ekle(bugun, 1);
    }
    final sonTarih = tarih == null ? null : DateTime(tarih!.year, tarih!.month, tarih!.day, saat ?? 0, dakika ?? 0);

    return HizliGorev(
      baslik: c.kalan(),
      tarih: sonTarih,
      saatVar: saat != null,
      oncelik: oncelik,
      etiketler: etiketler,
      liste: liste,
      tekrar: tekrar,
      taninanlar: c.taninanlar..sort((a, b) => a.baslangic.compareTo(b.baslangic)),
    );
  }

  static int _gunBolumu(String s) => switch (_sade(s).replaceAll(RegExp(r'\s+'), ' ')) {
    'sabah' => 9,
    'ogleden sonra' => 14,
    'ogle' || 'oglen' => 12,
    'aksam' => 19,
    _ => 22,
  };

  static DateTime? _gecerliTarih(int yil, int ay, int gun) {
    if (ay < 1 || ay > 12 || gun < 1 || gun > Gun.aySonu(yil, ay)) return null;
    return DateTime(yil, ay, gun);
  }

  /// Yıl yazılmadıysa: bu yıl, tarih geçtiyse gelecek yıl.
  static DateTime? _yilliTarih(int gun, int ay, int? yil, DateTime bugun) {
    if (yil != null) return _gecerliTarih(yil, ay, gun);
    final buYil = _gecerliTarih(bugun.year, ay, gun);
    if (buYil == null) return _gecerliTarih(bugun.year + 1, ay, gun);
    return buYil.isBefore(bugun) ? _gecerliTarih(bugun.year + 1, ay, gun) : buYil;
  }
}

/// Girdinin aslı ve küçük harfli kopyası aynı uzunlukta tutulur; tanınan parça ikisinde de boşlukla silinir.
class _Cozumleyici {
  _Cozumleyici(String girdi, String kucuk, this.yoksay)
    : _asil = girdi.split(''),
      _kucuk = kucuk.length == girdi.length ? kucuk.split('') : girdi.toLowerCase().split('');

  final List<String> _asil;
  final List<String> _kucuk;
  final Set<int> yoksay;
  final taninanlar = <Taninan>[];

  void kural(RegExp r, TaninanTuru tur, bool Function(RegExpMatch m, String asil) uygula) {
    final kucuk = _kucuk.join();
    for (final m in r.allMatches(kucuk).toList()) {
      if (yoksay.contains(m.start)) continue;
      final asil = _asil.sublist(m.start, m.end).join();
      if (asil.trim().isEmpty) continue;
      if (!uygula(m, asil)) continue;
      taninanlar.add(Taninan(m.start, asil.trim(), tur));
      for (var i = m.start; i < m.end; i++) {
        _asil[i] = ' ';
        _kucuk[i] = ' ';
      }
    }
  }

  String kalan() => _asil.join().replaceAll(RegExp(r'\s+'), ' ').trim().replaceAll(RegExp(r'^[\s,;:\-–]+|[\s,;:\-–]+$'), '').trim();
}
